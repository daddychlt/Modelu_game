import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/quest_definition_model.dart';
import '../models/quest_progress_model.dart';
import '../models/quest_model.dart';
import '../models/quest_catalog.dart';
import '../models/game_event_model.dart';
import 'user_repository.dart';

class QuestRepository {
  // =====================================================================
  // CONSTANTES HIVE
  // =====================================================================
  static const String _boxName = 'quests';
  static const String _metaKeyLastDailyReset = '_meta_last_daily_reset';
  static const String _metaKeyLastWeeklyReset = '_meta_last_weekly_reset';
  static const String _metaKeyConsecutiveWins = '_meta_consecutive_wins';
  static const String _metaKeyLastSeenAchievementCount = '_meta_last_seen_achievement_count';
  static const String _metaKeyBestStreak = '_meta_best_streak';

  static Box get _box => Hive.box(_boxName);

  // =====================================================================
  // LISTENABLE (pour les UI réactives)
  // =====================================================================
  static ValueListenable<Box> listenToQuests() => _box.listenable();

  // =====================================================================
  // INIT (à appeler au démarrage de l'app)
  // =====================================================================
  static Future<void> init() async {
    await _migrateBestStreak();
    await _resetIfNeeded();
    await _syncFromProfile();
  }

  // =====================================================================
  // LECTURE
  // =====================================================================
  static QuestProgress getProgress(String questId) {
    final data = _box.get(questId);
    if (data == null) return QuestProgress(questId: questId);
    // Force le type pour Hive
    return QuestProgress.fromJson(Map<String, dynamic>.from(data)); 
  }

  static List<Quest> getQuests(QuestCategory category) {
    return QuestCatalog.byCategory(category).map((def) {
      return Quest(definition: def, progress: getProgress(def.id));
    }).toList();
  }

  /// Retourne le nombre de succès débloqués (utile pour le ProfileScreen)
  static int getUnlockedAchievementsCount() {
    return QuestCatalog.achievements.where((def) {
      final progress = getProgress(def.id);
      return progress.current >= def.target;
    }).length;
  }

  /// Retourne le nombre total de succès disponibles
  static int getTotalAchievementsCount() => QuestCatalog.achievements.length;

  /// Retourne le record absolu de victoires consécutives (jamais reset).
  static int getBestStreak() {
    return (_box.get(_metaKeyBestStreak) ?? 0) as int;
  }

  /// Vérifie si un succès spécifique est débloqué (pour l'affichage des badges)
  static bool isAchievementUnlocked(String achievementId) {
    final def = QuestCatalog.getById(achievementId);
    if (def == null) return false;
    final progress = getProgress(achievementId);
    return progress.current >= def.target;
  }

  static Future<void> _migrateBestStreak() async {
    if (!_box.containsKey(_metaKeyBestStreak)) {
      final currentWins = (_box.get(_metaKeyConsecutiveWins) ?? 0) as int;
      await _box.put(_metaKeyBestStreak, currentWins);
    }
  }

  // =====================================================================
  // ÉCRITURE : TRACKING D'ÉVÉNEMENTS
  // =====================================================================
  static Future<void> trackEvent(GameEvent event) async {
    switch (event.type) {
      case GameEventType.levelCompleted:
        await _handleLevelCompleted(event);
        break;
      case GameEventType.helpUsed:
        await _handleHelpUsed(event);
        break;
      case GameEventType.indicatorClicked:
        await _handleIndicatorClicked(event);
        break;
      case GameEventType.coinsChanged:
        await _handleCoinsChanged(event);
        break;
      case GameEventType.mascotUnlocked:
      case GameEventType.decorUnlocked:
      case GameEventType.photoUnlocked:
        // Ces événements déclenchent une resync depuis le profil
        await _syncFromProfile();
        break;
      case GameEventType.levelStarted:
        // Rien pour l'instant
        break;
    }
  }

  // =====================================================================
  // CLAIM D'UNE RÉCOMPENSE
  // =====================================================================
  static Future<bool> claimReward(String questId) async {
    final def = QuestCatalog.getById(questId);
    if (def == null) return false;

    final progress = getProgress(questId);
    if (progress.current < def.target || progress.isClaimed) return false;

    // Ajout des pièces
    if (def.reward > 0) {
      await UserRepository.addCoins(def.reward);
    }

    // Marquer comme claimed
    await _saveProgress(progress.markAsClaimed());
    return true;
  }

