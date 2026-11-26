class UserProfile {
  final String username;
  final String avatarPath;
  final int coins;
  final int totalStars;
  final int currentWorldId;
  final int currentLevelId;
  final int levelsWithoutHelp;
  
  // Clé : "worldId_levelId" (ex: "1_5"). Valeur : étoiles (0-3)
  final Map<String, int> levelStars; 
  
  final List<int> unlockedWorlds;
  final List<String> unlockedMascots;
  final String equippedMascot;
  final List<String> unlockedDecors;
  final String equippedDecor;

  final bool isFirstLaunch;
  final bool isTutorialCompleted;
  
  final bool isSoundOn;
  final bool isMusicOn;
  final bool isVibrationOn;

  UserProfile({
    required this.username,
    required this.avatarPath,
    required this.coins,
    required this.totalStars,
    required this.currentWorldId,
    required this.currentLevelId,
    required this.levelsWithoutHelp,
    required this.levelStars,
    required this.unlockedWorlds,
    required this.unlockedMascots,
    required this.equippedMascot,
    required this.unlockedDecors,
    required this.equippedDecor,
    required this.isFirstLaunch,
    required this.isTutorialCompleted,
    required this.isSoundOn,
    required this.isMusicOn,
    required this.isVibrationOn,
  });

  // --- VALEURS PAR DÉFAUT (Nouveau joueur) ---
  factory UserProfile.initial() {
    return UserProfile(
      username: 'Joueur_00428',
      avatarPath: 'assets/images/profile_avatars/user.png',
      coins: 0,
      totalStars: 0,
      currentWorldId: 1,
      currentLevelId: 1,
      levelsWithoutHelp: 0,
      levelStars: {},
      unlockedWorlds: [1],
      unlockedMascots: ['assets/images/mascot.png'],
      equippedMascot: 'assets/images/mascot.png',
      unlockedDecors: ['assets/images/home_background.png'],
      equippedDecor: 'assets/images/home_background.png',
      isFirstLaunch: true,
      isTutorialCompleted: false,
      isSoundOn: true,
      isMusicOn: true,
      isVibrationOn: false,
    );
  }

  // --- POUR SAUVEGARDER (Hive ou Firebase) ---
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'avatarPath': avatarPath,
      'coins': coins,
      'totalStars': totalStars,
      'currentWorldId': currentWorldId,
      'currentLevelId': currentLevelId,
      'levelsWithoutHelp': levelsWithoutHelp,
      'levelStars': levelStars,
      'unlockedWorlds': unlockedWorlds,
      'unlockedMascots': unlockedMascots,
      'equippedMascot': equippedMascot,
      'unlockedDecors': unlockedDecors,
      'equippedDecor': equippedDecor,
      'isFirstLaunch': isFirstLaunch,
      'isTutorialCompleted': isTutorialCompleted,
      'isSoundOn': isSoundOn,
      'isMusicOn': isMusicOn,
      'isVibrationOn': isVibrationOn,
    };
  }

  // --- POUR CHARGER (Hive ou Firebase) ---
  factory UserProfile.fromJson(Map<dynamic, dynamic> json) {
    return UserProfile(
      username: json['username'] ?? 'Joueur_00428',
      avatarPath: json['avatarPath'] ?? 'assets/images/profile_avatars/user.png',
      coins: json['coins'] ?? 0,
      totalStars: json['totalStars'] ?? 0,
      currentWorldId: json['currentWorldId'] ?? 1,
      currentLevelId: json['currentLevelId'] ?? 1,
      levelsWithoutHelp: json['levelsWithoutHelp'] ?? 0,
      levelStars: Map<String, int>.from(json['levelStars'] ?? {}),
      unlockedWorlds: List<int>.from(json['unlockedWorlds'] ?? [1]),
      unlockedMascots: List<String>.from(json['unlockedMascots'] ?? ['assets/images/mascot.png']),
      equippedMascot: json['equippedMascot'] ?? 'assets/images/mascot.png',
      unlockedDecors: List<String>.from(json['unlockedDecors'] ?? ['assets/images/home_background.png']),
      equippedDecor: json['equippedDecor'] ?? 'assets/images/home_background.png',
      isFirstLaunch: json['isFirstLaunch'] ?? true,
      isTutorialCompleted: json['isTutorialCompleted'] ?? false,
      isSoundOn: json['isSoundOn'] ?? true,
      isMusicOn: json['isMusicOn'] ?? true,
      isVibrationOn: json['isVibrationOn'] ?? false,
    );
  }

  // --- PERMET DE MODIFIER UNE SEULE VALEUR FACILEMENT ---
  UserProfile copyWith({
    String? username,
    String? avatarPath,
    int? coins,
    int? totalStars,
    int? currentWorldId,
    int? currentLevelId,
    int? levelsWithoutHelp,
    Map<String, int>? levelStars,
    List<int>? unlockedWorlds,
    List<String>? unlockedMascots,
    String? equippedMascot,
    List<String>? unlockedDecors,
    String? equippedDecor,
    bool? isFirstLaunch,
    bool? isTutorialCompleted,
    bool? isSoundOn,
    bool? isMusicOn,
    bool? isVibrationOn,
  }) {
    return UserProfile(
      username: username ?? this.username,
      avatarPath: avatarPath ?? this.avatarPath,
      coins: coins ?? this.coins,
      totalStars: totalStars ?? this.totalStars,
      currentWorldId: currentWorldId ?? this.currentWorldId,
      currentLevelId: currentLevelId ?? this.currentLevelId,
      levelsWithoutHelp: levelsWithoutHelp ?? this.levelsWithoutHelp,
      levelStars: levelStars ?? this.levelStars,
      unlockedWorlds: unlockedWorlds ?? this.unlockedWorlds,
      unlockedMascots: unlockedMascots ?? this.unlockedMascots,
      equippedMascot: equippedMascot ?? this.equippedMascot,
      unlockedDecors: unlockedDecors ?? this.unlockedDecors,
      equippedDecor: equippedDecor ?? this.equippedDecor,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      isTutorialCompleted: isTutorialCompleted ?? this.isTutorialCompleted,
      isSoundOn: isSoundOn ?? this.isSoundOn,
      isMusicOn: isMusicOn ?? this.isMusicOn,
      isVibrationOn: isVibrationOn ?? this.isVibrationOn,
    );
  }
}