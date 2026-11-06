import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:photo_manager/photo_manager.dart';

import '../core/utils/haptics.dart';
import '../data/deck_source.dart';
import '../data/models/app_settings.dart';
import '../data/models/media_item.dart';
import '../data/services/media_service.dart';
import '../data/services/storage_service.dart';

/// Toplu silme sonucu.
class DeleteReport {
  const DeleteReport({
    required this.deletedCount,
    required this.freedBytes,
    required this.failedCount,
    this.error,
  });

  final int deletedCount;
  final int freedBytes;
  final int failedCount;
  final String? error;

  bool get hasError => error != null;
  bool get isEmpty => deletedCount == 0 && failedCount == 0;
}

class _UndoRecord {
  const _UndoRecord({required this.item, required this.direction});

  final MediaItem item;

  /// `'left'` → silme kuyruğuna eklendi, `'right'` → kalsın.
  final String direction;
}

/// Uygulamanın tek doğruluk kaynağı.
///
/// Galeri verisi, silme kuyruğu, incelenenler, istatistikler ve ayarlar
/// burada tutulur; kalıcılık [StorageService] üzerinden Hive'a yazılır.
class AppState extends ChangeNotifier {
  AppState._(this._storage, this._media);

  static Future<AppState> bootstrap() async {
    final StorageService storage = await StorageService.open();
    final AppState state = AppState._(storage, MediaService());
    state._hydrate();
    return state;
  }

  final StorageService _storage;
  final MediaService _media;

  MediaService get media => _media;

  // ------------------------------------------------------------------ izin

  PermissionState? _permission;
  bool _permissionLoading = false;
  bool _permissionRequested = false;

  PermissionState? get permission => _permission;
  bool get permissionResolved => _permission != null;
  bool get permissionLoading => _permissionLoading;
  bool get hasGalleryAccess => _permission?.hasAccess ?? false;
  bool get isLimitedAccess => _permission?.isLimited ?? false;

  // ----------------------------------------------------------------- ayar

  MediaFilterType _filter = MediaFilterType.all;
  SortStrategy _sort = SortStrategy.shuffle;
  String? _albumId;
  String _albumName = 'Tüm Galeri';
  List<AssetPathEntity> _albums = <AssetPathEntity>[];
  bool _albumsLoading = false;

  bool _autoplayVideos = true;
  bool _muteVideos = true;
  bool _hapticsEnabled = true;
  bool _videoMuted = true;

  MediaFilterType get filter => _filter;
  SortStrategy get sort => _sort;
  String? get albumId => _albumId;
  String get albumName => _albumName;
  List<AssetPathEntity> get albums => _albums;
  bool get albumsLoading => _albumsLoading;
  bool get autoplayVideos => _autoplayVideos;
  bool get muteVideos => _muteVideos;
  bool get hapticsEnabled => _hapticsEnabled;

  /// Kart üzerindeki ses düğmesinin anlık durumu (oturumluk).
  bool get videoMuted => _videoMuted;

  // ------------------------------------------------------------- yerel veri

  Set<String> _seen = <String>{};
  Map<String, TrashEntry> _trash = <String, TrashEntry>{};
  LifetimeStats _stats = LifetimeStats.empty;

  Set<String> get seenIds => _seen;
  Map<String, TrashEntry> get trash => _trash;
  LifetimeStats get stats => _stats;
  int get seenCount => _seen.length;
  int get trashCount => _trash.length;

  int get trashBytes {
    int total = 0;
    for (final TrashEntry entry in _trash.values) {
      total += entry.sizeBytes;
    }
    return total;
  }

  List<TrashEntry> get trashItems {
    final List<TrashEntry> items = _trash.values.toList();
    items.sort(
      (TrashEntry a, TrashEntry b) => b.createdAt.compareTo(a.createdAt),
    );
    return items;
  }

  // ----------------------------------------------------------------- deste

  final List<MediaItem> _deck = <MediaItem>[];
  final List<_UndoRecord> _undoStack = <_UndoRecord>[];
  final Map<String, int> _sizes = <String, int>{};

  // ignore: unused_field
  int _swipedCount = 0;
  int _generation = 0;
  int _rebuildToken = 0;
  bool _deckLoading = false;
  bool _loadingMore = false;
  bool _deckFinished = false;
  String? _deckError;
  GalleryDeckSource? _source;
  bool _disposed = false;

