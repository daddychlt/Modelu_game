class QuestProgress {
  final String questId;
  final int current;
  final bool isClaimed;
  final DateTime? lastResetAt;
  final DateTime? completedAt;

  const QuestProgress({
    required this.questId,
    this.current = 0,
    this.isClaimed = false,
    this.lastResetAt,
    this.completedAt,
  });

  // 👇 isCompleted SUPPRIMÉ (c'est le rôle du wrapper Quest)

  QuestProgress increment(int amount) => QuestProgress(
    questId: questId,
    current: current + amount,
    isClaimed: isClaimed,
    lastResetAt: lastResetAt,
    completedAt: completedAt,
  );

  QuestProgress reset() => QuestProgress(
    questId: questId,
    current: 0,
    isClaimed: false,
    lastResetAt: DateTime.now(),
  );

  QuestProgress markAsClaimed() => QuestProgress(
    questId: questId,
    current: current,
    isClaimed: true,
    lastResetAt: lastResetAt,
    completedAt: DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'questId': questId,
    'current': current,
    'isClaimed': isClaimed,
    'lastResetAt': lastResetAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory QuestProgress.fromJson(Map<dynamic, dynamic> json) => QuestProgress(
    questId: json['questId'] as String,
    current: json['current'] as int? ?? 0,
    isClaimed: json['isClaimed'] as bool? ?? false,
    lastResetAt: json['lastResetAt'] != null
        ? DateTime.parse(json['lastResetAt'] as String)
        : null,
    completedAt: json['completedAt'] != null
        ? DateTime.parse(json['completedAt'] as String)
        : null,
  );
}