  // =====================================================================
  // HANDLERS D'ÉVÉNEMENTS
  // =====================================================================
  static Future<void> _handleLevelCompleted(GameEvent event) async {
    final worldId = event.data['worldId'] as int;
    final levelId = event.data['levelId'] as int;
    final stars = event.data['stars'] as int;
    final mistakes = event.data['mistakes'] as int;
    final helpsUsed = event.data['helpsUsed'] as int;
    final durationSeconds = event.data['durationSeconds'] as int;
    final isReplay = event.data['isReplay'] as bool;
    final hour = event.timestamp.hour;

    for (final def in QuestCatalog.all) {
      final progress = getProgress(def.id);
      if (progress.isClaimed || progress.current >= def.target) continue;

      int increment = 0;

      switch (def.type) {
        case QuestType.levelCompleted:
          increment = 1;
          break;
        case QuestType.starsEarned:
          increment = stars;
          break;
        case QuestType.levelsWithoutHelp:
          if (helpsUsed == 0) increment = 1;
          break;
        case QuestType.levelsWith3Stars:
          if (stars == 3) increment = 1;
          break;
        case QuestType.levelsWithErrors:
          if (mistakes >= 2) increment = 1;
          break;
        case QuestType.perfectLevel:
          if (stars == 3 && mistakes == 0 && helpsUsed == 0) increment = 1;
          break;
        case QuestType.hardLevelCompleted:
          if (levelId >= 11 && levelId <= 15) increment = 1;
          break;
        case QuestType.levelReplayed:
          if (isReplay) increment = 1;
          break;
        case QuestType.playAtNight:
          if (hour >= 22 || hour < 6) increment = 1;
          break;
        case QuestType.playEarlyMorning:
          if (hour < 8) increment = 1;
          break;
        case QuestType.fastestLevel:
          // Si le temps est sous le target, on débloque directement
          if (durationSeconds < def.target) increment = def.target;
          break;
        case QuestType.worldCompleted:
          if (_isWorldCompleted(worldId)) increment = 1;
          break;
        case QuestType.allLevelsCompleted:
          if (_isAllCompleted()) increment = 1;
          break;
        // Ces types sont gérés hors de cette boucle :
        case QuestType.consecutiveWins:
        case QuestType.coinsEarned:
        case QuestType.coinsSpent:
        case QuestType.helpsUsed:
        case QuestType.indicatorsClicked:
        case QuestType.mascotsUnlocked:
        case QuestType.decorsUnlocked:
        case QuestType.photosUnlocked:
          break;
      }

      if (increment > 0) {
        await _applyIncrement(progress, def, increment);
      }
    }

    // Gestion spéciale des séries (consecutiveWins)
    await _handleConsecutiveWins(stars == 3);
  }

  static Future<void> _handleHelpUsed(GameEvent event) async {
    final cost = event.data['cost'] as int;

    for (final def in QuestCatalog.all) {
      final progress = getProgress(def.id);
      if (progress.isClaimed || progress.current >= def.target) continue;

      int increment = 0;
      if (def.type == QuestType.helpsUsed) increment = 1;
      if (def.type == QuestType.coinsSpent) increment = cost;

      if (increment > 0) {
        await _applyIncrement(progress, def, increment);
      }
    }
  }

