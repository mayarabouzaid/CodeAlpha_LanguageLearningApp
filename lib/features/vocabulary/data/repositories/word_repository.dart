import 'package:hive_flutter/hive_flutter.dart';
import '../models/word_model.dart';
import 'default_words.dart';

class WordRepository {
  static const String _boxName = 'words';

  Box<WordModel> get _box => Hive.box<WordModel>(_boxName);

  static Future<void> init() async {
    Hive.registerAdapter(WordModelAdapter());
    await Hive.openBox<WordModel>(_boxName);
  }

  Future<void> seedIfEmpty() async {
    if (_box.isEmpty) {
      for (final word in DefaultWords.all) {
        await _box.put(word.id, word);
      }
    }
  }

  List<WordModel> getAll() => _box.values.toList();

  List<WordModel> getByCategory(String category) =>
      _box.values.where((w) => w.category == category).toList();

  Future<void> add(WordModel word) async => await _box.put(word.id, word);

  Future<void> update(WordModel word) async => await _box.put(word.id, word);

  Future<void> delete(String id) async => await _box.delete(id);

  Future<void> toggleLearned(String id) async {
    final word = _box.get(id);
    if (word != null) {
      word.isLearned = !word.isLearned;
      await word.save();
    }
  }

  int get totalCount => _box.length;
  int get learnedCount => _box.values.where((w) => w.isLearned).length;
}
