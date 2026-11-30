import 'package:my_drivly/core/storage/local_db.dart';
import '../models/task_item.dart';

class TaskRepository {
  Stream<List<TaskItem>> watchAll() =>
      LocalDb.watchList(LocalDb.tasks).map(
        (list) => list.map(TaskItem.fromJson).toList()
          ..sort((a, b) {
            // open tasks first, then by due date, then newest
            if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
            final ad = a.dueDayKey ?? '9999-99-99';
            final bd = b.dueDayKey ?? '9999-99-99';
            final cmp = ad.compareTo(bd);
            if (cmp != 0) return cmp;
            return b.createdAt.compareTo(a.createdAt);
          }),
      );

  Future<void> save(TaskItem task) =>
      LocalDb.write(LocalDb.tasks, task.id, task.toJson());

  Future<void> delete(String id) => LocalDb.remove(LocalDb.tasks, id);

  Future<void> toggleDone(TaskItem task) => save(
        task.copyWith(
          isDone: !task.isDone,
          doneAt: !task.isDone ? DateTime.now().millisecondsSinceEpoch : null,
        ),
      );

  static TaskItem newTask() => TaskItem(
        id: LocalDb.newId(),
        title: '',
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );
}
