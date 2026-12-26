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
| **Videoya dokun** | Oynatır ya da durdurur |
| **Videoya basılı tut** | 2× hızda oynatır |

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
| 10 | Android gerekli görürse dosya başına ayrı pencere |
| 7, 8 ve 9 | Yok; uygulamanın kendi onayı son adımdır |

Sistem onayını reddedersen kuyruk olduğu gibi kalır. Yalnızca gerçekten silinen dosyalar kuyruktan düşer.

> [!WARNING]
> Silinen dosyalar galerinin çöp kutusuna gitmez, **geri getirilemez**. Onaylamadan önce kuyruğa bir kez daha bak.
> Telefon değiştirdikten ya da yedekten geri yükledikten sonra eski kuyruğu kullanma; önce **Tümünü Kurtar** ile boşalt.
> Kuyruk dosyaları Android'in verdiği numarayla tanır ve bu numaralar yeni telefonda başka dosyalara ait olabilir.

<a id="indir"></a>

## İndir

APK dosyaları [Releases](../../releases) sayfasında yayınlanır. Henüz yayınlanmış bir sürüm yok; o zamana kadar
uygulamayı [kaynaktan derleyebilirsin](#kaynaktan-derle).

<a id="izinler"></a>

## İzinler

| İzin | Neden |
|---|---|
| `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` | Android 13 ve üstünde fotoğraf ve videoları göstermek |
| `READ_MEDIA_VISUAL_USER_SELECTED` | Android 14 ve üstünde yalnızca seçtiğin medyaya izin verebilmen |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` | Android 12 ve altında medyayı okumak ve silmek |
| `ACCESS_MEDIA_LOCATION` | Fotoğraf detayları için ayrılmış; uygulama şu an konum bilgisini okumuyor |

**Gizlilik:** Uygulamanın kodunda hiçbir ağ isteği yok, medyan hiçbir yere yüklenmez. Telefonda yalnızca kararların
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

Şu an release derlemesi debug anahtarıyla imzalanır. Kendi telefonunda denemek için yeterlidir; farklı bilgisayarda
derlenen APK'lar ise birbirinin üstüne güncelleme olarak kurulamaz.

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
