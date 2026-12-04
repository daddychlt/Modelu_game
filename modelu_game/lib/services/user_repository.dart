import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';
import '../models/world_model.dart'; // 👈 NOUVEL IMPORT

class UserRepository {
  static const String _boxName = 'app_settings';
  static const String _profileKey = 'user_profile';

  static Box get _box => Hive.box(_boxName);

  static UserProfile getProfile() {
    final data = _box.get(_profileKey);
    if (data == null) {
      final newProfile = UserProfile.initial();
      saveProfile(newProfile);
      return newProfile;
    }
    if (data is Map && data['username'] == null) {
      final migratedProfile = UserProfile.fromJson(data);
      saveProfile(migratedProfile);
      return migratedProfile;
    }
    return UserProfile.fromJson(data);
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await _box.put(_profileKey, profile.toJson());
  }

  static Future<void> updateUsername(String newUsername) async {
    final profile = getProfile();
    await saveProfile(profile.copyWith(username: newUsername.trim()));
  }

  static Future<void> updateAvatar(String newAvatarPath) async {
    final profile = getProfile();
    await saveProfile(profile.copyWith(avatarPath: newAvatarPath));
  }

  static ValueListenable<Box> listenToProfile() {
    return _box.listenable();
  }

  // --- GESTION DES PIÈCES ---
  static Future<void> addCoins(int amount) async {
    final profile = getProfile();
    await saveProfile(profile.copyWith(coins: profile.coins + amount));
  }

  static Future<bool> spendCoins(int amount) async {
    final profile = getProfile();
    if (profile.coins >= amount) {
      await saveProfile(profile.copyWith(coins: profile.coins - amount));
      return true;
    }
    return false;
  }

  // --- GESTION DES NIVEAUX ---
  static bool isLevelCompleted(int worldId, int levelId) {
    final profile = getProfile();
    final key = '${worldId}_$levelId';
    return profile.levelStars.containsKey(key);
  }

  static Future<int> completeLevel(int worldId, int levelId, int starsEarned, {int helpsUsed = 0}) async {
    final profile = getProfile();
    final key = '${worldId}_$levelId';
    final isFirstTime = !profile.levelStars.containsKey(key);

    int coinsEarned = 0;

    final newLevelStars = Map<String, int>.from(profile.levelStars);
    if (starsEarned > (newLevelStars[key] ?? 0)) {
      newLevelStars[key] = starsEarned;
    }
    
    if (isFirstTime) {
      if (starsEarned == 1) coinsEarned = 20;
      else if (starsEarned == 2) coinsEarned = 30;
      else if (starsEarned == 3) coinsEarned = 50;
    }

    int newLevelsWithoutHelp = profile.levelsWithoutHelp;
    if (helpsUsed == 0) {
      newLevelsWithoutHelp++;
    }

    final totalStars = newLevelStars.values.fold(0, (sum, element) => sum + element);

    // 👇 SYNCHRONISATION : Utilisation du modèle au lieu de valeurs codées en dur
    final world = allWorlds.firstWhere((w) => w.id == worldId, orElse: () => allWorlds.last);
    final maxLevels = world.totalLevels;

    int nextWorldId = worldId;
    int nextLevelId = levelId + 1;

    if (nextLevelId > maxLevels) {
      if (worldId < allWorlds.length) {
        nextWorldId = worldId + 1;
        nextLevelId = 1;
      } else {
        nextLevelId = maxLevels; // On reste bloqué au dernier niveau du dernier monde
      }
    }

    await saveProfile(profile.copyWith(
      coins: profile.coins + coinsEarned,
      levelStars: newLevelStars,
      totalStars: totalStars,
      currentWorldId: nextWorldId,
      currentLevelId: nextLevelId,
      levelsWithoutHelp: newLevelsWithoutHelp,
    ));

    return coinsEarned;
  }

  // --- PUB SIMULÉE ---
  static Future<void> simulateAdForCoins() async {
    await Future.delayed(const Duration(seconds: 2));
    await addCoins(30);
  }
}