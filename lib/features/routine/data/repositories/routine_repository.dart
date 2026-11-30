import 'package:my_drivly/core/services/hive_service.dart';
import 'package:my_drivly/core/storage/local_db.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import '../models/routine_item.dart';

class RoutineRepository {
  Stream<List<RoutineItem>> watchAll() =>
      LocalDb.watchList(LocalDb.routines).map(
        (list) => list.map(RoutineItem.fromJson).toList()
          ..sort((a, b) {
            final c = a.time.compareTo(b.time);
            return c != 0 ? c : a.sortOrder.compareTo(b.sortOrder);
          }),
      );

  Future<void> save(RoutineItem item) =>
      LocalDb.write(LocalDb.routines, item.id, item.toJson());

  Future<void> delete(String id) async {
    await LocalDb.remove(LocalDb.routines, id);
    final entries =
        await HiveService.instance.stringEntries(LocalDb.routineCompletions);
    for (final e in entries) {
      if (e.key.startsWith('$id|')) {
        await LocalDb.remove(LocalDb.routineCompletions, e.key);
      }
    }
  }

  static RoutineItem newRoutine() => RoutineItem(
        id: LocalDb.newId(),
        title: '',
        time: '08:00',
        sortOrder: DateTime.now().millisecondsSinceEpoch,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

  /// Routines scheduled for [date] (respects weekday filters + active flag).
  static List<RoutineItem> forDay(List<RoutineItem> all, DateTime date) =>
      all.where((r) => r.isActive && r.occursOn(date)).toList();

  // ---------- completions ----------

  static String completionKey(String routineId, DateTime date) =>
      '$routineId|${AppDate.dayKey(date)}';

  static Future<bool> isCompleted(String routineId, DateTime date) async {
    final v = await LocalDb.get(
        LocalDb.routineCompletions, completionKey(routineId, date));
    return v?['done'] == true;
  }

  static Future<void> setCompleted(
      String routineId, DateTime date, bool done) {
    return LocalDb.put(LocalDb.routineCompletions,
        completionKey(routineId, date), {
      'done': done,
      'date': AppDate.dayKey(date),
    });
  }

  /// Consecutive days (ending today, or yesterday if today isn't done yet)
  /// where every scheduled routine was completed.
  static Future<int> currentStreak(List<RoutineItem> routines) async {
    var streak = 0;
    var day = AppDate.today();
    if (!await _dayFullyDone(routines, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (await _dayFullyDone(routines, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
      if (streak > 3650) break;
    }
    return streak;
  }

  static Future<bool> _dayFullyDone(
      List<RoutineItem> routines, DateTime day) async {
    final todays = forDay(routines, day);
    if (todays.isEmpty) return false;
    for (final r in todays) {
      if (!await isCompleted(r.id, day)) return false;
    }
    return true;
  }
}
