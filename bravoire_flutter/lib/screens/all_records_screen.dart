import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart' show Share;
import '../models/bravo_note.dart';
import '../providers/bravo_provider.dart';
import '../providers/language_provider.dart';
import '../theme.dart';
import '../utils/pdf_export.dart';
import '../utils/storage.dart';
import '../widgets/note_card.dart';
import '../widgets/note_detail_sheet.dart';
import '../widgets/note_edit_sheet.dart';

class AllRecordsScreen extends ConsumerStatefulWidget {
  const AllRecordsScreen({super.key});

  @override
  ConsumerState<AllRecordsScreen> createState() => _AllRecordsScreenState();
}

class _AllRecordsScreenState extends ConsumerState<AllRecordsScreen> {
  String _searchQuery = '';
  final Set<String> _selectedIds = {};
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BravoNote> _filtered(List<BravoNote> all) {
    final sorted = [...all]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_searchQuery.isEmpty) return sorted;
    final q = _searchQuery.toLowerCase();
    return sorted
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q) ||
            n.tags.any((t) => t.toLowerCase().contains(q)))
        .toList();
  }

  void _deleteSelected() {
    final s = ref.read(stringsProvider);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.deleteNoteTitle),
        content: Text(s.deleteSelectedBody(_selectedIds.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(bravoProvider.notifier)
                  .deleteNotes(_selectedIds.toList());
              setState(() => _selectedIds.clear());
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

  void _exportSelected(List<BravoNote> display) {
    final s = ref.read(stringsProvider);
    final toExport =
        display.where((n) => _selectedIds.contains(n.id)).toList();
    Share.share(exportNotesToCsv(toExport), subject: s.exportSubject);
  }

  Future<void> _printSelectedPdf(List<BravoNote> display) async {
    final s = ref.read(stringsProvider);
    final toExport =
        display.where((n) => _selectedIds.contains(n.id)).toList();
    try {
      await Printing.layoutPdf(
        name: 'bravoire-notes.pdf',
        format: PdfPageFormat.a4,
        onLayout: (_) => buildNotesPdf(notes: toExport, strings: s),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.pdfExportFailed),
          backgroundColor: AppColors.destructive,
        ),
      );
    }
  }

  void _showDetail(BravoNote note) {
    showNoteDetailSheet(
      context: context,
      note: note,
      strings: ref.read(stringsProvider),
      onEdit: () => _showEdit(note),
    );
  }

  Future<void> _showEdit(BravoNote note) async {
    final s = ref.read(stringsProvider);
    final updated =
        await showNoteEditSheet(context: context, note: note, strings: s);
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

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final notesAsync = ref.watch(bravoProvider);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgFrom, AppColors.bgTo],
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                s.allRecords,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() {
                  _searchQuery = v;
                  _selectedIds.clear();
                }),
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: notesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (all) {
                  final display = _filtered(all);
                  final allSelected = display.isNotEmpty &&
                      _selectedIds.length == display.length;

                  return Column(
                    children: [
                      if (display.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                          child: Row(
                            children: [
                              Checkbox(
                                value: allSelected,
                                onChanged: (_) => setState(() {
                                  if (allSelected) {
                                    _selectedIds.clear();
                                  } else {
                                    _selectedIds.addAll(
                                        display.map((n) => n.id));
                                  }
                                }),
                                activeColor: AppColors.accent,
                              ),
                              Text(
                                s.selectAll,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              if (_selectedIds.isNotEmpty) ...[
                                TextButton(
                                  onPressed: _deleteSelected,
                                  child: Text(
                                    s.delete,
                                    style: const TextStyle(
                                      color: AppColors.destructive,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _exportSelected(display),
                                  child: Text(
                                    s.export,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _printSelectedPdf(display),
                                  child: Text(
                                    s.exportPdf,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      Expanded(
                        child: display.isEmpty
                            ? Center(
                                child: Text(
                                  _searchQuery.isNotEmpty
                                      ? s.noSearchResults
                                      : s.noNotes,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                    16, 4, 16, 16),
                                itemCount: display.length,
                                itemBuilder: (ctx, i) {
                                  final note = display[i];
                                  return NoteCard(
                                    note: note,
                                    selected:
                                        _selectedIds.contains(note.id),
                                    selectionMode: true,
                                    onTap: () => setState(() {
                                      if (_selectedIds.contains(note.id)) {
                                        _selectedIds.remove(note.id);
                                      } else {
                                        _selectedIds.add(note.id);
                                      }
                                    }),
                                    onDetailTap: () => _showDetail(note),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
