import 'package:photo_manager/photo_manager.dart';

/// Bir galeri öğesinin hafif (bellek dostu) meta verisi.
///
/// `AssetEntity` yerine bu model tutulur; böylece 10.000+ öğe olsa bile
/// yalnızca küçük değer nesneleri RAM'de kalır.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.width,
    required this.height,
    required this.createdAt,
    required this.duration,
    required this.isVideo,
  });

  factory MediaItem.fromEntity(AssetEntity entity) {
    return MediaItem(
      id: entity.id,
      width: entity.width,
      height: entity.height,
      createdAt: entity.createDateTime,
      duration: entity.videoDuration,
      isVideo: entity.type == AssetType.video,
    );
  }

  final String id;
  final int width;
  final int height;
  final DateTime createdAt;
  final Duration duration;
  final bool isVideo;

  double get aspectRatio {
    if (width <= 0 || height <= 0) return 1.0;
    return width / height;
  }

  String get typeLabel => isVideo ? 'Video' : 'Fotoğraf';
}

/// Silme kuyruğuna giren öğe.
///
/// [sizeBytes] kaydırma anında hesaplanır; kullanıcı sekmeye döndüğünde
/// tüm dosyaların boyutunu yeniden hesaplamak gerekmez.
class TrashEntry {
  const TrashEntry({
    required this.id,
    required this.sizeBytes,
    required this.isVideo,
    required this.createdAt,
    required this.width,
    required this.height,
    required this.duration,
  });

  factory TrashEntry.fromMedia(MediaItem item, int sizeBytes) {
    return TrashEntry(
      id: item.id,
      sizeBytes: sizeBytes,
      isVideo: item.isVideo,
      createdAt: item.createdAt,
      width: item.width,
      height: item.height,
      duration: item.duration,
    );
  }

  factory TrashEntry.fromMap(Map<dynamic, dynamic> map, String id) {
    return TrashEntry(
      id: id,
      sizeBytes: _int(map['s']),
      isVideo: map['v'] == true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(_int(map['c'])),
      width: _int(map['w']),
      height: _int(map['h']),
      duration: Duration(milliseconds: _int(map['d'])),
    );
  }

  final String id;
  final int sizeBytes;
  final bool isVideo;
  final DateTime createdAt;
  final int width;
  final int height;
  final Duration duration;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      's': sizeBytes,
      'v': isVideo,
      'c': createdAt.millisecondsSinceEpoch,
      'w': width,
      'h': height,
      'd': duration.inMilliseconds,
    };
  }

  MediaItem toMediaItem() {
    return MediaItem(
      id: id,
      width: width,
      height: height,
      createdAt: createdAt,
      duration: duration,
      isVideo: isVideo,
    );
  }

  TrashEntry copyWith({int? sizeBytes}) {
    return TrashEntry(
      id: id,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      isVideo: isVideo,
      createdAt: createdAt,
      width: width,
      height: height,
      duration: duration,
    );
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}

/// Ömür boyu istatistikler.
class LifetimeStats {
  const LifetimeStats({required this.deletedCount, required this.freedBytes});

  static const LifetimeStats empty = LifetimeStats(
    deletedCount: 0,
    freedBytes: 0,
  );

  final int deletedCount;
  final int freedBytes;

  LifetimeStats plus({required int count, required int bytes}) {
    return LifetimeStats(
      deletedCount: deletedCount + count,
      freedBytes: freedBytes + bytes,
    );
  }
}
