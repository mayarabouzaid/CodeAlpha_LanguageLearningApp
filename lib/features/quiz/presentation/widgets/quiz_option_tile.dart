import 'package:flutter/material.dart';
import '../../cubit/quiz_cubit.dart';

class QuizOptionTile extends StatelessWidget {
  final String text;
  final int index;
  final int? selectedIndex;
  final int correctIndex;
  final AnswerStatus status;
  final VoidCallback onTap;

  const QuizOptionTile({
    super.key,
    required this.text,
    required this.index,
    required this.selectedIndex,
    required this.correctIndex,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = selectedIndex == index;
    final hasAnswered = selectedIndex != null;

    // Determine color
    Color bgColor;
    Color borderColor;
    Color textColor;
    Widget? trailingIcon;

    if (!hasAnswered) {
      bgColor = scheme.surface;
      borderColor = scheme.primary.withAlpha(60);
      textColor = scheme.onSurface;
    } else if (index == correctIndex) {
      bgColor = const Color(0xFF43A047).withAlpha(30);
      borderColor = const Color(0xFF43A047);
      textColor = const Color(0xFF2E7D32);
      trailingIcon = const Icon(Icons.check_circle_rounded,
          color: Color(0xFF43A047), size: 22);
    } else if (isSelected) {
      bgColor = const Color(0xFFE53935).withAlpha(30);
      borderColor = const Color(0xFFE53935);
      textColor = const Color(0xFFC62828);
      trailingIcon = const Icon(Icons.cancel_rounded,
          color: Color(0xFFE53935), size: 22);
    } else {
      bgColor = scheme.surface;
      borderColor = scheme.onSurface.withAlpha(30);
      textColor = scheme.onSurface.withAlpha(120);
    }

    final letters = ['A', 'B', 'C', 'D'];

    return GestureDetector(
      onTap: hasAnswered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: isSelected && hasAnswered
              ? [
                  BoxShadow(
                    color: borderColor.withAlpha(60),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            // Letter badge
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: borderColor.withAlpha(hasAnswered ? 40 : 25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  letters[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: hasAnswered ? borderColor : scheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              trailingIcon,
            ],
          ],
        ),
      ),
    );
  }
}
