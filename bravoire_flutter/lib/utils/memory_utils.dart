import '../models/bravo_note.dart';

/// 회상 카드 기간 — 노출 순서: 1년 전, 반년 전, 한 달 전
enum MemoryPeriod { yearAgo, halfYearAgo, monthAgo }

class MemoryEntry {
  const MemoryEntry({
    required this.period,
    required this.note,
    required this.extraCount,
  });

  final MemoryPeriod period;
  final BravoNote note;

  /// 같은 날 기록이 여러 개일 때 대표 1개 외 나머지 수
  final int extraCount;
}

/// [date]에서 [months]개월 전 날짜. 대상 월에 없는 일자는 말일로 보정
/// (예: 8/31의 6개월 전 → 2/28).
DateTime shiftMonthsBack(DateTime date, int months) {
  final firstOfTarget = DateTime(date.year, date.month - months, 1);
  final lastDay =
      DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
  final day = date.day > lastDay ? lastDay : date.day;
  return DateTime(firstOfTarget.year, firstOfTarget.month, day);
}

bool _sameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// [today] 기준 1년/반년/한 달 전 같은 날짜의 기록을 찾는다.
/// 기간별 최신 1개 + 나머지 개수. 해당 없는 기간은 결과에서 제외.
List<MemoryEntry> findMemories(List<BravoNote> notes, DateTime today) {
  const periodMonths = {
    MemoryPeriod.yearAgo: 12,
    MemoryPeriod.halfYearAgo: 6,
    MemoryPeriod.monthAgo: 1,
  };

  final result = <MemoryEntry>[];
  for (final entry in periodMonths.entries) {
    final target = shiftMonthsBack(today, entry.value);
    final matched = notes
        .where((n) => _sameDate(n.createdAt, target))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (matched.isNotEmpty) {
      result.add(MemoryEntry(
        period: entry.key,
        note: matched.first,
        extraCount: matched.length - 1,
      ));
    }
  }
  return result;
}
