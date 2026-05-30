import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../vocabulary/data/models/word_model.dart';
import '../../vocabulary/data/repositories/word_repository.dart';

part 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  final WordRepository _repo;
  final _rng = Random();

  QuizCubit(this._repo) : super(const QuizState());

  void startQuiz({String? category}) {
    final allWords = (category == null || category == 'All')
        ? _repo.getAll()
        : _repo.getByCategory(category);

    if (allWords.length < 4) {
      emit(const QuizState(isFinished: true));
      return;
    }

    final shuffled = List<WordModel>.from(allWords)..shuffle(_rng);
    final picked = shuffled.take(10).toList();

    final questions = picked.map((word) {
      final others = allWords.where((w) => w.id != word.id).toList()
        ..shuffle(_rng);
      final wrongOptions = others.take(3).map((w) => w.translation).toList();
      final options = [...wrongOptions, word.translation]..shuffle(_rng);
      final correctIndex = options.indexOf(word.translation);

      return QuizQuestion(
        word: word,
        options: options,
        correctIndex: correctIndex,
      );
    }).toList();

    emit(QuizState(questions: questions));
  }

  void selectAnswer(int optionIndex) {
    final current = state.currentQuestion;
    if (current == null || state.selectedOptionIndex != null) return;

    final isCorrect = optionIndex == current.correctIndex;
    emit(state.copyWith(
      selectedOptionIndex: optionIndex,
      answerStatus: isCorrect ? AnswerStatus.correct : AnswerStatus.wrong,
      score: isCorrect ? state.score + 1 : state.score,
    ));
  }

  void nextQuestion() {
    if (state.isLastQuestion) {
      emit(state.copyWith(isFinished: true));
      return;
    }
    emit(state.copyWith(
      currentQuestionIndex: state.currentQuestionIndex + 1,
      clearSelected: true,
      answerStatus: AnswerStatus.none,
    ));
  }

  void restart({String? category}) => startQuiz(category: category);
}
