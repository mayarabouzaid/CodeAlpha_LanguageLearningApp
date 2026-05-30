import 'package:hive/hive.dart';

part 'word_model.g.dart';

@HiveType(typeId: 0)
class WordModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String word;

  @HiveField(2)
  String translation;

  @HiveField(3)
  String example;

  @HiveField(4)
  String category;

  @HiveField(5)
  bool isLearned;

  @HiveField(6)
  final DateTime createdAt;

  WordModel({
    required this.id,
    required this.word,
    required this.translation,
    required this.example,
    required this.category,
    this.isLearned = false,
    required this.createdAt,
  });

  WordModel copyWith({
    String? id,
    String? word,
    String? translation,
    String? example,
    String? category,
    bool? isLearned,
    DateTime? createdAt,
  }) {
    return WordModel(
      id: id ?? this.id,
      word: word ?? this.word,
      translation: translation ?? this.translation,
      example: example ?? this.example,
      category: category ?? this.category,
      isLearned: isLearned ?? this.isLearned,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
