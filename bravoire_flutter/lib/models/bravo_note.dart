enum EmotionRating {
  veryBad('😞', 1),
  bad('😐', 2),
  normal('🙂', 3),
  good('😊', 4),
  veryGood('😍', 5);

  const EmotionRating(this.emoji, this.value);
  final String emoji;
  final int value;

  static EmotionRating? fromEmoji(String emoji) {
    for (final e in values) {
      if (e.emoji == emoji) return e;
    }
    return null;
  }
}

enum NoteCategory {
  daily('일상'),
  travel('여행'),
  food('음식'),
  hobby('취미'),
  etc('기타');

  const NoteCategory(this.label);
  final String label;

  static NoteCategory fromLabel(String label) {
    return values.firstWhere((e) => e.label == label, orElse: () => daily);
  }
}

enum NoteFolder {
  basic('기본'),
  important('중요'),
  archived('보관');

  const NoteFolder(this.label);
  final String label;

  static NoteFolder fromLabel(String label) {
    return values.firstWhere((e) => e.label == label, orElse: () => basic);
  }
}

class BravoNote {
  final String id;
  final String title;
  final String content;
  final NoteCategory category;
  final NoteFolder folder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final bool isFavorite;
  final EmotionRating? emotionRating;

  const BravoNote({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.folder,
    required this.createdAt,
    required this.updatedAt,
    required this.tags,
    required this.isFavorite,
    this.emotionRating,
  });

  BravoNote copyWith({
    String? id,
    String? title,
    String? content,
    NoteCategory? category,
    NoteFolder? folder,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavorite,
    EmotionRating? emotionRating,
    bool clearEmotion = false,
  }) {
    return BravoNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      folder: folder ?? this.folder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      emotionRating: clearEmotion ? null : (emotionRating ?? this.emotionRating),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category.label,
        'folder': folder.label,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'tags': tags,
        'isFavorite': isFavorite,
        'emotionRating': emotionRating?.emoji,
      };

  factory BravoNote.fromJson(Map<String, dynamic> json) => BravoNote(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        category: NoteCategory.fromLabel(json['category'] as String? ?? '일상'),
        folder: NoteFolder.fromLabel(json['folder'] as String? ?? '기본'),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        tags: List<String>.from(json['tags'] as List? ?? []),
        isFavorite: json['isFavorite'] as bool? ?? false,
        emotionRating: json['emotionRating'] != null
            ? EmotionRating.fromEmoji(json['emotionRating'] as String)
            : null,
      );
}
