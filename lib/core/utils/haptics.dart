import 'package:flutter/services.dart';

/// Dokunsal geri bildirim yöneticisi.
///
/// Ayarlardan kapatılabilir; tüm çağrılar tek noktadan geçer.
class Haptics {
  const Haptics._();

  static bool enabled = true;

  /// Kaydırma başlangıcı / küçük dokunuşlar.
  static Future<void> light() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Kart kaydırma tamamlandı, sekme değişimi.
  static Future<void> medium() async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
  }

  /// Kalıcı silme, izin hatası.
  static Future<void> heavy() async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Geri alma / seçim onayı.
  static Future<void> selection() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
  }
}
