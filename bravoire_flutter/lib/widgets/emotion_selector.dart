import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bravo_note.dart';
import '../providers/language_provider.dart';
import '../theme.dart';

class EmotionSelector extends ConsumerWidget {
  const EmotionSelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final EmotionRating? selected;
  final ValueChanged<EmotionRating?> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.todaysMood,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: EmotionRating.values.map((emotion) {
            final isSelected = selected == emotion;
            return GestureDetector(
              onTap: () => onSelect(isSelected ? null : emotion),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.accent : AppColors.muted,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
                child: Text(
                  emotion.emoji,
                  style: TextStyle(fontSize: isSelected ? 30 : 26),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