  List<MediaItem> get deck => _deck;
  int get deckGeneration => _generation;
  bool get deckLoading => _deckLoading;
  bool get loadingMore => _loadingMore;
  bool get deckFinished => _deckFinished;
  String? get deckError => _deckError;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get hasCards => cardCount > 0;

  /// `CardSwiper` destedeki mutlak indeksle çalışır; üstteki kart budur.
  int get currentIndex => _swipedCount;

  /// Destede kalan (henüz kaydırılmamış) kart sayısı.
  int get cardCount => math.max(0, _deck.length - _swipedCount);

  /// Şu an üstte olan kart.
  MediaItem? get topCard =>
      _swipedCount < _deck.length ? _deck[_swipedCount] : null;

  int? sizeFor(String id) => _sizes[id] ?? _media.cachedSize(id);

  String get filterSummary => '${_sort.shortLabel} • ${_filter.summary}';

  // ------------------------------------------------------------------ kur

  void _hydrate() {
    _seen = _storage.readSeen();
    _trash = _storage.readTrash();
    _stats = _storage.readStats();

    final int filterIndex = _storage.read<int>('filter', 0);
    _filter = MediaFilterType.values[
        filterIndex.clamp(0, MediaFilterType.values.length - 1)];

    final int sortIndex = _storage.read<int>('sort', 0);
    _sort = SortStrategy.values[
        sortIndex.clamp(0, SortStrategy.values.length - 1)];

    final String? storedAlbumId = _storage.read<String?>('albumId', null);
    _albumId = storedAlbumId;
    _albumName = _storage.read<String>('albumName', 'Tüm Galeri');

    _autoplayVideos = _storage.read<bool>('autoplay', true);
    _muteVideos = _storage.read<bool>('mute', true);
    _hapticsEnabled = _storage.read<bool>('haptics', true);
    _videoMuted = _muteVideos;
    Haptics.enabled = _hapticsEnabled;
  }

  Future<void> ensurePermission() async {
    if (_permissionRequested) return;
    _permissionRequested = true;
    _permissionLoading = true;
    _notify();

    final PermissionState state = await _media.requestPermission();
    _permission = state;
    _permissionLoading = false;
    _notify();

    if (state.hasAccess) {
      await refreshAlbums();
      await rebuildDeck();
    }
  }

  /// Kullanıcı izin ekranındaki butona bastığında.
  Future<void> requestPermission() async {
    _permissionLoading = true;
    _notify();

    final PermissionState state = await _media.requestPermission();
    _permission = state;
    _permissionLoading = false;
    _notify();

    if (state.hasAccess) {
      await refreshAlbums();
      await rebuildDeck();
      return;
    }

    // Android "bir daha sorma" durumunda ayarlara yönlendir.
    if (state == PermissionState.denied && _permissionRequested) {
      await _media.openSettings();
    }
  }

  Future<void> openSystemSettings() => _media.openSettings();

  Future<void> refreshAlbums() async {
    _albumsLoading = true;
    _notify();

    final List<AssetPathEntity> paths =
        await _media.loadAlbums(type: _filter.requestType);
    if (_disposed) return;

    _albums = paths;
    _albumsLoading = false;

    if (_albumId != null && !paths.any((AssetPathEntity p) => p.id == _albumId)) {
      _albumId = null;
      _albumName = 'Tüm Galeri';
      _storage.write('albumId', null);
      _storage.write('albumName', _albumName);
    }
    _notify();
  }

  // --------------------------------------------------------------- ayarlar

  Future<void> setFilter(MediaFilterType value) async {
    if (value == _filter) return;
    _filter = value;
    await _storage.write('filter', value.index);
    _notify();
    await refreshAlbums();
    await rebuildDeck();
  }

  Future<void> setSort(SortStrategy value) async {
    if (value == _sort) return;
    _sort = value;
    await _storage.write('sort', value.index);
    _notify();
    await rebuildDeck();
  }

  Future<void> setAlbum(AssetPathEntity? path) async {
    _albumId = path?.id;
    _albumName = path?.name ?? 'Tüm Galeri';
    await _storage.write('albumId', _albumId);
    await _storage.write('albumName', _albumName);
    _notify();
    await rebuildDeck();
  }

  Future<void> setAutoplayVideos(bool value) async {
    _autoplayVideos = value;
    await _storage.write('autoplay', value);
    _notify();
  }

