class WorldData {
  final int id;
  final String chapter;
  final String name;
  final String description;
  final String illustrationPath;
  final String backgroundImagePath;
  final int totalLevels;
  // 👇 NOUVEAU : Les coordonnées (x, y) de chaque niveau sur la carte
  final List<List<double>> levelCoords;

  WorldData({
    required this.id,
    required this.chapter,
    required this.name,
    required this.description,
    required this.illustrationPath,
    required this.backgroundImagePath,
    required this.totalLevels,
    this.levelCoords = const [],
  });
}

// La liste statique accessible depuis n'importe où dans l'app
final List<WorldData> allWorlds = [
  WorldData(
    id: 1,
    chapter: 'CHAPITRE 1',
    name: 'La Forêt\nMystique',
    description: 'Découvre les secrets des mots cachés au cœur d\'une nature luxuriante et magique.',
    illustrationPath: 'assets/images/mascot.png',
    backgroundImagePath: 'assets/images/map_background.png',
    totalLevels: 15,
    levelCoords: [
      [0.91, 0.84], [0.72, 0.74], [0.38, 0.73], [0.16, 0.68], [0.42, 0.60],
      [0.72, 0.57], [0.92, 0.48], [0.60, 0.32], [0.24, 0.29], [0.26, 0.18],
      [0.60, 0.15], [0.80, 0.10], [0.45, 0.05], [0.65, 0.02], [0.90, 0.01],
    ],
  ),
  WorldData(
    id: 2,
    chapter: 'CHAPITRE 2',
    name: 'L\'Océan\nPerdu',
    description: 'Plonge dans les profondeurs marines et résous les énigmes des abysses.',
    illustrationPath: 'assets/images/mascot.png',
    backgroundImagePath: 'assets/images/home_background.png',
    totalLevels: 10,
  ),
  WorldData(
    id: 3,
    chapter: 'CHAPITRE 3',
    name: 'Le Désert\ndes Merveilles',
    description: 'Traverse les dunes brûlantes et découvre les trésors enfouis sous le sable.',
    illustrationPath: 'assets/images/mascot.png',
    backgroundImagePath: 'assets/images/victory_background.png',
    totalLevels: 10,
  ),
  WorldData(
    id: 4,
    chapter: 'CHAPITRE 4',
    name: 'La Cité\ndes Nuages',
    description: 'Vole au-dessus des cieux et perce les mystères de la cité céleste.',
    illustrationPath: 'assets/images/mascot.png',
    backgroundImagePath: 'assets/images/victory_background.png',
    totalLevels: 15,
  ),
];