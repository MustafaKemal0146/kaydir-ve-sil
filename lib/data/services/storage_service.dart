import 'package:hive_flutter/hive_flutter.dart';

import '../models/media_item.dart';

/// Hive üzerinde kalıcı yerel depolama.
///
/// - `seen`   : Sağa kaydırılan (kalsın) medya ID'leri — anahtar bazlı, O(1).
/// - `trash`  : Silme kuyruğu: ID → boyut/tür/tarih meta verisi.
/// - `settings`: Kullanıcı tercihleri, seçili albüm, filtreler.
/// - `stats`  : Ömür boyu silinen adet ve açılan alan.
class StorageService {
  StorageService._({
    required Box<dynamic> settings,
    required Box<dynamic> trash,
    required Box<dynamic> seen,
    required Box<dynamic> stats,
  })  : _settings = settings,
        _trash = trash,
        _seen = seen,
        _stats = stats;

  static const String _settingsBox = 'kvs_settings';
  static const String _trashBox = 'kvs_trash';
  static const String _seenBox = 'kvs_seen';
  static const String _statsBox = 'kvs_stats';

  final Box<dynamic> _settings;
  final Box<dynamic> _trash;
  final Box<dynamic> _seen;
  final Box<dynamic> _stats;

  static Future<StorageService> open() async {
    await Hive.initFlutter();
    final Box<dynamic> settings = await Hive.openBox<dynamic>(_settingsBox);
    final Box<dynamic> trash = await Hive.openBox<dynamic>(_trashBox);
    final Box<dynamic> seen = await Hive.openBox<dynamic>(_seenBox);
    final Box<dynamic> stats = await Hive.openBox<dynamic>(_statsBox);
    return StorageService._(
      settings: settings,
      trash: trash,
      seen: seen,
      stats: stats,
    );
  }

  // ---------------------------------------------------------------- ayarlar

  T read<T>(String key, T fallback) {
    final Object? value = _settings.get(key);
    if (value is T) return value;
    return fallback;
  }

  Future<void> write(String key, Object? value) => _settings.put(key, value);

  // ------------------------------------------------------------- incelenen

  Set<String> readSeen() {
    return _seen.keys.map((Object? key) => key.toString()).toSet();
  }

  bool isSeen(String id) => _seen.containsKey(id);

  Future<void> markSeen(String id) => _seen.put(id, 1);

  Future<void> unmarkSeen(String id) => _seen.delete(id);

  Future<void> clearSeen() => _seen.clear();

  int get seenCount => _seen.length;

  // --------------------------------------------------------- silme kuyruğu

  Map<String, TrashEntry> readTrash() {
    final Map<String, TrashEntry> result = <String, TrashEntry>{};
    for (final Object? key in _trash.keys) {
      final Object? raw = _trash.get(key);
      if (raw is Map) {
        result[key.toString()] = TrashEntry.fromMap(raw, key.toString());
      }
    }
    return result;
  }

  Future<void> putTrash(TrashEntry entry) => _trash.put(entry.id, entry.toMap());

  Future<void> removeTrash(String id) => _trash.delete(id);

  Future<void> clearTrash() => _trash.clear();

  // ------------------------------------------------------------ istatistik

  LifetimeStats readStats() {
    return LifetimeStats(
      deletedCount: _asInt(_stats.get('deleted')),
      freedBytes: _asInt(_stats.get('freed')),
    );
  }

  Future<void> writeStats(LifetimeStats stats) async {
    await _stats.put('deleted', stats.deletedCount);
    await _stats.put('freed', stats.freedBytes);
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
