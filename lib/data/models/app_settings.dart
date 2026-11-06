import 'package:photo_manager/photo_manager.dart';

/// Medya türü filtresi (Ayarlar → segment kontrol).
enum MediaFilterType { all, images, videos }

extension MediaFilterTypeX on MediaFilterType {
  RequestType get requestType {
    switch (this) {
      case MediaFilterType.all:
        return RequestType.common;
      case MediaFilterType.images:
        return RequestType.image;
      case MediaFilterType.videos:
        return RequestType.video;
    }
  }

  String get label {
    switch (this) {
      case MediaFilterType.all:
        return 'Tümü';
      case MediaFilterType.images:
        return 'Fotoğraf';
      case MediaFilterType.videos:
        return 'Video';
    }
  }

  /// Üst bardaki filtre özeti için.
  String get summary {
    switch (this) {
      case MediaFilterType.all:
        return 'Tüm Medya';
      case MediaFilterType.images:
        return 'Sadece Fotoğraf';
      case MediaFilterType.videos:
        return 'Sadece Video';
    }
  }
}

/// Desteğin beslenme ve sıralama stratejisi.
enum SortStrategy { shuffle, largest, oldest, newest }

extension SortStrategyX on SortStrategy {
  String get label {
    switch (this) {
      case SortStrategy.shuffle:
        return 'Tamamen Rastgele';
      case SortStrategy.largest:
        return 'Önce En Büyük Dosyalar';
      case SortStrategy.oldest:
        return 'Önce En Eskiler';
      case SortStrategy.newest:
        return 'Önce En Yeniler';
    }
  }

  String get description {
    switch (this) {
      case SortStrategy.shuffle:
        return 'İncelenmemiş medyaları karıştırarak getirir.';
      case SortStrategy.largest:
        return 'Videoları ve yüksek boyutlu dosyaları öne alır.';
      case SortStrategy.oldest:
        return 'Galerinin en eski anılarından başlar.';
      case SortStrategy.newest:
        return 'En yeni çekilenlerden başlar.';
    }
  }

  /// Üst bardaki kısa etiket.
  String get shortLabel {
    switch (this) {
      case SortStrategy.shuffle:
        return 'Rastgele';
      case SortStrategy.largest:
        return 'En Büyük';
      case SortStrategy.oldest:
        return 'En Eski';
      case SortStrategy.newest:
        return 'En Yeni';
    }
  }

  bool get isChronological =>
      this == SortStrategy.oldest || this == SortStrategy.newest;
}
