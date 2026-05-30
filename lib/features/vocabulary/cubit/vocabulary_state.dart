part of 'vocabulary_cubit.dart';

class VocabularyState extends Equatable {
  final List<WordModel> allWords;
  final String selectedCategory;
  final int currentIndex;
  final bool isFlipped;
  final bool isDarkMode;

  const VocabularyState({
    this.allWords = const [],
    this.selectedCategory = 'Animals',
    this.currentIndex = 0,
    this.isFlipped = false,
    this.isDarkMode = false,
  });

  List<WordModel> get filteredWords => selectedCategory == 'All'
      ? allWords
      : allWords.where((w) => w.category == selectedCategory).toList();

  WordModel? get currentWord =>
      filteredWords.isEmpty ? null : filteredWords[currentIndex];

  bool get isEmpty => filteredWords.isEmpty;
  bool get isFirst => currentIndex == 0;
  bool get isLast => currentIndex >= filteredWords.length - 1;

  int get totalCount => allWords.length;
  int get learnedCount => allWords.where((w) => w.isLearned).length;

  int get categoryTotal => filteredWords.length;
  int get categoryLearned => filteredWords.where((w) => w.isLearned).length;

  VocabularyState copyWith({
    List<WordModel>? allWords,
    String? selectedCategory,
    int? currentIndex,
    bool? isFlipped,
    bool? isDarkMode,
  }) {
    return VocabularyState(
      allWords: allWords ?? this.allWords,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  @override
  List<Object?> get props =>
      [allWords, selectedCategory, currentIndex, isFlipped, isDarkMode];
}
