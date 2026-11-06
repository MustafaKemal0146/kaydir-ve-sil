import 'dart:math' as math;

import 'package:photo_manager/photo_manager.dart';

import 'models/app_settings.dart';
import 'models/media_item.dart';
import 'services/media_service.dart';

/// Kart destesini besleyen sayfalı kaynak.
///
/// Hiçbir zaman tüm galeri belleğe alınmaz:
/// * `shuffle`  → sayfa indeksleri karıştırılır, sayfalar rasgele çekilir.
/// * `largest`  → sayfa penceresi içindeki dosyalar boyuta göre sıralanır.
/// * `oldest` / `newest` → albüm zaten tarih sıralıdır, sayfalar sırayla gelir.
class GalleryDeckSource {
  GalleryDeckSource({
    required this.media,
    required this.path,
    required this.strategy,
    required Set<String> excluded,
    int? seed,
  })  : _excluded = excluded,
        _random = math.Random(seed);

  final MediaService media;
  final AssetPathEntity path;
  final SortStrategy strategy;

  /// İncelenenler, silme kuyruğu ve bu oturumda gösterilenler.
  final Set<String> _excluded;
  final math.Random _random;

  final List<MediaItem> _buffer = <MediaItem>[];
  final List<int> _pageOrder = <int>[];
  int _pageCursor = 0;
  int _pageCount = 0;
  int _total = 0;
  bool _initialized = false;
  bool _drained = false;

  int get total => _total;
  bool get isDrained => _drained;
  bool get hasBufferedItems => _buffer.isNotEmpty;

  /// Kullanıcı bir öğeyi geri aldığında tekrar havuza düşmesin.
  void exclude(String id) => _excluded.add(id);

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      _total = await path.assetCountAsync;
    } catch (_) {
      _total = 0;
    }
    _pageCount = _total <= 0 ? 0 : (_total / MediaService.pageSize).ceil();

    if (strategy == SortStrategy.shuffle && _pageCount > 0) {
      _pageOrder.addAll(
        List<int>.generate(_pageCount, (int index) => index)..shuffle(_random),
      );
    }
    _initialized = true;
    if (_pageCount == 0) _drained = true;
  }

  /// Desteğe yeni kartlar üretir. Liste boşsa havuz tükenmiştir.
  Future<List<MediaItem>> next({int size = 12}) async {
    await _ensureInitialized();
    final List<MediaItem> result = <MediaItem>[];

    while (result.length < size && !_drained) {
      if (_buffer.isEmpty) {
        await _refill();
      }
      if (_buffer.isEmpty) break;

      final int take = math.min(size - result.length, _buffer.length);
      result.addAll(_buffer.take(take));
      _buffer.removeRange(0, take);
    }

    return result;
  }

  Future<void> _refill() async {
    switch (strategy) {
      case SortStrategy.shuffle:
        await _refillShuffled();
      case SortStrategy.largest:
        await _refillBySize();
      case SortStrategy.oldest:
      case SortStrategy.newest:
        await _refillSequential();
    }
  }

  /// Rastgele: karıştırılmış sayfa sırasından bir sayfa çeker,
  /// içindekileri de karıştırır.
  Future<void> _refillShuffled() async {
    while (_buffer.isEmpty && _pageCursor < _pageOrder.length) {
      final int pageIndex = _pageOrder[_pageCursor];
      _pageCursor++;
      final List<AssetEntity> page = await _page(pageIndex);
      final List<MediaItem> items = page
          .map(MediaItem.fromEntity)
          .where((MediaItem item) => _accept(item))
          .toList();

      items.shuffle(_random);
      for (final MediaItem item in items) {
        _excluded.add(item.id);
      }
      _buffer.addAll(items);
    }
    if (_buffer.isEmpty) _drained = true;
  }

  /// En büyük dosyalar: her pencerede boyutlar hesaplanır ve azalan sıralanır.
  Future<void> _refillBySize() async {
    while (_buffer.isEmpty && _pageCursor < _pageCount) {
      final List<AssetEntity> page = await _page(_pageCursor);
      _pageCursor++;
      final List<MediaItem> items = page
          .map(MediaItem.fromEntity)
          .where((MediaItem item) => _accept(item))
          .toList();
      if (items.isEmpty) continue;

      for (final MediaItem item in items) {
        _excluded.add(item.id);
      }

      const int sampleSize = 40;
      final List<MediaItem> sample =
          items.take(sampleSize).toList(growable: false);
      await media.prefetchSizes(sample, concurrency: 6);
      sample.sort((MediaItem a, MediaItem b) {
        final int sizeA = media.cachedSize(a.id) ?? 0;
        final int sizeB = media.cachedSize(b.id) ?? 0;
        return sizeB.compareTo(sizeA);
      });

      _buffer.addAll(sample);
      if (items.length > sampleSize) {
        _buffer.addAll(items.skip(sampleSize));
      }
    }
    if (_buffer.isEmpty) _drained = true;
  }

  /// Tarih sırası: albümün kendi sıralaması korunur.
  Future<void> _refillSequential() async {
    while (_buffer.isEmpty && _pageCursor < _pageCount) {
      final List<AssetEntity> page = await _page(_pageCursor);
      _pageCursor++;
      final List<MediaItem> items = page
          .map(MediaItem.fromEntity)
          .where((MediaItem item) => _accept(item))
          .toList();
      for (final MediaItem item in items) {
        _excluded.add(item.id);
      }
      _buffer.addAll(items);
    }
    if (_buffer.isEmpty) _drained = true;
  }

  Future<List<AssetEntity>> _page(int index) async {
    try {
      return await path.getAssetListPaged(
        page: index,
        size: MediaService.pageSize,
      );
    } catch (_) {
      return <AssetEntity>[];
    }
  }

  bool _accept(MediaItem item) => !_excluded.contains(item.id);
}
