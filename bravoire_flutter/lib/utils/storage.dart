import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bravo_note.dart';

const _storageKey = 'bravoire_notes';

Future<List<BravoNote>> loadNotes() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString(_storageKey);
  if (data == null) return [];
  final list = jsonDecode(data) as List;
  return list.map((e) => BravoNote.fromJson(e as Map<String, dynamic>)).toList();
}

Future<void> saveNotes(List<BravoNote> notes) async {
  final prefs = await SharedPreferences.getInstance();
  final data = jsonEncode(notes.map((n) => n.toJson()).toList());
  await prefs.setString(_storageKey, data);
}

String exportNotesToCsv(List<BravoNote> notes) {
  const header = 'id,title,content,category,folder,createdAt,updatedAt,tags,isFavorite,emotionRating';
  final rows = notes.map((note) {
    final tags = note.tags.join('|');
    String escape(String s) => '"${s.replaceAll('"', '""')}"';
    return [
      note.id,
      escape(note.title),
      escape(note.content),
      note.category.label,
      note.folder.label,
      note.createdAt.toIso8601String(),
      note.updatedAt.toIso8601String(),
      escape(tags),
      note.isFavorite ? 'TRUE' : 'FALSE',
      note.emotionRating?.emoji ?? '',
    ].join(',');
  });
  return '$header\n${rows.join('\n')}';
}
