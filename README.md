<p align="center">
  <img src="docs/banner.png" alt="Kaydır ve Sil! uygulamasından üç ekran: kart destesi, sola kaydırırken çıkan SİL damgası ve silme kuyruğu" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Android-7.0%2B-30D158?style=flat-square&logo=android&logoColor=white" alt="Android 7.0 ve üstü">
  <img src="https://img.shields.io/badge/Flutter-3.47-0A84FF?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.47">
  <img src="https://img.shields.io/badge/aray%C3%BCz-T%C3%BCrk%C3%A7e-BF5AF2?style=flat-square" alt="Türkçe arayüz">
  <a href="LICENSE"><img src="https://img.shields.io/badge/lisans-MIT-FFD60A?style=flat-square" alt="MIT lisansı"></a>
</p>

**Kaydır ve Sil!**, Android galerindeki fotoğraf ve videoları tek tek karşına getirir.
Sola kaydırırsan silme kuyruğuna gider, sağa kaydırırsan kalır. Kaydırmak hiçbir dosyayı
silmez; silme işlemi, sen kuyruğu gözden geçirip onayladığında yapılır.

[İndir](#indir) · [Nasıl çalışır](#nasıl-çalışır) · [Silme güvenliği](#silme-güvenliği) · [İzinler](#izinler) · [Kaynaktan derle](#kaynaktan-derle)

## Ekranlar

| Kaydır | Karar ver | Kuyruğu gözden geçir | Onayla |
|:---:|:---:|:---:|:---:|
| <img src="docs/ekran/kaydir.png" alt="Üstte boyut ve tarih bilgisi olan fotoğraf kartı" width="190"> | <img src="docs/ekran/sil.png" alt="Sola çekilen kartta SİL damgası" width="190"> | <img src="docs/ekran/kuyruk.png" alt="Altı medyalık silme kuyruğu ve açılacak alan" width="190"> | <img src="docs/ekran/onay.png" alt="Kalıcı silme onay penceresi" width="190"> |

<sub>Görüntüler uygulamanın kendi arayüz kodundan, örnek görsellerle üretildi.</sub>

## Nasıl çalışır

| Hareket | Ne olur |
|---|---|
| **Sola kaydır** ya da 🗑 | Dosya silme kuyruğuna eklenir, telefonda durmaya devam eder |
| **Sağa kaydır** ya da 💚 | "Kalsın" olarak işaretlenir, bir daha karşına çıkmaz |
| **Geri Al** | Son kararı geri alır; art arda basarak daha geriye gidebilirsin |
| **Kuyruktaki dosyaya dokun** | Tam ekran açar; fotoğrafı yakınlaştırabilirsin |

## Özellikler

- **Dört sıralama:** rastgele, en büyük dosyalar, en eskiler, en yeniler.
- **Filtre:** yalnızca fotoğraf, yalnızca video ya da tek bir albüm (Kamera, WhatsApp, ekran görüntüleri gibi).
- **Kartın üstünde bilgi:** dosya boyutu, tarih ve çözünürlük ya da video süresi.
- **Silme kuyruğu:** toplam açılacak alanı gösterir; dosyalara tam ekran bakabilir, tek tek ya da topluca kurtarabilirsin.
- **Kaldığın yerden devam:** kuyruk ve "kalsın" kararların uygulama kapansa da korunur.
- **Ömür boyu sayaç:** bugüne kadar kaç dosya sildiğin ve ne kadar yer açtığın.
- **Büyük galeriye uygun:** galeri 80'erlik sayfalarla okunur, bellekte aynı anda tek video oynatıcı bulunur.

## Silme güvenliği

1. Sola kaydırılan dosyanın yalnızca kimliği ve boyutu kuyruğa yazılır.
2. **Hepsini Kalıcı Olarak Sil** dediğinde uygulama kaç dosyanın silineceğini söyler ve onay ister.
3. Ardından Android'in kendi onayı gelir. Bu adım Android sürümüne göre değişir:

| Android sürümü | Sistem onayı |
|---|---|
| 11 ve üstü | Bütün dosyalar için tek pencere |
| 10 | Her dosya için ayrı pencere ([bilinen sorun](#bilinen-sorunlar)) |
| 7, 8 ve 9 | Yok; uygulamanın kendi onayı son adımdır |

Sistem onayını reddedersen kuyruk olduğu gibi kalır. Yalnızca gerçekten silinen dosyalar kuyruktan düşer.

> [!WARNING]
> Silinen dosyalar galerinin çöp kutusuna gitmez, **geri getirilemez**. Onaylamadan önce kuyruğa bir kez daha bak.

Kuyruk dosyaları Android'in verdiği numarayla tanır ve bu numaralar başka telefonda başka dosyalara ait olabilir.
Bu yüzden kuyruk Android yedeğine ve telefondan telefona aktarıma girmez; yeni telefonda boş başlar.

<a id="indir"></a>

## İndir

1. [Releases](../../releases/latest) sayfasından `.apk` dosyasını telefonuna indir.
2. Dosyayı aç. Android sorarsa tarayıcına ya da dosya yöneticine "bilinmeyen uygulama yükleme" izni ver.
3. Uygulamayı aç, galeri iznini ver, kaydırmaya başla.

Android 7.0 ve üstü gerekir. İndirdiğin dosyanın bozulmadığını `sha256sum` ile sürüm sayfasındaki özete bakarak doğrulayabilirsin.

## Ne denendi

v1.0.0 APK'sı emülatörde, örnek dosyalarla denendi. Gerçek telefonda henüz denenmedi.

| | Android 9 | Android 10 | Android 14 |
|---|:---:|:---:|:---:|
| Kaydırma, geri alma, kuyruğun korunması | ✅ | ✅ | ✅ |
| Vazgeçince ya da reddedince dosyalar durur | ✅ | ✅ | ✅ |
| Onaylayınca yalnızca kuyruktaki dosyalar silinir | ✅ | ⚠️ | ✅ |
| Kuyruk yedekle taşınmaz | ✅ | ✅ | ✅ |

## Bilinen sorunlar

- **Android 10:** silinen dosya galeriden kalkar ama telefonda yer kaplamaya devam eder. Android 9 ve 14'te silme doğru çalışır.
- **Kart üzerindeki video:** oynarken dokununca durmaz; durdurmak için kuyruktan tam ekran açman gerekir.

<a id="izinler"></a>

## İzinler

| İzin | Neden |
|---|---|
| `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` | Android 13 ve üstünde fotoğraf ve videoları göstermek |
| `READ_MEDIA_VISUAL_USER_SELECTED` | Android 14 ve üstünde yalnızca seçtiğin medyaya izin verebilmen |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` | Android 12 ve altında medyayı okumak ve silmek |
| `ACCESS_MEDIA_LOCATION` | Fotoğraf detayları için ayrılmış; uygulama şu an konum bilgisini okumuyor |
| `ACCESS_NETWORK_STATE`, `WAKE_LOCK` | Video oynatıcı kütüphanesiyle gelir |

**Gizlilik:** Uygulama internet izni istemez, medyan hiçbir yere yüklenmez. Telefonda yalnızca kararların
(dosya kimlikleri), silme kuyruğu, ayarlar ve sayaç saklanır.

## Kaynaktan derle

Gerekenler: Flutter 3.47 ve üstü, Android SDK 36, JDK 17 ve üstü.

```bash
git clone https://github.com/MustafaKemal0146/kaydir-ve-sil.git
cd kaydir-ve-sil
flutter pub get
flutter run                   # bağlı telefonda dene
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

Kendi derlemen debug anahtarıyla imzalanır ve yayınlanan APK'nın üstüne kurulamaz. Kalıcı anahtarın varsa
`android/key.properties` dosyasına `storeFile`, `storePassword`, `keyAlias` ve `keyPassword` yaz; bu dosya depoya girmez.

<details>
<summary><b>Kod yapısı</b></summary>

```
lib/
├── main.dart                      # yerel depolamayı ve durumu başlatır
├── app.dart                       # tema, açılış ekranı, izin kapısı
├── core/
│   ├── theme/app_theme.dart       # renkler, tipografi
│   └── utils/                     # Türkçe tarih ve boyut biçimleri, titreşim
├── data/
│   ├── deck_source.dart           # sayfalı kart destesi ve sıralamalar
│   ├── models/                    # medya öğesi, kuyruk kaydı, ayarlar
│   └── services/
│       ├── media_service.dart     # izin, albüm, boyut, silme (photo_manager)
│       └── storage_service.dart   # kalıcı kayıtlar (Hive)
├── state/app_state.dart           # kaydırma, geri alma, kuyruk, toplu silme
└── ui/
    ├── screens/                   # kaydırma, kuyruk, ayarlar, izin
    └── widgets/                   # kart, video, albüm seçici, cam paneller
```

- "En büyük dosyalar" sıralaması galerinin tamamını değil, sırayla okunan sayfaları kendi içinde sıralar.
- Dosya boyutu yalnızca üstteki kart ve sıradaki iki kart için hesaplanır, sonra önbellekten gelir.

</details>

**Kullanılan başlıca paketler:** [photo_manager](https://pub.dev/packages/photo_manager) ·
[flutter_card_swiper](https://pub.dev/packages/flutter_card_swiper) ·
[video_player](https://pub.dev/packages/video_player) ·
[hive](https://pub.dev/packages/hive) ·
[provider](https://pub.dev/packages/provider)

## Lisans

[MIT](LICENSE) © 2026 Mustafa Kemal Çıngıl
