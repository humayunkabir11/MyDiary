import 'package:my_drivly/core/storage/local_db.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import '../models/event_item.dart';

class EventRepository {
  Stream<List<EventItem>> watchAll() =>
      LocalDb.watchList(LocalDb.events).map(
        (list) => list.map(EventItem.fromJson).toList()
          ..sort((a, b) => a.dayKey.compareTo(b.dayKey)),
      );

  Future<void> save(EventItem event) =>
      LocalDb.write(LocalDb.events, event.id, event.toJson());

  Future<void> delete(String id) => LocalDb.remove(LocalDb.events, id);

  static EventItem newEvent() => EventItem(
        id: LocalDb.newId(),
        title: '',
        dayKey: AppDate.dayKey(AppDate.today()),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

  /// Events occurring on [date]; yearly events match month+day.
  static List<EventItem> onDay(List<EventItem> all, DateTime date) => all
      .where((e) {
        final d = AppDate.parseDay(e.dayKey);
        if (d == null) return false;
        if (e.repeatsYearly) return d.month == date.month && d.day == date.day;
        return AppDate.isSameDay(d, date);
      })
      .toList();

  /// Next upcoming events (incl. today) sorted by occurrence.
  static List<EventItem> upcoming(List<EventItem> all,
      {int limit = 5}) {
    final now = AppDate.today();
    final scored = <MapEntry<EventItem, DateTime>>[];
    for (final e in all) {
      final occ = e.nextOccurrence(now);
      if (occ != null) scored.add(MapEntry(e, occ));
    }
    scored.sort((a, b) => a.value.compareTo(b.value));
    return scored.take(limit).map((e) => e.key).toList();
  }
}
