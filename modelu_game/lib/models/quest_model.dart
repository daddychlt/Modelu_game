import 'quest_definition_model.dart';
import 'quest_progress_model.dart';

class Quest {
  final QuestDefinition definition;
  final QuestProgress progress;

  const Quest({required this.definition, required this.progress});

  // Raccourcis pratiques pour l'UI
  String get id => definition.id;
  String get title => definition.title;
  String get description => definition.description;
  String get iconPath => definition.iconPath;
  QuestCategory get category => definition.category;
  int get target => definition.target;
  int get reward => definition.reward;
  Rarity? get rarity => definition.rarity;
  String? get badgePath => definition.badgePath;

  int get current => progress.current;
  bool get isClaimed => progress.isClaimed;
  DateTime? get lastResetAt => progress.lastResetAt;

  bool get isCompleted => current >= target;
  bool get canClaim => isCompleted && !isClaimed;
  double get progressRatio => (current / target).clamp(0.0, 1.0);
}