import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/media_item.dart';

/// Galeri erişiminin tek kapısı.
///
/// Tüm `photo_manager` çağrıları burada toplanır; UI hiçbir zaman
/// doğrudan platform kanalına dokunmaz.
class MediaService {
  /// Bir sayfada çekilen öğe sayısı (bellek dostu sayfalama).
  static const int pageSize = 80;

  final Map<String, AssetEntity> _entities = <String, AssetEntity>{};
  final Map<String, int> _sizes = <String, int>{};
  final Map<String, Future<int>> _pendingSizes = <String, Future<int>>{};

  // ------------------------------------------------------------------ izin

  Future<PermissionState> requestPermission() {
    return PhotoManager.requestPermissionExtend();
  }

  Future<PermissionState> currentPermission() async {
    try {
      return await PhotoManager.getPermissionState(
        requestOption: const PermissionRequestOption(),
      );
    } catch (_) {
      return PermissionState.denied;
    }
  }

  Future<void> openSettings() => PhotoManager.openSetting();

  // ---------------------------------------------------------------- albüm

  /// Cihazdaki tüm albümler (Tüm Galeri + Kamera + WhatsApp + Screenshots...).
  Future<List<AssetPathEntity>> loadAlbums({required RequestType type}) async {
    try {
      final List<AssetPathEntity> paths =
          await PhotoManager.getAssetPathList(
        type: type,
        hasAll: true,
        onlyAll: false,
      );
      return paths;
    } catch (error) {
      debugPrint('Albümler yüklenemedi: $error');
      return <AssetPathEntity>[];
    }
  }

  /// İstenen sıralama ile bir albüm açar.
  ///
  /// Sıralama, albümün `filterOption`'ına yazılır; böylece sayfalama
  /// (`getAssetListPaged`) doğrudan istenen sırada gelir. Bu yüzden tüm
  /// galeriyi belleğe almak gerekmez.
  Future<AssetPathEntity?> openAlbum({
    required String? albumId,
    required RequestType type,
    required bool ascending,
  }) async {
    final FilterOptionGroup filter = FilterOptionGroup(
      orders: <OrderOption>[
        OrderOption(type: OrderOptionType.createDate, asc: ascending),
      ],
    );

    List<AssetPathEntity> paths;
    try {
      paths = await PhotoManager.getAssetPathList(
        type: type,
        hasAll: true,
        onlyAll: false,
        filterOption: filter,
      );
    } catch (error) {
      debugPrint('Albüm açılamadı: $error');
      return null;
    }

    if (paths.isEmpty) return null;
    if (albumId == null) return paths.first;

    for (final AssetPathEntity path in paths) {
      if (path.id == albumId) return path;
    }
    // Albüm silinmiş olabilir; güvenli tarafa düş.
    return paths.first;
  }

  Future<int> albumCount(AssetPathEntity path) async {
    try {
      return await path.assetCountAsync;
    } catch (_) {
      return 0;
    }
  }

  // --------------------------------------------------------------- öğeler

  /// ID → AssetEntity çözümü, küçük bir LRU benzeri önbellekle.
  ///
  /// Yalnızca ekranda görünen kartlar için çağrılır; tüm galeri asla
  /// belleğe alınmaz.
  Future<AssetEntity?> entityOf(String id) async {
    final AssetEntity? cached = _entities[id];
    if (cached != null) return cached;

    try {
      final AssetEntity? entity = await AssetEntity.fromId(id);
      if (entity != null) {
        if (_entities.length > 240) {
          _entities.remove(_entities.keys.first);
        }
        _entities[id] = entity;
      }
      return entity;
    } catch (error) {
      debugPrint('Varlık çözümlenemedi ($id): $error');
      return null;
    }
  }

  AssetEntity? cachedEntity(String id) => _entities[id];

  // ------------------------------------------------------------- boyutlar

  int? cachedSize(String id) => _sizes[id];

  /// Dosya boyutu (bayt). Aynı öğe için eşzamanlı çağrılar tekilleştirilir.
  Future<int> sizeOf(MediaItem item) {
    final int? cached = _sizes[item.id];
    if (cached != null) return Future<int>.value(cached);

    final Future<int>? pending = _pendingSizes[item.id];
    if (pending != null) return pending;

    final Future<int> future = _computeSize(item.id);
    _pendingSizes[item.id] = future;
    return future.whenComplete(() => _pendingSizes.remove(item.id));
  }

  Future<int> _computeSize(String id) async {
    final AssetEntity? entity = await entityOf(id);
    if (entity == null) return 0;

    try {
      final File? file = await entity.file;
      if (file == null) return 0;
      final int length = await file.length();
      _sizes[id] = length;
      return length;
    } catch (error) {
      debugPrint('Boyut okunamadı ($id): $error');
      _sizes[id] = 0;
      return 0;
    }
  }

  /// Sıradaki kartlar için boyutları önceden hazırlar.
  ///
  /// [concurrency] sınırlıdır: aynı anda en fazla birkaç dosya okunur.
  Future<void> prefetchSizes(
    Iterable<MediaItem> items, {
    int concurrency = 3,
  }) async {
    final List<MediaItem> queue = items
        .where((MediaItem item) => !_sizes.containsKey(item.id))
        .toList(growable: false);
    if (queue.isEmpty) return;

    final int step = math.max(1, concurrency);
    for (int i = 0; i < queue.length; i += step) {
      final int end = math.min(i + step, queue.length);
      await Future.wait<int>(
        <Future<int>>[
          for (int j = i; j < end; j++) sizeOf(queue[j]),
        ],
      );
    }
  }

  // ---------------------------------------------------------------- silme

  /// Android 11+ scoped storage uyumlu toplu silme.
  ///
  /// Tek sistem onayı gösterir; yalnızca gerçekten silinen ID'leri döndürür.
  Future<List<String>> deletePermanently(List<String> ids) async {
    if (ids.isEmpty) return <String>[];
    try {
      final List<String> deleted =
          await PhotoManager.editor.deleteWithIds(ids);
      for (final String id in deleted) {
        _sizes.remove(id);
        _entities.remove(id);
      }
      return deleted;
    } catch (error) {
      debugPrint('Silme başarısız: $error');
      rethrow;
    }
  }

  void clearCaches() {
    _entities.clear();
    _sizes.clear();
    _pendingSizes.clear();
  }
}
