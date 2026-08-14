import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/bravo_note.dart';
import '../utils/storage.dart';

const _uuid = Uuid();

class BravoNotifier extends AsyncNotifier<List<BravoNote>> {
  @override
  Future<List<BravoNote>> build() async {
    return loadNotes();
  }

  Future<void> addNote(BravoNote note) async {
    final notes = <BravoNote>[...(state.value ?? []), note];
    state = AsyncData(notes);
    await saveNotes(notes);
  }

  Future<void> updateNote(BravoNote note) async {
    final notes = (state.value ?? [])
        .map((n) => n.id == note.id ? note : n)
        .toList();
    state = AsyncData(notes);
    await saveNotes(notes);
  }

  Future<void> deleteNote(String id) async {
    final notes = (state.value ?? []).where((n) => n.id != id).toList();
    state = AsyncData(notes);
    await saveNotes(notes);
  }

  Future<void> deleteNotes(List<String> ids) async {
    final idSet = ids.toSet();
    final notes = (state.value ?? []).where((n) => !idSet.contains(n.id)).toList();
    state = AsyncData(notes);
    await saveNotes(notes);
  }

  BravoNote createNote({
    required String content,
    String title = '오늘의 브라보',
    EmotionRating? emotionRating,
    NoteCategory category = NoteCategory.daily,
    NoteFolder folder = NoteFolder.basic,
    List<String> tags = const [],
  }) {
    final now = DateTime.now();
    return BravoNote(
      id: _uuid.v4(),
      title: title,
      content: content,
      category: category,
      folder: folder,
      createdAt: now,
      updatedAt: now,
      tags: tags,
      isFavorite: false,
      emotionRating: emotionRating,
    );
  }
}

final bravoProvider = AsyncNotifierProvider<BravoNotifier, List<BravoNote>>(
  BravoNotifier.new,
);

