import 'package:flutter/material.dart';
import '../models/bravo_note.dart';
import '../theme.dart';

class MonthlyGrassChart extends StatelessWidget {
  const MonthlyGrassChart({super.key, required this.notes});

  final List<BravoNote> notes;

  // index 0 = no record, 1–5 = emotion level
  static const _grassColors = [
    Color(0xFFDDE1E7),
    Color(0xFFD4EDCD),
    Color(0xFFA3D99A),
    Color(0xFF6EC265),
    Color(0xFF43A83A),
    Color(0xFF1E7A16),
  ];

  static const _noteOnlyColor = Color(0xFFBDD4F0);

  Color _cellColor(bool hasRecord, double? avg) {
    if (!hasRecord) return _grassColors[0];
    if (avg == null) return _noteOnlyColor;
    return _grassColors[avg.round().clamp(1, 5)];
  }

  @override
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    // Build day data
    final dayData = <int, (bool, double?)>{};
    for (int d = 1; d <= daysInMonth; d++) {
      final dayNotes = notes
          .where((n) =>
              n.createdAt.year == now.year &&
              n.createdAt.month == now.month &&
              n.createdAt.day == d)
          .toList();
      if (dayNotes.isEmpty) {
        dayData[d] = (false, null);
      } else {
        final withEmotion =
            dayNotes.where((n) => n.emotionRating != null).toList();
        if (withEmotion.isEmpty) {
          dayData[d] = (true, null);
        } else {
          final avg =
              withEmotion.fold<int>(0, (s, n) => s + n.emotionRating!.value) /
                  withEmotion.length;
          dayData[d] = (true, avg);
        }
      }
    }

    return Container(
      height: 120,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        const gap = 3.0;
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        // 행 수를 2~8로 시도해 셀 크기가 가장 큰 조합을 선택
        double bestCell = 0;
        int bestCols = 7;
        int bestRows = 5;
        for (int rows = 2; rows <= 8; rows++) {
          final cols = (daysInMonth / rows).ceil();
          final cellFromH = (h - gap * (rows - 1)) / rows;
          final cellFromW = (w - gap * (cols - 1)) / cols;
          final cell = cellFromH < cellFromW ? cellFromH : cellFromW;
          if (cell > bestCell) {
            bestCell = cell;
            bestCols = cols;
            bestRows = rows;
          }
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(bestRows, (r) {
            return Padding(
              padding: EdgeInsets.only(bottom: r < bestRows - 1 ? gap : 0),
              child: Row(
                children: List.generate(bestCols, (col) {
                  final day = r * bestCols + col + 1;
                  final isLast = col == bestCols - 1;
                  if (day > daysInMonth) {
                    return SizedBox(width: bestCell + (isLast ? 0 : gap));
                  }
                  final (hasRecord, avg) = dayData[day]!;
                  final isToday = day == now.day;
                  final isFuture = day > now.day;

                  return Padding(
                    padding: EdgeInsets.only(right: isLast ? 0 : gap),
                    child: Container(
                      width: bestCell,
                      height: bestCell,
                      decoration: BoxDecoration(
                        color: isFuture
                            ? _grassColors[0].withValues(alpha: 0.5)
                            : _cellColor(hasRecord, avg),
                        borderRadius: BorderRadius.circular(2),
                        border: isToday
                            ? Border.all(color: AppColors.accent, width: 1.5)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        );
      }),
    );
  }
}
