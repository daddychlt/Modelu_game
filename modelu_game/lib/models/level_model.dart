class Level {
  final int id;
  final String word;
  final List<String> indices;
  final List<String> imageNames;
  final List<String> availableLetters;

  Level({
    required this.id,
    required this.word,
    required this.indices,
    required this.imageNames,
    required this.availableLetters,
  });

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'],
      word: json['word'],
      indices: List<String>.from(json['indices']),
      imageNames: List<String>.from(json['image_names']),
      availableLetters: List<String>.from(json['available_letters']),
    );
  }
}