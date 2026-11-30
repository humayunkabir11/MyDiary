import 'dart:async';
import 'package:my_drivly/core/storage/local_db.dart';
import '../models/diary_entry.dart';

class DiaryRepository {
  Stream<List<DiaryEntry>> watchAll() =>
      LocalDb.watchList(LocalDb.diaryEntries).map(
        (list) => list.map(DiaryEntry.fromJson).toList()
          ..sort((a, b) => b.dayKey.compareTo(a.dayKey)),
      );

  Future<void> save(DiaryEntry entry) =>
      LocalDb.write(LocalDb.diaryEntries, entry.id, entry.toJson());

  Future<void> delete(String id) =>
      LocalDb.remove(LocalDb.diaryEntries, id);

  static DiaryEntry newEntry({String? dayKey, String content = ''}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return DiaryEntry(
      id: LocalDb.newId(),
      dayKey: dayKey ?? _todayKey(),
      content: content,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }
}
