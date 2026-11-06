import 'package:flutter/painting.dart';

/// Türkçe biçimlendiriciler.
///
/// `intl` bağımlılığına gerek kalmadan ay adları ve ondalık virgülü
/// (1.48 GB, 14,2 MB) elle üretilir.
class Fmt {
  const Fmt._();

  static const List<String> _months = <String>[
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  static const List<String> _weekdays = <String>[
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  /// Bayt → okunabilir alan. 1 KB = 1000 B (Apple storage mantığı).
  static String bytes(int value) {
    if (value <= 0) return '0 B';
    const int kb = 1000;
    const int mb = 1000 * 1000;
    const int gb = 1000 * 1000 * 1000;

    if (value < kb) return '$value B';
    if (value < mb) return '${(value / kb).round()} KB';
    if (value < gb) return '${_trim(value / mb, 1)} MB';
    return '${_trim(value / gb, 2)} GB';
  }

  /// Sayaçlarda kısa gösterim: 14,2 MB / 342 MB.
  static String bytesCompact(int value) {
    if (value <= 0) return '0 MB';
    const int mb = 1000 * 1000;
    const int gb = 1000 * 1000 * 1000;
    if (value < mb) return '${(value / 1000).round()} KB';
    if (value < gb) return '${_trim(value / mb, value < 10 * mb ? 1 : 0)} MB';
    return '${_trim(value / gb, 2)} GB';
  }

  /// 19 Nis 2026
  static String date(DateTime value) {
    final DateTime local = value.toLocal();
    return '${local.day} ${_months[local.month - 1]} ${local.year}';
  }

  /// 19 Nis 2026 • 14:08
  static String dateTime(DateTime value) {
    final DateTime local = value.toLocal();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    return '${date(local)} • $hh:$mm';
  }

  /// Cmt, 19 Nis
  static String weekdayDate(DateTime value) {
    final DateTime local = value.toLocal();
    return '${_weekdays[local.weekday - 1]}, ${local.day} ${_months[local.month - 1]}';
  }

  /// 0:34 / 12:05 / 1:02:33
  static String duration(Duration value) {
    final int total = value.inSeconds;
    final int h = total ~/ 3600;
    final int m = (total % 3600) ~/ 60;
    final int s = total % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// 4032 × 3024 → "12 MP"
  static String megapixels(int width, int height) {
    if (width <= 0 || height <= 0) return '—';
    final double mp = (width * height) / 1000000;
    if (mp < 0.1) return '${(width * height / 1000).round()} KP';
    if (mp < 10) return '${_trim(mp, 1)} MP';
    return '${mp.round()} MP';
  }

  /// 4032 × 3024
  static String resolution(int width, int height) {
    if (width <= 0 || height <= 0) return '—';
    return '$width × $height';
  }

  /// 18 → "18"
  static String count(int value) => _group(value);

  /// Video süresi + boyut tek satırda.
  static String mediaMeta({
    required bool isVideo,
    required Duration duration,
    required int width,
    required int height,
    required int sizeBytes,
  }) {
    final List<String> parts = <String>[];
    if (isVideo) parts.add(Fmt.duration(duration));
    parts.add(megapixels(width, height));
    if (sizeBytes > 0) parts.add(bytesCompact(sizeBytes));
    return parts.join('  ·  ');
  }

  static String _group(int value) {
    final String raw = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buffer.write('.');
      buffer.write(raw[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  static String _trim(double value, int decimals) {
    String text = value.toStringAsFixed(decimals);
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    return text.replaceAll('.', ',');
  }
}

/// Hızlı erişim için renkli metin yardımcıları.
TextStyle colorize(TextStyle base, Color color) => base.copyWith(color: color);