  Future<void> setMuteVideos(bool value) async {
    _muteVideos = value;
    _videoMuted = value;
    await _storage.write('mute', value);
    _notify();
  }

  Future<void> setHapticsEnabled(bool value) async {
    _hapticsEnabled = value;
    Haptics.enabled = value;
    await _storage.write('haptics', value);
    _notify();
    if (value) await Haptics.light();
  }

  Future<void> toggleVideoMute() async {
    _videoMuted = !_videoMuted;
    _notify();
    await Haptics.light();
  }

  // ------------------------------------------------------------------ deste

  Future<void> rebuildDeck() async {
    final int token = ++_rebuildToken;

    _deckLoading = true;
    _deckError = null;
    _deckFinished = false;
    _loadingMore = false;
    _deck.clear();
    _undoStack.clear();
    _swipedCount = 0;
    _generation++;
    _notify();

    final AssetPathEntity? path = await _media.openAlbum(
      albumId: _albumId,
      type: _filter.requestType,
      ascending: _sort == SortStrategy.oldest,
    );

    if (_disposed || token != _rebuildToken) return;

    if (path == null) {
      _deckLoading = false;
      _deckError = null;
      _deckFinished = true;
      _notify();
      return;
    }

    final Set<String> excluded = <String>{..._seen, ..._trash.keys};
    final GalleryDeckSource source = GalleryDeckSource(
      media: _media,
      path: path,
      strategy: _sort,
      excluded: excluded,
    );
    _source = source;

    final List<MediaItem> batch = await source.next(size: 12);

    if (_disposed || token != _rebuildToken) return;

    _deck.addAll(batch);
    _deckLoading = false;
    _deckFinished = source.isDrained && _deck.isEmpty;
    _notify();

    unawaited(prefetchUpcoming());
  }

  /// Destede az kart kaldıysa yeni grup çeker.
  Future<void> loadMoreIfNeeded() async {
    if (_deckLoading || _loadingMore) return;
    if (cardCount >= 4) return;

    final GalleryDeckSource? source = _source;
    if (source == null || source.isDrained) {
      _deckFinished = cardCount == 0;
      return;
    }

    final int token = _rebuildToken;
    _loadingMore = true;
    _notify();

    final List<MediaItem> batch = await source.next(size: 12);

    if (_disposed || token != _rebuildToken) return;

    _loadingMore = false;
    if (batch.isEmpty) {
      _deckFinished = cardCount == 0;
    } else {
      _deck.addAll(batch);
    }
    _notify();
    unawaited(prefetchUpcoming());
  }

  Future<void> handleDeckEnd() async {
    await loadMoreIfNeeded();
    if (_disposed) return;
    _deckFinished = cardCount == 0;
    _notify();
  }

  /// Yalnızca üstteki kartın ve sıradaki 2 kartın boyutunu hesaplar.
  Future<void> prefetchUpcoming() async {
    final int start = _swipedCount;
    final int end = math.min(_deck.length, start + 3);
    bool changed = false;

    for (int i = start; i < end; i++) {
      final MediaItem item = _deck[i];
      if (_sizes.containsKey(item.id)) continue;

      final int size = await _media.sizeOf(item);
      if (_disposed) return;
      if (size > 0) {
        _sizes[item.id] = size;
        changed = true;

        final TrashEntry? entry = _trash[item.id];
        if (entry != null && entry.sizeBytes == 0) {
          final TrashEntry updated = entry.copyWith(sizeBytes: size);
          _trash[item.id] = updated;
          unawaited(_storage.putTrash(updated));
        }
      }
    }

    if (changed) _notify();
  }

  // ------------------------------------------------------------- kaydırma

  bool _isLeft(CardSwiperDirection direction) => direction.name == 'left';

  bool _isRight(CardSwiperDirection direction) => direction.name == 'right';

  /// [CardSwiper.onSwipe] — true dönerse kart uçar.
  Future<bool> handleSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    if (previousIndex < 0 || previousIndex >= _deck.length) return true;
    final MediaItem item = _deck[previousIndex];

    final bool toTrash = _isLeft(direction);
    final bool keep = _isRight(direction);

    if (!toTrash && !keep) return true;

    _swipedCount = math.max(_swipedCount, previousIndex + 1);

    if (toTrash) {
      _enqueueTrash(item);
    } else {
      _markSeen(item);
    }

