enum GameEventType {
  levelCompleted,
  helpUsed,
  indicatorClicked,
  mascotUnlocked,
  decorUnlocked,
  photoUnlocked,
  coinsChanged,
  levelStarted,
}

class GameEvent {
  final GameEventType type;
  final Map<String, dynamic> data; // données contextuelles
  final DateTime timestamp;

  GameEvent({
    required this.type,
    this.data = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // Helpers pour construire les événements typiques
  factory GameEvent.levelCompleted({
    required int worldId,
    required int levelId,
    required int stars,
    required int mistakes,
    required int helpsUsed,
    required int durationSeconds,
    required bool isReplay,
  }) => GameEvent(
    type: GameEventType.levelCompleted,
    data: {
      'worldId': worldId,
      'levelId': levelId,
      'stars': stars,
      'mistakes': mistakes,
      'helpsUsed': helpsUsed,
      'durationSeconds': durationSeconds,
      'isReplay': isReplay,
    },
  );

  factory GameEvent.helpUsed({required String helpType, required int cost}) =>
    GameEvent(
      type: GameEventType.helpUsed,
      data: {'helpType': helpType, 'cost': cost},
    );

  factory GameEvent.coinsChanged({required int amount, required String reason}) =>
    GameEvent(
      type: GameEventType.coinsChanged,
      data: {'amount': amount, 'reason': reason},
    );
}