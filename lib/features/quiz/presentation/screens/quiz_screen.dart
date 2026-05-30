import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/quiz_cubit.dart';
import '../widgets/quiz_option_tile.dart';
import 'quiz_result_screen.dart';
import '../../../vocabulary/cubit/vocabulary_cubit.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    final vocabState = context.read<VocabularyCubit>().state;
    context.read<QuizCubit>().startQuiz(category: vocabState.selectedCategory);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        // Not enough words
        if (state.isFinished && state.questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Quiz')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 60)),
                    const SizedBox(height: 16),
                    Text(
                      'Not enough words!',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You need at least 4 words in a category to start a quiz.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withAlpha(160)),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Results screen
        if (state.isFinished) {
          return QuizResultScreen(
            score: state.score,
            total: state.totalQuestions,
            onRestart: () {
              final cat =
                  context.read<VocabularyCubit>().state.selectedCategory;
              context.read<QuizCubit>().restart(category: cat);
            },
            onHome: () => Navigator.pop(context),
          );
        }

        // Loading state
        if (state.questions.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final question = state.currentQuestion!;
        final scheme = Theme.of(context).colorScheme;
        final progress =
            (state.currentQuestionIndex + 1) / state.totalQuestions;

        return Scaffold(
          appBar: AppBar(
            title: Text(
                'Question ${state.currentQuestionIndex + 1} of ${state.totalQuestions}'),
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: scheme.primary.withAlpha(30),
                      valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Score
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '⭐ ${state.score} pts',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Question card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary.withAlpha(200), scheme.primary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withAlpha(80),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'What is the Arabic translation of:',
                          style: TextStyle(
                            color: Colors.white.withAlpha(180),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          question.word.word,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${question.word.example}"',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withAlpha(160),
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Options label
                  Text(
                    'Choose the correct Arabic translation:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface.withAlpha(160),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Options list
                  Expanded(
                    child: ListView.builder(
                      itemCount: question.options.length,
                      itemBuilder: (_, i) => QuizOptionTile(
                        text: question.options[i],
                        index: i,
                        selectedIndex: state.selectedOptionIndex,
                        correctIndex: question.correctIndex,
                        status: state.answerStatus,
                        onTap: () => context.read<QuizCubit>().selectAnswer(i),
                      ),
                    ),
                  ),

                  // Next button (shown after answering)
                  if (state.selectedOptionIndex != null)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () =>
                            context.read<QuizCubit>().nextQuestion(),
                        icon: Icon(
                          state.isLastQuestion
                              ? Icons.emoji_events_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          state.isLastQuestion
                              ? 'See Results'
                              : 'Next Question',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
