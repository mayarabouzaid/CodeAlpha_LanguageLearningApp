import 'package:flutter/material.dart';
import '../../data/repositories/default_words.dart';

class CategorySelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categories = DefaultWords.categories;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected = cat == selected;
          final emoji = DefaultWords.categoryEmojis[cat] ?? '';

          return GestureDetector(
            onTap: () => onSelect(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? scheme.primary : scheme.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                '$emoji $cat',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : scheme.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
