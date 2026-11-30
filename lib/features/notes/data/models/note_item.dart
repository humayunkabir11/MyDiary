class NoteItem {
  final String id;
  final String title;
  final String content;
  final int colorIndex; // index into palette
  final bool isPinned;
  final String category;
  final int createdAt;
  final int updatedAt;

  NoteItem({
    required this.id,
    required this.title,
    required this.content,
    this.colorIndex = 0,
    this.isPinned = false,
    this.category = 'General',
    required this.createdAt,
    required this.updatedAt,
  });

  static const palette = [
    0xFFFFFFFF, // white
    0xFFFFF3C4, // yellow
    0xFFFFE0B2, // orange
    0xFFFFCDD2, // red/pink
    0xFFC8E6C9, // green
    0xFFBBDEFB, // blue
    0xFFD1C4E9, // purple
  ];

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        content: j['content']?.toString() ?? '',
        colorIndex: (j['colorIndex'] as num?)?.toInt() ?? 0,
        isPinned: j['isPinned'] == true,
        category: j['category']?.toString() ?? 'General',
        createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (j['updatedAt'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'colorIndex': colorIndex,
        'isPinned': isPinned,
        'category': category,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  NoteItem copyWith({
    String? title,
    String? content,
    int? colorIndex,
    bool? isPinned,
    String? category,
  }) =>
      NoteItem(
        id: id,
        title: title ?? this.title,
        content: content ?? this.content,
        colorIndex: colorIndex ?? this.colorIndex,
        isPinned: isPinned ?? this.isPinned,
        category: category ?? this.category,
        createdAt: createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
}
