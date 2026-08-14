import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/bravo_note.dart';
import '../providers/bravo_provider.dart';
import '../providers/language_provider.dart';
import '../theme.dart';
import 'note_card.dart';
import 'note_detail_sheet.dart';
import 'note_edit_sheet.dart';
import 'notification_settings_widget.dart';

class BravoDrawer extends ConsumerStatefulWidget {
  const BravoDrawer({super.key});

  @override
  ConsumerState<BravoDrawer> createState() => _BravoDrawerState();
}

class _BravoDrawerState extends ConsumerState<BravoDrawer> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<BravoNote> _notesForDay(List<BravoNote> all) {
    if (_selectedDay == null) return [];
    return all.where((n) {
      return n.createdAt.year == _selectedDay!.year &&
          n.createdAt.month == _selectedDay!.month &&
          n.createdAt.day == _selectedDay!.day;
    }).toList();
  }

  Map<DateTime, List<BravoNote>> _buildCalendarEvents(List<BravoNote> notes) {
    final map = <DateTime, List<BravoNote>>{};
    for (final note in notes) {
      final day = DateTime(
        note.createdAt.year,
        note.createdAt.month,
        note.createdAt.day,
      );
      map.putIfAbsent(day, () => []).add(note);
    }
    return map;
  }

  void _showNoteDetail(BravoNote note) {
    showNoteDetailSheet(
      context: context,
      note: note,
      strings: ref.read(stringsProvider),
      onEdit: () => _showNoteEdit(note),
    );
  }

  Future<void> _showNoteEdit(BravoNote note) async {
    final s = ref.read(stringsProvider);
    final updated = await showNoteEditSheet(
      context: context,
      note: note,
      strings: s,
    );
    if (updated != null && mounted) {
      await ref.read(bravoProvider.notifier).updateNote(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.editSavedSnack),
            duration: const Duration(seconds: 2),
            backgroundColor: AppColors.accent,
          ),
        );
      }
    }
  }

  void _confirmDelete(BravoNote note) {
    final s = ref.read(stringsProvider);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.deleteNoteTitle),
        content: Text(s.deleteNoteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(bravoProvider.notifier).deleteNote(note.id);
              Navigator.pop(context);
            },
            child: Text(
              s.delete,
              style: const TextStyle(color: AppColors.destructive),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(bravoProvider);
    final s = ref.watch(stringsProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Drawer(
      backgroundColor: AppColors.card,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Bravoire',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const _LanguageToggle(),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            Expanded(
              child: notesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (all) {
                  final events = _buildCalendarEvents(all);
                  final display = _notesForDay(all);

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Text(
                          s.browseNotes,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TableCalendar(
                        firstDay: DateTime(2020),
                        lastDay: DateTime(2030),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (d) =>
                            isSameDay(d, _selectedDay),
                        onDaySelected: (sel, foc) => setState(() {
                          _selectedDay = sel;
                          _focusedDay = foc;
                        }),
                        eventLoader: (d) {
                          final key = DateTime(d.year, d.month, d.day);
                          return events[key] ?? [];
                        },
                        calendarStyle: CalendarStyle(
                          markerDecoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                          outsideDaysVisible: false,
                        ),
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        daysOfWeekStyle: const DaysOfWeekStyle(
                          weekdayStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          weekendStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        rowHeight: 36,
                        daysOfWeekHeight: 24,
                      ),
                      Expanded(
                        child: display.isEmpty
                            ? Center(
                                child: Text(
                                  _selectedDay == null
                                      ? s.selectDatePrompt
                                      : s.noNotesForDate,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                    12, 4, 12, 16 + bottomInset),
                                itemCount: display.length,
                                itemBuilder: (ctx, i) {
                                  final note = display[i];
                                  return NoteCard(
                                    note: note,
                                    onTap: () => _showNoteDetail(note),
                                    onDetailTap: () =>
                                        _showNoteDetail(note),
                                    onLongPress: () =>
                                        _confirmDelete(note),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: NotificationSettingsWidget(compact: true),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.appInfo,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.version,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _showGuide(
                      context,
                      s.guideTitle,
                      s.guideContent,
                      s.cancel,
                    ),
                    child: Text(
                      s.userGuide,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.accent,
                        decoration: TextDecoration.underline,
                      ),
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

  void _showGuide(
    BuildContext context,
    String title,
    String content,
    String close,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(close),
          ),
        ],
      ),
    );
  }
}

class _LanguageToggle extends ConsumerWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnglish = ref.watch(languageProvider);

    return Semantics(
      label: 'Language',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => ref.read(languageProvider.notifier).toggle(),
        child: Container(
          height: 32,
          width: 74,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.bgTo,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                alignment: isEnglish
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                child: Container(
                  width: 34,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        'KO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isEnglish
                              ? AppColors.textSecondary
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'EN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isEnglish
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