    _undoStack.add(
      _UndoRecord(item: item, direction: toTrash ? 'left' : 'right'),
    );

    _notify();
    unawaited(prefetchUpcoming());
    unawaited(loadMoreIfNeeded());

    return true;
  }

  /// [CardSwiper.onUndo] — geri alma state'ini de geri alır.
  bool handleUndo(
    int? previousIndex,
    int currentIndex,
    CardSwiperDirection direction,
  ) {
    if (_undoStack.isEmpty) return false;

    final _UndoRecord record = _undoStack.removeLast();

    if (record.direction == 'left') {
      _trash.remove(record.item.id);
      unawaited(_storage.removeTrash(record.item.id));
    } else {
      _seen.remove(record.item.id);
      unawaited(_storage.unmarkSeen(record.item.id));
    }

    _swipedCount = math.max(0, _swipedCount - 1);
    _deckFinished = false;

    Haptics.selection();
    _notify();
    unawaited(prefetchUpcoming());
    return true;
  }

  void _markSeen(MediaItem item) {
    _seen.add(item.id);
    unawaited(_storage.markSeen(item.id));
    unawaited(Haptics.medium());
  }

  void _enqueueTrash(MediaItem item) {
    final int size = sizeFor(item.id) ?? 0;
    final TrashEntry entry = TrashEntry.fromMedia(item, size);
    _trash[item.id] = entry;
    unawaited(_storage.putTrash(entry));
    unawaited(Haptics.medium());

    if (size == 0) {
      unawaited(_resolveTrashSize(item.id));
    }
  }

  Future<void> _resolveTrashSize(String id) async {
    MediaItem? item;
    for (final MediaItem candidate in _deck) {
      if (candidate.id == id) {
        item = candidate;
        break;
      }
    }
    if (item == null) return;

    final int size = await _media.sizeOf(item);
    if (_disposed || size <= 0) return;

    final TrashEntry? entry = _trash[id];
    if (entry == null) return;

    _sizes[id] = size;
    final TrashEntry updated = entry.copyWith(sizeBytes: size);
    _trash[id] = updated;
    await _storage.putTrash(updated);
    _notify();
  }

  // ------------------------------------------------------- silme kuyruğu

  Future<void> restoreFromTrash(String id) async {
    if (_trash.remove(id) == null) return;
    await _storage.removeTrash(id);
    Haptics.light();
    _notify();
  }

  Future<void> restoreAll() async {
    if (_trash.isEmpty) return;
    _trash.clear();
    await _storage.clearTrash();
    Haptics.medium();
    _notify();
  }

  /// Android sistem onayı ile tek seferde kalıcı silme.
  Future<DeleteReport> deleteTrash() async {
    final List<String> ids = _trash.keys.toList(growable: false);
    if (ids.isEmpty) {
      return const DeleteReport(
        deletedCount: 0,
        freedBytes: 0,
        failedCount: 0,
      );
    }

    List<String> deleted;
    try {
      deleted = await _media.deletePermanently(ids);
    } catch (error) {
      debugPrint('Toplu silme hatası: $error');
      return DeleteReport(
        deletedCount: 0,
        freedBytes: 0,
        failedCount: ids.length,
        error: 'Silme tamamlanamadı. Galeri iznini kontrol edip tekrar deneyin.',
      );
    }

    if (_disposed) {
      return const DeleteReport(
        deletedCount: 0,
        freedBytes: 0,
        failedCount: 0,
      );
    }

    final Set<String> deletedSet = deleted.toSet();
    int freed = 0;

    for (final String id in deletedSet) {
      freed += _trash[id]?.sizeBytes ?? 0;
      _trash.remove(id);
      await _storage.removeTrash(id);
    }

    if (deleted.isNotEmpty) {
      _stats = _stats.plus(count: deleted.length, bytes: freed);
      await _storage.writeStats(_stats);
      unawaited(Haptics.heavy());
    }

    _notify();

    if (deleted.isNotEmpty) {
      unawaited(rebuildDeck());
    }

    return DeleteReport(
      deletedCount: deleted.length,
      freedBytes: freed,
      failedCount: math.max(0, ids.length - deletedSet.length),
    );
  }

  // ------------------------------------------------------------- veri yönetimi

  Future<void> resetSeenHistory() async {
    _seen.clear();
    await _storage.clearSeen();
    _notify();
    await rebuildDeck();
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _source = null;
    super.dispose();
  }
}
