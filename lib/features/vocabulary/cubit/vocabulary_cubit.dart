import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../data/models/word_model.dart';
import '../data/repositories/word_repository.dart';

part 'vocabulary_state.dart';

class VocabularyCubit extends Cubit<VocabularyState> {
  final WordRepository repo;
  final _uuid = const Uuid();

  VocabularyCubit(this.repo) : super(const VocabularyState()) {
    _load();
  }

  void _load() {
    final words = repo.getAll();
    emit(state.copyWith(allWords: words, currentIndex: 0, isFlipped: false));
  }

  void selectCategory(String category) {
    emit(state.copyWith(
      selectedCategory: category,
      currentIndex: 0,
      isFlipped: false,
    ));
  }

  void next() {
    if (state.isLast) return;
    emit(
        state.copyWith(currentIndex: state.currentIndex + 1, isFlipped: false));
  }

  void previous() {
    if (state.isFirst) return;
    emit(
        state.copyWith(currentIndex: state.currentIndex - 1, isFlipped: false));
  }

  void flip() => emit(state.copyWith(isFlipped: !state.isFlipped));

  Future<void> toggleLearned(String id) async {
    await repo.toggleLearned(id);
    _load();
  }

  Future<void> addWord({
    required String word,
    required String translation,
    required String example,
    required String category,
  }) async {
    final model = WordModel(
      id: _uuid.v4(),
      word: word.trim(),
      translation: translation.trim(),
      example: example.trim(),
      category: category,
      createdAt: DateTime.now(),
    );
    await repo.add(model);
    _load();
  }

  Future<void> updateWord({
    required String id,
    required String word,
    required String translation,
    required String example,
    required String category,
  }) async {
    final existing = state.allWords.firstWhere((w) => w.id == id);
    final updated = existing.copyWith(
      word: word.trim(),
      translation: translation.trim(),
      example: example.trim(),
      category: category,
    );
    await repo.update(updated);
    _load();
  }

  Future<void> deleteWord(String id) async {
    await repo.delete(id);
    final words = repo.getAll();
    final filtered = state.selectedCategory == 'All'
        ? words
        : words.where((w) => w.category == state.selectedCategory).toList();
    int newIndex = state.currentIndex;
    if (newIndex >= filtered.length && newIndex > 0) {
      newIndex = filtered.length - 1;
    }
    emit(state.copyWith(
        allWords: words, currentIndex: newIndex, isFlipped: false));
  }

  void toggleTheme() => emit(state.copyWith(isDarkMode: !state.isDarkMode));
}
