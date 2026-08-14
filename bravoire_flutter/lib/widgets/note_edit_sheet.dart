import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bravo_note.dart';
import '../theme.dart';
import 'emotion_selector.dart';

Future<BravoNote?> showNoteEditSheet({
  required BuildContext context,
  required BravoNote note,
  required AppStrings strings,
}) {
  return showModalBottomSheet<BravoNote>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _NoteEditSheet(note: note, strings: strings),
  );
}

class _NoteEditSheet extends StatefulWidget {
  const _NoteEditSheet({required this.note, required this.strings});

  final BravoNote note;
  final AppStrings strings;

  @override
  State<_NoteEditSheet> createState() => _NoteEditSheetState();
}

class _NoteEditSheetState extends State<_NoteEditSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  EmotionRating? _emotion;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _emotion = widget.note.emotionRating;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    final title = _titleController.text.trim();
    Navigator.pop(
      context,
      widget.note.copyWith(
        title: title.isEmpty ? widget.strings.defaultNoteTitle : title,
        content: content,
        emotionRating: _emotion,
        clearEmotion: _emotion == null,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.editNote,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(labelText: s.titleLabel),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(hintText: s.bravoHint),
          ),
          const SizedBox(height: 12),
          EmotionSelector(
            selected: _emotion,
            onSelect: (e) => setState(() => _emotion = e),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _save,
            child: Text(s.saveButton),
          ),
        ],
      ),
    );
  }
}
