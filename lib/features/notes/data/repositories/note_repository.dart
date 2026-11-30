import 'package:my_drivly/core/storage/local_db.dart';
import '../models/note_item.dart';

class NoteRepository {
  Stream<List<NoteItem>> watchAll() =>
      LocalDb.watchList(LocalDb.notes).map(
        (list) => list.map(NoteItem.fromJson).toList()
          ..sort((a, b) {
            if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
            return b.updatedAt.compareTo(a.updatedAt);
          }),
      );

  Future<void> save(NoteItem note) =>
      LocalDb.write(LocalDb.notes, note.id, note.toJson());

  Future<void> delete(String id) => LocalDb.remove(LocalDb.notes, id);

  static NoteItem newNote() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return NoteItem(
      id: LocalDb.newId(),
      title: '',
      content: '',
      createdAt: now,
      updatedAt: now,
    );
  }
}
