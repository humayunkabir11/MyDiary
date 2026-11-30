import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/dev_log.dart';

class HiveService {
  // ----------------------------------------------------------
  // SINGLETON SETUP
  // ----------------------------------------------------------
  HiveService._internal();

  static final HiveService _instance = HiveService._internal();

  factory HiveService() => _instance;

  static HiveService get instance => _instance;

  // ----------------------------------------------------------
  final String _tag = 'HIVE';
  final Map<String, Box> _boxes = {};

  static const String _secureKeyName = 'hive_encryption_key';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  bool _initialized = false;

  // ----------------------------------------------------------
  // INIT (Call once in main)
  // ----------------------------------------------------------
  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    _initialized = true;

    devLog(tag: _tag, payload: {'status': 'Hive initialized'});
  }

  // ----------------------------------------------------------
  // ENCRYPTION KEY
  // ----------------------------------------------------------
  Future<Uint8List> _getEncryptionKey() async {
    final storedKey = await _secureStorage.read(key: _secureKeyName);

    if (storedKey != null) {
      return Uint8List.fromList(base64Url.decode(storedKey));
    }

    final Uint8List key = Uint8List.fromList(Hive.generateSecureKey());

    await _secureStorage.write(
      key: _secureKeyName,
      value: base64UrlEncode(key),
    );

    return key;
  }

  // ----------------------------------------------------------
  // OPEN BOX (LAZY + SAFE)
  // ----------------------------------------------------------
  Future<Box<T>> _openBox<T>(String boxName) async {
    if (_boxes.containsKey(boxName)) {
      return _boxes[boxName] as Box<T>;
    }

    final encryptionKey = await _getEncryptionKey();

    try {
      final box = await Hive.openBox<T>(
        boxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );

      _boxes[boxName] = box;
      return box;
    } catch (e) {
      devLog(
        tag: _tag,
        payload: {
          'error': 'Corrupted box detected, recreating',
          'box': boxName,
          'exception': e.toString(),
        },
      );

      await Hive.deleteBoxFromDisk(boxName);

      final box = await Hive.openBox<T>(
        boxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );

      _boxes[boxName] = box;
      return box;
    }
  }

  // ----------------------------------------------------------
  // PUT
  // ----------------------------------------------------------
  Future<void> put<T>({
    required String boxName,
    required String key,
    required T value,
  }) async {
    final box = await _openBox<T>(boxName);
    await box.put(key, value);
  }

  // ----------------------------------------------------------
  // GET
  // ----------------------------------------------------------
  Future<T?> get<T>({required String boxName, required String key}) async {
    final box = await _openBox<T>(boxName);
    return box.get(key);
  }

  // ----------------------------------------------------------
  // DELETE KEY
  // ----------------------------------------------------------
  Future<void> delete({required String boxName, required String key}) async {
    final box = await _openBox(boxName);
    await box.delete(key);
  }

  // ----------------------------------------------------------
  // CLEAR SINGLE BOX
  // ----------------------------------------------------------
  Future<void> clearBox(String boxName) async {
    final box = await _openBox<String>(boxName);
    await box.clear();
  }

  // ----------------------------------------------------------
  // OPEN STRING BOX (JSON document store)
  // ----------------------------------------------------------
  Future<Box<String>> openStringBox(String boxName) async {
    return _openBox<String>(boxName);
  }

  // ----------------------------------------------------------
  // WATCH BOX CHANGES
  // ----------------------------------------------------------
  Future<Stream<BoxEvent>> watchBox(String boxName) async {
    final box = await _openBox<String>(boxName);
    return box.watch();
  }

  // ----------------------------------------------------------
  // ALL ENTRIES (key -> value)
  // ----------------------------------------------------------
  Future<List<MapEntry<String, String>>> stringEntries(
    String boxName,
  ) async {
    final box = await _openBox<String>(boxName);
    final entries = <MapEntry<String, String>>[];
    for (final key in box.keys) {
      final value = box.get(key);
      if (value != null) {
        entries.add(MapEntry(key.toString(), value));
      }
    }
    return entries;
  }

  // ----------------------------------------------------------
  // CLEAR ALL (LOGOUT / RESET)
  // ----------------------------------------------------------
  Future<void> clearAll() async {
    for (final entry in _boxes.entries) {
      await entry.value.clear();
      await entry.value.close();
      await Hive.deleteBoxFromDisk(entry.key);
    }

    _boxes.clear();

    devLog(tag: _tag, payload: {'status': 'All Hive data cleared'});
  }
}
