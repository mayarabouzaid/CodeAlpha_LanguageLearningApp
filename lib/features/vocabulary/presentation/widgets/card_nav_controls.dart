import 'package:flutter/material.dart';

class CardNavControls extends StatelessWidget {
  final int current;
  final int total;
  final bool canPrev;
  final bool canNext;
  final bool isFlipped;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onFlip;

  const CardNavControls({
    super.key,
    required this.current,
    required this.total,
    required this.canPrev,
    required this.canNext,
    required this.isFlipped,
    required this.onPrev,
    required this.onNext,
    required this.onFlip,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Dot indicators
        if (total <= 15)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              total,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == current ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == current
                      ? scheme.primary
                      : scheme.primary.withAlpha(60),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          )
        else
          Text(
            '${current + 1} / $total',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _NavBtn(
              icon: Icons.arrow_back_ios_rounded,
              enabled: canPrev,
              onTap: onPrev,
            ),
            // Flip button
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: FilledButton.icon(
                key: ValueKey(isFlipped),
                onPressed: onFlip,
                icon: Icon(
                  isFlipped
                      ? Icons.help_outline_rounded
                      : Icons.translate_rounded,
                  size: 18,
                ),
                label: Text(isFlipped ? 'Show Word' : 'Show Translation'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isFlipped ? scheme.secondary : scheme.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            _NavBtn(
              icon: Icons.arrow_forward_ios_rounded,
              enabled: canNext,
              onTap: onNext,
            ),
          ],
        ),
      ],
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _NavBtn(
      {required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: enabled ? scheme.primary.withAlpha(25) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(icon,
              size: 20,
              color: enabled
                  ? scheme.primary
                  : scheme.onSurface.withAlpha(60)),
        ),
      ),
    );
  }
}
