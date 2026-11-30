import 'package:my_drivly/core/utils/app_date.dart';

class DiaryEntry {
  final String id;
  final String dayKey; // yyyy-MM-dd
  final String content;
  final String mood; // e.g. 'great','good','okay','low'
  final String category;
  final List<String> imagePaths;
  final bool isFavorite;
  final int createdAt;
  final int updatedAt;

  DiaryEntry({
    required this.id,
    required this.dayKey,
    required this.content,
    this.mood = '',
    this.category = 'Personal',
    this.imagePaths = const [],
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> j) => DiaryEntry(
        id: j['id']?.toString() ?? '',
        dayKey: j['dayKey']?.toString() ?? AppDate.dayKey(AppDate.today()),
        content: j['content']?.toString() ?? '',
        mood: j['mood']?.toString() ?? '',
        category: j['category']?.toString() ?? 'Personal',
        imagePaths:
            (j['imagePaths'] as List?)?.map((e) => e.toString()).toList() ??
                const [],
        isFavorite: j['isFavorite'] == true,
        createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (j['updatedAt'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayKey': dayKey,
        'content': content,
        'mood': mood,
        'category': category,
        'imagePaths': imagePaths,
        'isFavorite': isFavorite,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  DiaryEntry copyWith({
    String? content,
    String? mood,
    String? category,
    List<String>? imagePaths,
    bool? isFavorite,
  }) =>
      DiaryEntry(
        id: id,
        dayKey: dayKey,
        content: content ?? this.content,
        mood: mood ?? this.mood,
        category: category ?? this.category,
        imagePaths: imagePaths ?? this.imagePaths,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
}
