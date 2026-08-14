import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import '../l10n/app_strings.dart';
import '../models/bravo_note.dart';
import '../providers/bravo_provider.dart';
import '../providers/language_provider.dart';
import '../theme.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/bravo_drawer.dart';
import '../widgets/emotion_selector.dart';
import '../widgets/memory_card.dart';
import '../widgets/monthly_grass_chart.dart';
import '../widgets/note_detail_sheet.dart';
import '../utils/memory_utils.dart';
import '../widgets/weekly_emotion_chart.dart';
import 'all_records_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _contentController = TextEditingController();
  EmotionRating? _selectedEmotion;
  DateTime _calendarFocused = DateTime.now();
  int _tabIndex = 0;
  bool _showMonthlyChart = false;

  static const _chartModeKey = 'chart_mode_monthly';

  @override
  void initState() {
    super.initState();
    _loadChartMode();
  }

  Future<void> _loadChartMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isMonthly = prefs.getBool(_chartModeKey) ?? false;
    if (isMonthly != _showMonthlyChart) {
      setState(() => _showMonthlyChart = isMonthly);
    }
  }

  Future<void> _setChartMode(bool monthly) async {
    setState(() => _showMonthlyChart = monthly);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chartModeKey, monthly);
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _saveBravo() {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    final s = ref.read(stringsProvider);

    final note = ref
        .read(bravoProvider.notifier)
        .createNote(
          title: s.defaultNoteTitle,
          content: content,
          emotionRating: _selectedEmotion,
        );
    ref.read(bravoProvider.notifier).addNote(note);
    _contentController.clear();
    setState(() => _selectedEmotion = null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.bravoSavedSnack),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(bravoProvider);

    final s = ref.watch(stringsProvider);

    return Scaffold(
      drawer: const BravoDrawer(),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          BottomNavigationBar(
            currentIndex: _tabIndex,
            onTap: (i) => setState(() => _tabIndex = i),
            backgroundColor: AppColors.card,
            selectedItemColor: AppColors.accent,
            unselectedItemColor: AppColors.textPrimary,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: s.navHome,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.list_alt_outlined),
                activeIcon: const Icon(Icons.list_alt),
                label: s.navRecords,
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.bgFrom, AppColors.bgTo],
              ),
            ),
            child: SafeArea(
              child: notesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (notes) => _buildBody(notes),
              ),
            ),
          ),
          const AllRecordsScreen(),
        ],
      ),
    );
  }

  List<Widget> _buildMemorySection(List<BravoNote> notes, AppStrings s) {
    final memories = findMemories(notes, DateTime.now());
    if (memories.isEmpty) return const [];
    return [
      MemoryCard(
        memories: memories,
        strings: s,
        onTapNote: (note) => showNoteDetailSheet(
          context: context,
          note: note,
          strings: s,
        ),
      ),
      const SizedBox(height: 16),
    ];
  }

  Widget _buildBody(List<BravoNote> notes) {
    final s = ref.watch(stringsProvider);
    final bottomScrollPadding = MediaQuery.paddingOf(context).bottom + 88;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Builder(
            builder:
                (ctx) => IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textPrimary),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
          ),
          title: const Text(
            'Bravoire',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),

        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomScrollPadding),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 8),
              Center(
                child: Text(
                  s.hookOfDay(DateTime.now()),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 오늘의 브라보 입력 카드
              _SectionCard(
                title: s.todaysBravo,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _contentController,
                      minLines: 2,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: s.hintOfDay(DateTime.now()),
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    EmotionSelector(
                      selected: _selectedEmotion,
                      onSelect: (e) => setState(() => _selectedEmotion = e),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _saveBravo,
                      child: Text(s.saveButton),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 그날의 브라보 — 과거 같은 날 기록 회상
              ..._buildMemorySection(notes, s),

              // 감정 리듬 차트
              _SectionCard(
                title: s.emotionRhythm,
                trailing: _ChartToggle(
                  showMonthly: _showMonthlyChart,
                  weeklyLabel: s.weeklyView,
                  monthlyLabel: s.monthlyView,
                  onToggle: _setChartMode,
                ),
                child: _showMonthlyChart
                    ? MonthlyGrassChart(notes: notes)
                    : WeeklyEmotionChart(notes: notes),
              ),
              const SizedBox(height: 16),

              // 캘린더 히스토리
              _SectionCard(title: s.bravoHistory, child: _buildCalendar(notes)),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar(List<BravoNote> notes) {
    final events = <DateTime, List<BravoNote>>{};
    for (final note in notes) {
      final day = DateTime(
        note.createdAt.year,
        note.createdAt.month,
        note.createdAt.day,
      );
      events.putIfAbsent(day, () => []).add(note);
    }

    return TableCalendar(
      firstDay: DateTime(2020),
      lastDay: DateTime(2030),
      focusedDay: _calendarFocused,
      onPageChanged: (d) => setState(() => _calendarFocused = d),
      eventLoader: (d) {
        final key = DateTime(d.year, d.month, d.day);
        return events[key] ?? [];
      },
      calendarBuilders: CalendarBuilders(
        markerBuilder: (ctx, day, events) {
          if (events.isEmpty) return null;
          final noteList = events.cast<BravoNote>();
          final hasEmotion = noteList.any((n) => n.emotionRating != null);
          if (hasEmotion) {
            final lastEmotion =
                noteList
                    .lastWhere((n) => n.emotionRating != null)
                    .emotionRating!;
            return Positioned(
              bottom: 1,
              child: Text(
                lastEmotion.emoji,
                style: const TextStyle(fontSize: 10),
              ),
            );
          }
          return Positioned(
            bottom: 2,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          );
        },
      ),
      calendarStyle: CalendarStyle(
        selectedDecoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        todayDecoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.35),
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
        weekdayStyle: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        weekendStyle: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      rowHeight: 40,
      daysOfWeekHeight: 24,
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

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
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                if (trailing != null) ...[
                  const Spacer(),
                  trailing!,
                ],
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ChartToggle extends StatelessWidget {
  const _ChartToggle({
    required this.showMonthly,
    required this.weeklyLabel,
    required this.monthlyLabel,
    required this.onToggle,
  });

  final bool showMonthly;
  final String weeklyLabel;
  final String monthlyLabel;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ToggleChip(
          label: weeklyLabel,
          selected: !showMonthly,
          onTap: () => onToggle(false),
        ),
        const SizedBox(width: 4),
        _ToggleChip(
          label: monthlyLabel,
          selected: showMonthly,
          onTap: () => onToggle(true),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          // button-pill-tab: canvas bg + hairline border / active: ink-deep fill
          color: selected ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.hairline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            // selected: white label / normal: black label
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
