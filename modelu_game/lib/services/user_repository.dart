import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';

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
    // Migration : si le profil existe mais n'a pas de username
    if (data is Map && data['username'] == null) {
      final migratedProfile = UserProfile.fromJson(data);
      saveProfile(migratedProfile); // persist 'Joueur_4821' une bonne fois
      return migratedProfile;
    }
    return UserProfile.fromJson(data);
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await _box.put(_profileKey, profile.toJson());
  }

  // 👇 NOUVEAU : Mise à jour du pseudo
  // NOTE : Quand on passera à Firebase Auth, il suffira de compléter
  // cette méthode pour aussi push la valeur dans Firestore.
  static Future<void> updateUsername(String newUsername) async {
    final profile = getProfile();
    await saveProfile(profile.copyWith(username: newUsername.trim()));
  }

  // 👇 NOUVEAU : Mise à jour de l'avatar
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
      return true; // Achat réussi
    }
    return false; // Pas assez de pièces
  }

  // --- GESTION DES NIVEAUX ---
  // Vérifie si le niveau a déjà été gagné (peu importe le nombre d'étoiles)
  static bool isLevelCompleted(int worldId, int levelId) {
    final profile = getProfile();
    final key = '${worldId}_$levelId';
    return profile.levelStars.containsKey(key);
  }

  // Retourne les pièces gagnées (0 si rejeu)
  static Future<int> completeLevel(int worldId, int levelId, int starsEarned, {int helpsUsed = 0}) async {
    final profile = getProfile();
    final key = '${worldId}_$levelId';
    final isFirstTime = !profile.levelStars.containsKey(key);

    int coinsEarned = 0;

    // Mise à jour des étoiles (on garde le meilleur score)
    final newLevelStars = Map<String, int>.from(profile.levelStars);
    if (starsEarned > (newLevelStars[key] ?? 0)) {
      newLevelStars[key] = starsEarned;
    }
    
    // Calcul des pièces UNIQUEMENT si c'est la première fois
    if (isFirstTime) {
      if (starsEarned == 1) coinsEarned = 20;
      else if (starsEarned == 2) coinsEarned = 30;
      else if (starsEarned == 3) coinsEarned = 50;
    }

    // 👇 NOUVEAU : Calcul du compteur sans aide
    int newLevelsWithoutHelp = profile.levelsWithoutHelp;
    if (helpsUsed == 0) {
      newLevelsWithoutHelp++;
    }

    final totalStars = newLevelStars.values.fold(0, (sum, element) => sum + element);
    final nextLevelId = levelId + 1;

    await saveProfile(profile.copyWith(
      coins: profile.coins + coinsEarned, // Ajout des pièces gagnées
      levelStars: newLevelStars,
      totalStars: totalStars,
      currentLevelId: nextLevelId,
      levelsWithoutHelp: newLevelsWithoutHelp,
    ));

    return coinsEarned;
  }

  // --- PUB SIMULÉE ---
  static Future<void> simulateAdForCoins() async {
    // Simulation d'un délai de pub de 2 secondes
    await Future.delayed(const Duration(seconds: 2));
    await addCoins(30);
  }
}