  static Future<void> _handleIndicatorClicked(GameEvent event) async {
    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.indicatorsClicked)) {
      final progress = getProgress(def.id);
      if (progress.isClaimed || progress.current >= def.target) continue;
      await _applyIncrement(progress, def, 1);
    }
  }

  static Future<void> _handleCoinsChanged(GameEvent event) async {
    final amount = event.data['amount'] as int;
    if (amount <= 0) return; // On ne tracke que les gains

    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.coinsEarned)) {
      final progress = getProgress(def.id);
      if (progress.isClaimed || progress.current >= def.target) continue;
      await _applyIncrement(progress, def, amount);
    }
  }

  static Future<void> _handleConsecutiveWins(bool isPerfect) async {
    int wins = (_box.get(_metaKeyConsecutiveWins) ?? 0) as int;

    if (isPerfect) {
      wins += 1;
    } else {
      wins = 0;
    }

    await _box.put(_metaKeyConsecutiveWins, wins);

    // 👇 NOUVEAU : mise à jour du record absolu
    final int bestStreak = (_box.get(_metaKeyBestStreak) ?? 0) as int;
    if (wins > bestStreak) {
      await _box.put(_metaKeyBestStreak, wins);
    }

    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.consecutiveWins)) {
      final progress = getProgress(def.id);
      if (progress.isClaimed || progress.current >= def.target) continue;

      if (wins > progress.current) {
        final newCurrent = wins.clamp(0, def.target);
        await _saveProgress(QuestProgress(
          questId: progress.questId,
          current: newCurrent,
          isClaimed: progress.isClaimed,
          lastResetAt: progress.lastResetAt,
          completedAt: newCurrent >= def.target
              ? (progress.completedAt ?? DateTime.now())
              : progress.completedAt,
        ));
      }
    }
  }

  // =====================================================================
  // HELPER : applique un incrément (clampé au target)
  // =====================================================================
  static Future<void> _applyIncrement(
    QuestProgress progress,
    QuestDefinition def,
    int amount,
  ) async {
    final newCurrent = (progress.current + amount).clamp(0, def.target);
    final isNowComplete = newCurrent >= def.target;

    await _saveProgress(QuestProgress(
      questId: progress.questId,
      current: newCurrent,
      isClaimed: progress.isClaimed,
      lastResetAt: progress.lastResetAt,
      completedAt: isNowComplete
          ? (progress.completedAt ?? DateTime.now())
          : progress.completedAt,
    ));
  }

  // =====================================================================
  // SYNCHRONISATION AVEC LE PROFIL
  // =====================================================================
  /// Synchronise les quêtes "d'état" (pièces, mascottes, décors)
  /// avec les valeurs actuelles du profil. Utilisé au démarrage et après
  /// un déblocage (mascotte, décor, etc.)
  static Future<void> _syncFromProfile() async {
    final profile = UserRepository.getProfile();

    // Pièces gagnées : on initialise avec le solde actuel SEULEMENT si
    // le current est 0 (bootstrap pour les anciens joueurs)
    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.coinsEarned)) {
      final progress = getProgress(def.id);
      if (progress.current == 0 && profile.coins > 0 && !progress.isClaimed) {
        final newCurrent = profile.coins.clamp(0, def.target);
        await _saveProgress(QuestProgress(
          questId: progress.questId,
          current: newCurrent,
          isClaimed: false,
          lastResetAt: progress.lastResetAt,
          completedAt: newCurrent >= def.target ? DateTime.now() : null,
        ));
      }
    }

    // Mascottes débloquées
    final mascotsCount = profile.unlockedMascots.length;
    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.mascotsUnlocked)) {
      final progress = getProgress(def.id);
      if (progress.current < mascotsCount && !progress.isClaimed) {
        final newCurrent = mascotsCount.clamp(0, def.target);
        await _saveProgress(QuestProgress(
          questId: progress.questId,
          current: newCurrent,
          isClaimed: progress.isClaimed,
          lastResetAt: progress.lastResetAt,
          completedAt: newCurrent >= def.target ? DateTime.now() : null,
        ));
      }
    }

    // Décors débloqués
    final decorsCount = profile.unlockedDecors.length;
    for (final def in QuestCatalog.all.where((d) => d.type == QuestType.decorsUnlocked)) {
      final progress = getProgress(def.id);
      if (progress.current < decorsCount && !progress.isClaimed) {
        final newCurrent = decorsCount.clamp(0, def.target);
        await _saveProgress(QuestProgress(
          questId: progress.questId,
          current: newCurrent,
          isClaimed: progress.isClaimed,
          lastResetAt: progress.lastResetAt,
          completedAt: newCurrent >= def.target ? DateTime.now() : null,
        ));
      }
    }

    // Photos (TODO quand la Collection Screen sera connectée)
    // final photosCount = ...
  }

  // =====================================================================
  // RESET PÉRIODIQUE
  // =====================================================================
  static Future<void> _resetIfNeeded() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = DateTime(now.year, now.month, now.day - (now.weekday - 1));

    // --- Reset quotidien ---
    final lastDailyResetStr = _box.get(_metaKeyLastDailyReset) as String?;
    final lastDailyReset = lastDailyResetStr != null
        ? DateTime.parse(lastDailyResetStr)
        : null;

    if (lastDailyReset == null || lastDailyReset.isBefore(today)) {
      for (final def in QuestCatalog.dailyQuests) {
        await _saveProgress(QuestProgress(questId: def.id));
      }
      await _box.put(_metaKeyLastDailyReset, today.toIso8601String());
    }

    // --- Reset hebdomadaire ---
    final lastWeeklyResetStr = _box.get(_metaKeyLastWeeklyReset) as String?;
    final lastWeeklyReset = lastWeeklyResetStr != null
        ? DateTime.parse(lastWeeklyResetStr)
        : null;

    if (lastWeeklyReset == null || lastWeeklyReset.isBefore(startOfWeek)) {
      for (final def in QuestCatalog.weeklyQuests) {
        await _saveProgress(QuestProgress(questId: def.id));
      }
      await _box.put(_metaKeyLastWeeklyReset, startOfWeek.toIso8601String());
      // On reset aussi la série de victoires
      await _box.put(_metaKeyConsecutiveWins, 0);
    }
  }

  /// Méthode publique pour forcer un reset (utile en dev)
  static Future<void> forceResetAll() async {
    for (final def in QuestCatalog.all) {
      await _saveProgress(QuestProgress(questId: def.id));
    }
    await _box.put(_metaKeyConsecutiveWins, 0);
    await _box.put(_metaKeyBestStreak, 0);
    await _box.delete(_metaKeyLastDailyReset);
    await _box.delete(_metaKeyLastWeeklyReset);
  }

  // =====================================================================
  // HELPERS INTERNES
  // =====================================================================
  static Future<void> _saveProgress(QuestProgress progress) async {
    await _box.put(progress.questId, progress.toJson());
  }

  // =====================================================================
  // NOTIFICATIONS : BADGES NON VUS
  // =====================================================================

  /// Retourne true si au moins un badge a été débloqué depuis la dernière
  /// fois que le joueur a ouvert l'écran Quêtes.
  static bool hasUnseenAchievements() {
    final completedCount = _getCompletedAchievementsCount();
    final lastSeen = (_box.get(_metaKeyLastSeenAchievementCount) ?? 0) as int;
    return completedCount > lastSeen;
  }

  /// Marque tous les succès actuellement débloqués comme "vus".
  /// À appeler dans le initState de QuestsScreen.
  static Future<void> markAchievementsAsSeen() async {
    final completedCount = _getCompletedAchievementsCount();
    await _box.put(_metaKeyLastSeenAchievementCount, completedCount);
  }

  /// Helper interne
  static int _getCompletedAchievementsCount() {
    return QuestCatalog.achievements.where((def) {
      final progress = getProgress(def.id);
      return progress.current >= def.target;
    }).length;
  }

  static bool _isWorldCompleted(int worldId) {
    final profile = UserRepository.getProfile();
    final completedInWorld = profile.levelStars.keys
        .where((key) => key.startsWith('${worldId}_'))
        .length;

    const worldTotalLevels = {1: 15, 2: 15, 3: 10, 4: 10};
    final total = worldTotalLevels[worldId] ?? 15;

    return completedInWorld >= total;
  }

  static bool _isAllCompleted() {
    final profile = UserRepository.getProfile();
    return profile.levelStars.length >= 50; // 15+15+10+10
  }

  // =====================================================================
  // NOTIFICATIONS : RÉCOMPENSES À RÉCUPÉRER
  // =====================================================================

  /// Retourne true s'il y a au moins une quête terminée dont la récompense
  /// n'a pas encore été récupérée. (Les succès n'ont pas de reward, donc
  /// ils sont exclus automatiquement.)
  static bool hasClaimableRewards() {
    return QuestCatalog.all.any((def) {
      if (def.reward <= 0) return false; // skip succès
      final progress = getProgress(def.id);
      return progress.current >= def.target && !progress.isClaimed;
    });
  }

  /// Méthode combinée : retourne true si le dot doit clignoter.
  /// Combine les achievements non vus ET les récompenses à récupérer.
  static bool hasQuestsNotification() {
    return hasUnseenAchievements() || hasClaimableRewards();
  }

}