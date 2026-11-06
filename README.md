# Kaydır ve Sil!

Android galerindeki fotoğraf ve videoları **Tinder gibi sağa/sola kaydırarak** hızlıca
temizleyen Flutter uygulaması. Apple Dark Mode + visionOS glassmorphism estetiği,
Türkçe arayüz, 120 Hz dostu animasyonlar.

| | |
|---|---|
| Paket adı | `kaydir_ve_sil` |
| Uygulama adı | Kaydır ve Sil! |
| Application ID | `com.kaydirvesil.kaydir_ve_sil` |
| Minimum Android | API 24 (Android 7.0) |

---

## 1. Kurulum ve derleme

```bash
cd kaydir-ve-sil
flutter pub get
flutter run                       # geliştirme
flutter build apk --release       # imzalı/debug-key APK → build/app/outputs/flutter-apk/
flutter build appbundle --release # Play Store için AAB
```

Gereksinim: Flutter 3.35+ (Dart 3.9+) ve Android SDK 36 / JDK 17+.
Proje Flutter 3.47.9 / Dart 3.13.7 ile `flutter analyze` hatasız ve
`flutter build bundle` başarılı olacak şekilde doğrulandı.

---

## 2. Klasör mimarisi

```
kaydir-ve-sil/
├── pubspec.yaml
├── android/app/src/main/AndroidManifest.xml      # medya izinleri + uygulama adı
└── lib/
    ├── main.dart                     # Hive + provider başlatma, system UI
    ├── app.dart                      # MaterialApp, açılış ekranı, izin kapısı
    ├── core/
    │   ├── theme/app_theme.dart      # renkler, tipografi, gradyanlar, tema
    │   └── utils/
    │       ├── formatters.dart       # TR biçimlendirme (14,2 MB / 19 Nis 2026)
    │       └── haptics.dart          # açılıp kapanabilen titreşim yardımcısı
    ├── data/
    │   ├── deck_source.dart          # sayfalı + karıştırmalı deste kaynağı
    │   ├── models/
    │   │   ├── app_settings.dart     # MediaFilterType, SortStrategy
    │   │   └── media_item.dart       # hafif meta veri + TrashEntry + istatistik
    │   └── services/
    │       ├── media_service.dart    # photo_manager: izin, albüm, sayfa, boyut, silme
    │       └── storage_service.dart  # Hive: seen / trash / settings / stats
    ├── state/app_state.dart          # tek doğruluk kaynağı (ChangeNotifier)
    └── ui/
        ├── screens/
        │   ├── home_shell.dart       # 3 sekme + yüzen cam nav bar
        │   ├── swipe_screen.dart     # SEKME 1 — Keşfet & Kaydır
        │   ├── trash_screen.dart     # SEKME 2 — Silme Kuyruğu
        │   ├── settings_screen.dart  # SEKME 3 — Ayarlar
        │   └── permission_screen.dart# Apple tarzı izin kapısı
        └── widgets/
            ├── ambient_background.dart
            ├── floating_nav_bar.dart
            ├── fullscreen_preview.dart
            ├── glass.dart            # GlassPanel, GlassPill, SwipeStamp...
            ├── media_artwork.dart     # ID → AssetEntity → küçük resim
            ├── media_card.dart        # EXIF hapı, damgalar, video kontrolleri
            └── video_surface.dart     # tek VideoPlayerController, 2× basılı tut
```

---

## 3. Davranış özeti

### Silme güvenliği
Sola kaydırma dosyayı **anında silmez**. `AssetEntity.id` + boyutu
**Silme Kuyruğu**'na (Hive) yazılır. Gerçek silme, 2. sekmedeki
`Hepsini Kalıcı Olarak Sil` butonuyla **tek** `PhotoManager.editor.deleteWithIds(ids)`
çağrısıyla ve tek Android sistem onayıyla yapılır. Sistem onayında reddedilen
ID'ler kuyrukta kalır; yalnızca `deleteWithIds`'in döndürdüğü ID'ler kuyruktan
düşülür ve ömür boyu istatistiğe eklenir.

### Performans / RAM
* Tüm galeri asla yüklenmez: `getAssetListPaged(page, size: 80)`.
* Rastgele modda **sayfa indeksleri** karıştırılır, sayfalar rasgele çekilir,
  içerik de karıştırılıp 12'lik gruplar hâlinde desteye eklenir.
* Dosya boyutu yalnızca **üstteki kart + sıradaki 2 kart** için asenkron
  hesaplanır ve önbelleğe alınır (`prefetchSizes` eşzamanlı çağrıları tekilleştirir).
* Aynı anda bellekte **tek** `VideoPlayerController` bulunur; kart aktif
  değilken `VideoSurface` tamamen dispose edilir ve yerine küçük resim gelir.
* Görseller `ThumbnailSize(1080, 1920)`, ızgara `420×420` küçük resimleriyle çizilir.

### Önemli dosyalar
* `lib/state/app_state.dart` — kaydırma, geri alma, kuyruk, toplu silme, ayarlar.
* `lib/data/deck_source.dart` — rastgele / en büyük / en eski / en yeni stratejileri.

---

## 4. İzinler

`AndroidManifest.xml` içinde tanımlı:

* `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` (API 33+)
* `READ_MEDIA_VISUAL_USER_SELECTED` (API 34+ kısmi erişim)
* `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` (`maxSdkVersion="32"`)
* `ACCESS_MEDIA_LOCATION`

İzin verilmezse uygulama Apple tarzı bir karşılama ekranı gösterir:
"Galeriye Erişim İzni Ver" (`PhotoManager.requestPermissionExtend()`) ve
"Ayarları Aç" (`PhotoManager.openSetting()`).

---

## 5. Veri ve gizlilik

Hiçbir medya yüklenmez, hiçbir ağ isteği yapılmaz. Yalnızca şunlar Hive'da saklanır:
görülen (kalsın) ID'leri, silme kuyruğu meta verisi, tercihler, ömür boyu istatistik.
