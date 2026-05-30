import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/vocabulary_cubit.dart';
import '../widgets/vocab_card_widget.dart';
import '../widgets/category_selector.dart';
import '../widgets/card_nav_controls.dart';
import '../widgets/word_form_sheet.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../quiz/cubit/quiz_cubit.dart';
import '../../../quiz/presentation/screens/quiz_screen.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Word',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to delete this word?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              context.read<VocabularyCubit>().deleteWord(id);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openQuiz(BuildContext context) {
    final vocabCubit = context.read<VocabularyCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: vocabCubit),
            BlocProvider(create: (_) => QuizCubit(vocabCubit.repo)),
          ],
          child: const QuizScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VocabularyCubit, VocabularyState>(
      builder: (context, state) {
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          backgroundColor: scheme.surface == const Color(0xFFFFFFFF)
              ? const Color(0xFFF0F2FF)
              : const Color(0xFF1A1A2E),
          body: SafeArea(
            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────────────
                _HomeHeader(state: state, onQuiz: () => _openQuiz(context)),

                // ── Stats Row ────────────────────────────────────────────────
                _StatsRow(state: state),

                // ── Category Selector ────────────────────────────────────────
                const SizedBox(height: 12),
                CategorySelector(
                  selected: state.selectedCategory,
                  onSelect: (cat) =>
                      context.read<VocabularyCubit>().selectCategory(cat),
                ),
                const SizedBox(height: 4),

                // ── Category progress mini bar ───────────────────────────────
                if (!state.isEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    child: Row(
                      children: [
                        Text(
                          '${state.selectedCategory}:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: state.categoryTotal == 0
                                  ? 0
                                  : state.categoryLearned / state.categoryTotal,
                              minHeight: 6,
                              backgroundColor: scheme.primary.withAlpha(30),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(scheme.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${state.categoryLearned}/${state.categoryTotal}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Card Area ────────────────────────────────────────────────
                Expanded(
                  child: state.isEmpty
                      ? EmptyStateWidget(
                          title: 'No Words Yet',
                          subtitle:
                              'Add your first word in ${state.selectedCategory}!',
                          icon: Icons.book_outlined,
                          buttonLabel: 'Add Word',
                          onAction: () => showWordFormSheet(context),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: Column(
                            children: [
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: VocabCardWidget(
                                    key: ValueKey(state.currentWord!.id),
                                    word: state.currentWord!,
                                    isFlipped: state.isFlipped,
                                    onFlip: () =>
                                        context.read<VocabularyCubit>().flip(),
                                    onToggleLearned: () => context
                                        .read<VocabularyCubit>()
                                        .toggleLearned(state.currentWord!.id),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              CardNavControls(
                                current: state.currentIndex,
                                total: state.filteredWords.length,
                                canPrev: !state.isFirst,
                                canNext: !state.isLast,
                                isFlipped: state.isFlipped,
                                onPrev: () =>
                                    context.read<VocabularyCubit>().previous(),
                                onNext: () =>
                                    context.read<VocabularyCubit>().next(),
                                onFlip: () =>
                                    context.read<VocabularyCubit>().flip(),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                ),

                // ── Bottom Action Bar ────────────────────────────────────────
                _BottomBar(
                  state: state,
                  onAdd: () => showWordFormSheet(context),
                  onEdit: state.isEmpty
                      ? null
                      : () =>
                          showWordFormSheet(context, word: state.currentWord),
                  onDelete: state.isEmpty
                      ? null
                      : () => _confirmDelete(context, state.currentWord!.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Header Widget ─────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  final VocabularyState state;
  final VoidCallback onQuiz;

  const _HomeHeader({required this.state, required this.onQuiz});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          // App title
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Language Learning',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                '${state.learnedCount} of ${state.totalCount} words learned',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurface.withAlpha(140),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Quiz button
          _HeaderBtn(
            icon: Icons.quiz_rounded,
            label: 'Quiz',
            onTap: onQuiz,
            color: scheme.secondary,
          ),
          const SizedBox(width: 8),

          // Theme toggle
          _IconBtn(
            icon: state.isDarkMode
                ? Icons.wb_sunny_rounded
                : Icons.nightlight_round,
            onTap: () => context.read<VocabularyCubit>().toggleTheme(),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _HeaderBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: scheme.primary.withAlpha(15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 20, color: scheme.primary),
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final VocabularyState state;

  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress =
        state.totalCount == 0 ? 0.0 : state.learnedCount / state.totalCount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primary.withAlpha(20), scheme.primary.withAlpha(8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.primary.withAlpha(40)),
        ),
        child: Row(
          children: [
            // Progress circle
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5,
                    backgroundColor: scheme.primary.withAlpha(30),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Stats
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall Progress',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: scheme.primary.withAlpha(30),
                      valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${state.learnedCount} learned · ${state.totalCount - state.learnedCount} remaining',
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurface.withAlpha(140),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom Action Bar ─────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final VocabularyState state;
  final VoidCallback onAdd;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _BottomBar({
    required this.state,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          // Edit
          if (onEdit != null)
            _BarBtn(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: onEdit!,
              color: scheme.primary,
            ),
          if (onEdit != null) const SizedBox(width: 8),

          // Add (main)
          Expanded(
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withAlpha(80),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'Add Word',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Delete
          if (onDelete != null) const SizedBox(width: 8),
          if (onDelete != null)
            _BarBtn(
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              onTap: onDelete!,
              color: scheme.error,
            ),
        ],
      ),
    );
  }
}

class _BarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _BarBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
