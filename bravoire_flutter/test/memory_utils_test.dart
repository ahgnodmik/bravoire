import 'package:flutter_test/flutter_test.dart';
import 'package:bravoire/models/bravo_note.dart';
import 'package:bravoire/utils/memory_utils.dart';

BravoNote note(String id, DateTime createdAt) => BravoNote(
      id: id,
      title: 'title-$id',
      content: 'content-$id',
      category: NoteCategory.daily,
      folder: NoteFolder.basic,
      createdAt: createdAt,
      updatedAt: createdAt,
      tags: const [],
      isFavorite: false,
    );

void main() {
  group('shiftMonthsBack', () {
    test('normal shift', () {
      expect(shiftMonthsBack(DateTime(2026, 8, 15), 12), DateTime(2025, 8, 15));
      expect(shiftMonthsBack(DateTime(2026, 8, 15), 6), DateTime(2026, 2, 15));
      expect(shiftMonthsBack(DateTime(2026, 8, 15), 1), DateTime(2026, 7, 15));
    });

    test('clamps to last day of shorter month', () {
      // 8/31 → 6개월 전 2월: 평년 28일
      expect(shiftMonthsBack(DateTime(2026, 8, 31), 6), DateTime(2026, 2, 28));
      // 윤년 2월
      expect(shiftMonthsBack(DateTime(2028, 8, 31), 6), DateTime(2028, 2, 29));
      // 3/31 → 1개월 전 2월
      expect(shiftMonthsBack(DateTime(2026, 3, 31), 1), DateTime(2026, 2, 28));
    });

    test('crosses year boundary', () {
      expect(shiftMonthsBack(DateTime(2026, 1, 10), 6), DateTime(2025, 7, 10));
    });
  });

  group('findMemories', () {
    final today = DateTime(2026, 8, 15);

    test('empty notes -> empty result', () {
      expect(findMemories([], today), isEmpty);
    });

    test('no matching dates -> empty result', () {
      final notes = [note('a', DateTime(2026, 8, 14))];
      expect(findMemories(notes, today), isEmpty);
    });

    test('finds year/half-year/month ago in order', () {
      final notes = [
        note('m', DateTime(2026, 7, 15, 9)),
        note('h', DateTime(2026, 2, 15, 9)),
        note('y', DateTime(2025, 8, 15, 9)),
      ];
      final result = findMemories(notes, today);
      expect(result.map((e) => e.period), [
        MemoryPeriod.yearAgo,
        MemoryPeriod.halfYearAgo,
        MemoryPeriod.monthAgo,
      ]);
      expect(result.map((e) => e.note.id), ['y', 'h', 'm']);
      expect(result.every((e) => e.extraCount == 0), isTrue);
    });

    test('multiple notes on same day -> latest one + extraCount', () {
      final notes = [
        note('old', DateTime(2025, 8, 15, 8)),
        note('new', DateTime(2025, 8, 15, 21)),
      ];
      final result = findMemories(notes, today);
      expect(result.single.note.id, 'new');
      expect(result.single.extraCount, 1);
    });

    test('time of day is ignored for matching', () {
      final notes = [note('y', DateTime(2025, 8, 15, 23, 59))];
      expect(findMemories(notes, today).single.note.id, 'y');
    });
  });
}
