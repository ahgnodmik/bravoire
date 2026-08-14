import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bravo_note.dart';
import '../providers/language_provider.dart';
import '../theme.dart';

class WeeklyEmotionChart extends ConsumerWidget {
  const WeeklyEmotionChart({super.key, required this.notes});

  final List<BravoNote> notes;

  List<({String label, double emotion, bool hasData})> _getWeeklyData(
      List<String> weekDayLabels) {
    final today = DateTime.now();
    return List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final dayNotes = notes.where((n) =>
          n.createdAt.year == date.year &&
          n.createdAt.month == date.month &&
          n.createdAt.day == date.day).toList();
      final emotionNotes =
          dayNotes.where((n) => n.emotionRating != null).toList();
      final avgEmotion = emotionNotes.isEmpty
          ? 0.0
          : emotionNotes.fold<int>(0, (s, n) => s + n.emotionRating!.value) /
              emotionNotes.length;
      return (
        label: weekDayLabels[date.weekday % 7],
        emotion: avgEmotion,
        hasData: emotionNotes.isNotEmpty,
      );
    });
  }

  String _emojiForValue(double value) {
    return switch (value.round()) {
      1 => '😞',
      2 => '😐',
      3 => '🙂',
      4 => '😊',
      5 => '😍',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final weekData = _getWeeklyData(s.weekDayLabels);
    const maxBarHeight = 80.0;

    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weekData.map((day) {
          final barH = day.hasData ? (day.emotion / 5) * maxBarHeight : 0.0;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (day.hasData)
                  Flexible(
                    child: Container(
                      width: double.infinity,
                      height: barH.clamp(4.0, maxBarHeight),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF5BAD8A), Color(0xFF3A8060)],
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(_emojiForValue(day.emotion),
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  day.label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
