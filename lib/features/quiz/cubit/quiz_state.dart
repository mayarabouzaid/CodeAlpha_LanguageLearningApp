part of 'quiz_cubit.dart';

enum AnswerStatus { none, correct, wrong }

class QuizQuestion {
  final WordModel word;
  final List<String> options; // 4 Arabic translations
  final int correctIndex;

  const QuizQuestion({
    required this.word,
    required this.options,
    required this.correctIndex,
  });
}

class QuizState extends Equatable {
  final List<QuizQuestion> questions;
  final int currentQuestionIndex;
  final int score;
  final int? selectedOptionIndex;
  final AnswerStatus answerStatus;
  final bool isFinished;

  const QuizState({
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.selectedOptionIndex,
    this.answerStatus = AnswerStatus.none,
    this.isFinished = false,
  });

  QuizQuestion? get currentQuestion => questions.isEmpty
      ? null
      : questions[currentQuestionIndex];

  bool get isLastQuestion =>
      currentQuestionIndex >= questions.length - 1;

  int get totalQuestions => questions.length;

  QuizState copyWith({
    List<QuizQuestion>? questions,
    int? currentQuestionIndex,
    int? score,
    int? selectedOptionIndex,
    bool clearSelected = false,
    AnswerStatus? answerStatus,
    bool? isFinished,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentQuestionIndex:
          currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      selectedOptionIndex:
          clearSelected ? null : selectedOptionIndex ?? this.selectedOptionIndex,
      answerStatus: answerStatus ?? this.answerStatus,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  @override
  List<Object?> get props => [
        questions,
        currentQuestionIndex,
        score,
        selectedOptionIndex,
        answerStatus,
        isFinished,
      ];
}
