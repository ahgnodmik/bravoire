import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bravo_note.dart';
import '../theme.dart';
import '../utils/memory_utils.dart';

/// 홈 회상 카드 — 1년 전/반년 전/한 달 전 오늘의 기록
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.memories,
    required this.strings,
    required this.onTapNote,
  });

  final List<MemoryEntry> memories;
  final AppStrings strings;
  final void Function(BravoNote note) onTapNote;

  String _periodLabel(MemoryPeriod period) => switch (period) {
        MemoryPeriod.yearAgo => strings.memoryYearAgo,
        MemoryPeriod.halfYearAgo => strings.memoryHalfYearAgo,
        MemoryPeriod.monthAgo => strings.memoryMonthAgo,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('👏', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  strings.memoriesTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < memories.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _MemoryTile(
                entry: memories[i],
                label: _periodLabel(memories[i].period),
                moreLabel: memories[i].extraCount > 0
                    ? strings.memoriesMore(memories[i].extraCount)
                    : null,
                onTap: () => onTapNote(memories[i].note),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  const _MemoryTile({
    required this.entry,
    required this.label,
    required this.onTap,
    this.moreLabel,
  });

  final MemoryEntry entry;
  final String label;
  final String? moreLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final note = entry.note;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (note.emotionRating != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    note.emotionRating!.emoji,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
                const Spacer(),
                if (moreLabel != null)
                  Text(
                    moreLabel!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
