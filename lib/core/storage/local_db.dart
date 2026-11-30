import 'dart:convert';
import 'dart:math';

import 'package:my_drivly/core/services/hive_service.dart';

/// Box names for every local-first module.
class LocalDb {
  LocalDb._();

  static const String diaryEntries = 'diary_entries';
  static const String tasks = 'tasks';
  static const String notes = 'notes';
  static const String routines = 'routines';
  static const String routineCompletions = 'routine_completions';
  static const String events = 'events';
  static const String profile = 'profile';

  static String newId() {
    final rand = Random().nextInt(0xFFFFFF).toRadixString(16);
    return '${DateTime.now().microsecondsSinceEpoch}-$rand';
  }

  static Future<List<Map<String, dynamic>>> read(String boxName) async {
    final entries = await HiveService.instance.stringEntries(boxName);
    return entries
        .map((e) {
          try {
            final decoded = jsonDecode(e.value);
            if (decoded is Map<String, dynamic>) {
              decoded['id'] ??= e.key;
              return decoded;
            }
          } catch (_) {}
          return null;
        })
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  static Future<void> write(
    String boxName,
    String id,
    Map<String, dynamic> data,
  ) async {
    final box = await HiveService.instance.openStringBox(boxName);
    await box.put(id, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> get(String boxName, String key) async {
    final box = await HiveService.instance.openStringBox(boxName);
    final raw = box.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> put(
    String boxName,
    String key,
    Map<String, dynamic> data,
  ) async {
    final box = await HiveService.instance.openStringBox(boxName);
    await box.put(key, jsonEncode(data));
  }

  static Future<void> remove(String boxName, String id) async {
    final box = await HiveService.instance.openStringBox(boxName);
    await box.delete(id);
  }

  static Future<void> clear(String boxName) async {
    await HiveService.instance.clearBox(boxName);
  }

  /// Emits the full decoded list whenever the box changes.
  static Stream<List<Map<String, dynamic>>> watchList(String boxName) async* {
    yield await read(boxName);
    final events = await HiveService.instance.watchBox(boxName);
    await for (final _ in events) {
      yield await read(boxName);
    }
  }
}
