enum QuestCategory { daily, weekly, achievement }

enum QuestType {
  // Événements de gameplay
  levelCompleted,
  starsEarned,
  levelsWithoutHelp,
  levelsWith3Stars,
  levelsWithErrors,        // ex: persévérant (≥2 erreurs)
  perfectLevel,            // 0 erreur, 0 aide
  hardLevelCompleted,      // niveau 11-15
  levelReplayed,
  
  // Économie
  coinsEarned,
  coinsSpent,
  helpsUsed,
  
  // Exploration
  indicatorsClicked,
  mascotsUnlocked,
  decorsUnlocked,
  photosUnlocked,
  
  // Méta
  worldCompleted,
  allLevelsCompleted,
  
  // Fun
  playAtNight,             // 22h-6h
  playEarlyMorning,        // avant 8h
  consecutiveWins,         // série
  fastestLevel,            // temps record
}

enum Rarity { common, rare, epic, legendary }

class QuestDefinition {
  final String id;               // identifiant unique : 'daily_play_3_levels'
  final String title;
  final String description;
  final String iconPath;
  final QuestCategory category;
  final QuestType type;
  final int target;              // ex: 3 pour "jouer 3 niveaux"
  final int reward;              // en pièces (0 pour les succès)
  final Rarity? rarity;          // null pour les quêtes, rempli pour les succès
  final String? badgePath;       // pour les succès uniquement
  final int? worldId;            // pour les quêtes spécifiques à un monde

  const QuestDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.iconPath,
    required this.category,
    required this.type,
    required this.target,
    required this.reward,
    this.rarity,
    this.badgePath,
    this.worldId,
  });
}