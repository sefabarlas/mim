# Yapım planı: Dilim 1, Yakala ve gör

24 Ara 2026 · @Sefa Barlas · **Kapandı: 25 Ara 2026**, sürüm 0.1.0

Bu dilimin sonunda aklına geleni tek satırda yazar, Bugün ve Gelen kutusu’nda görür, tamamlar ve geri alırsın. Hatırlatma ikinci dilimde gelir; günlük kullanım o zaman başlar.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md), [ekran görüntüleri](../../design/ekranlar/README.md) ve [Mobil Sistem](../../design/sistem/mobil/README.md).

**Mimari:** Tek Flutter uygulaması, özellik bazlı klasörler. Çözücü, Flutter’a ve veritabanına bağlı olmayan saf Dart kodudur. Ekranlar veriyi yalnız `GorevDeposu` üzerinden, akış olarak okur.

**Teknolojiler:** Flutter 3.50.2 (FVM), `material_ui`, Riverpod 3, go\_router 18, Drift, `lucide_icons_flutter`, `very_good_analysis` 11, `alchemist`. Sürümler Omvila ile aynıdır; Drift’in sürümü Görev 7’de sabitlenir.

## Onaylanan kararlar

Ekranlar, bu plan ve aşağıdaki iki karar 24 Ara 2026 tarihinde onaylandı.

- **Uygulama kimliği:** `com.sefabarlas.mim`. Mağazada ve telefonda uygulamayı bu ad tanıtır; ilk yayından sonra değişmez.
- **Depo:** `sefabarlas/mim` (27 Aralık 2026’da herkese açıldı). Kod yazımı Omvila yayını oturduktan sonra başlar.

## Her görevde geçerli kurallar

- En düşük sürümler Android 10 (API 29) ve iOS 17. Hiçbir özellik internet istemez.
- Önce test yazılır ve düştüğü görülür, sonra kod yazılır. Her görev yeşil testler ve tek commit ile biter.
- Bitti demek için: `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos` ve `flutter test` uyarısız geçer.
- Renk, ölçü ve yazı yalnız `mim_theme.dart` içinden gelir. Ekran, tuvaldeki açık ve koyu görüntüyle yan yana karşılaştırılır.
- Metinler “sen” diliyledir; ünlem, emoji ve suçlama yoktur. Dokunma alanı en az 48 × 48.
- Şu anki zaman yalnız `saatSaglayici` üzerinden okunur; kodda `DateTime.now()` tek yerdedir.
- Görev metni günlüğe yazılmaz.

## Özellikle denenecek durumlar

Tasarım metninde yazmayan, ama seni rahatsız edecek beş durum. Her birinin testi parantezdeki görevdedir.

1. **Büyük İ:** “İstanbul biletini yarın al” yazınca işaret tam “yarın” sözcüğüne düşer, kaymaz (Görev 6).
2. **Gece yarısı:** uygulama açık kalıp gün değişince Bugün ekranı kendiliğinden yeni güne geçer (Görev 10).
3. **Adsız görev:** yalnız “yarın 15’te” yazılınca kaydet kapalı kalır, çünkü ortada iş yoktur (Görev 9).
4. **Yanlışlıkla kapatma:** yazma alanı aşağı kayınca yazdığın kaybolmaz, yeniden açınca durur (Görev 9).
5. **Çift dokunma:** kaydete veya halkaya hızlıca iki kez dokunmak tek görev ekler, tek kez tamamlar (Görev 8 ve 9).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/app/` | Uygulama, yönlendirme, sağlayıcılar |
| `lib/shared/tema/mim_theme.dart` | Mobil Sistem’den gelen tema; elle düzenlenmez |
| `lib/shared/bilesenler/` | Halka, görev satırı, bölüm başlığı, boş durum, geri al çubuğu |
| `lib/shared/zaman/` | `Gun`, `GunSaati`, tarih metinleri |
| `lib/features/yazma/domain/` | Türkçe çözücü |
| `lib/features/yazma/presentation/` | Yazma alanı |
| `lib/features/gorev/` | Görev modeli, veritabanı, depo, görev ekranı |
| `lib/features/bugun/`, `lib/features/gelen_kutusu/` | İki liste ekranı |

## Görev 1: Depo, denetim ve boş uygulama

**Sonuç:** İki platformda açılan boş uygulama ve her değişiklikte çalışan otomatik denetim.

**Dosyalar:** `.fvmrc` (3.50.2), `pubspec.yaml`, `analysis_options.yaml`, `lib/main.dart`, `lib/app/uygulama.dart`, `.github/workflows/ci.yml`, `docs/` (bu doküman), `design/ekranlar/` (tuval görüntüleri)

**Verdiği:** `class MimUygulamasi extends ConsumerWidget`, `final saatSaglayici = Provider<DateTime Function()>(…)`

- [x] Projeyi `android,ios` platformlarıyla ve onaylanan kimlikle kur; `minSdk 29`, iOS hedefi `17.0`
- [x] Test yaz: `uygulama Bugün başlığıyla açılır` → `find.text('Bugün')` bir tane; düştüğünü gör
- [x] Uygulamayı `Locale('tr', 'TR')` ve sistem temasıyla kur, testi geçir
- [x] CI: biçim, analiz, test, `flutter build apk --debug`, `flutter build ios --no-codesign`
- [x] Commit: `chore: projeyi kur`

## Görev 2: Tema ve temel bileşenler

**Sonuç:** Tasarım sistemindeki parçalar Flutter’da, açık ve koyu temada tuvalle aynı görünür. Tema dosyası ilk kez burada derlenir; çıkan hatalar Mobil Sistem’de de düzeltilir.

**Dosyalar:** `lib/shared/tema/mim_theme.dart`, `fonts/`, `lib/shared/bilesenler/*.dart`, `test/goldens/`

**Verdiği:**

```dart
enum HalkaDurumu { bos, bekliyor, tamam }
GorevHalkasi({required HalkaDurumu durum, required VoidCallback onBas})
GorevSatiri({required String ad, String? zaman, bool geciken = false,
    HalkaDurumu durum = HalkaDurumu.bos, Oncelik oncelik = Oncelik.yok,
    List<String> etiketler = const [], required VoidCallback onHalka,
    required VoidCallback onBas, VoidCallback? onYarina})   // zaman solda, halka sağda
SiradakiIs({required String ust, required String ad, String? alt, bool bekliyor = false,
    required Future<void> Function() onTamamla, required VoidCallback onBirSaat,
    required VoidCallback onYarin, required VoidCallback onBas})
SekmeCubugu({required int secili, required ValueChanged<int> onSec,
    int gelenSayisi = 0, required VoidCallback onEkle})      // yüzen çubuk ve + düğmesi
BolumBasligi({required String ad, int? sayi, bool geciken = false})
BosDurum({required String baslik, required String metin, bool mim = false,
    bool tamam = false, Widget? eylem})
EkleDugmesi({required VoidCallback onBas})
void geriAlGoster(BuildContext context, String metin, GeriAlma geriAl)
```

`SiradakiIs` hareketi: Tamamla’ya basınca nokta halkaya oturur (240 ms), halka kapanır ve tik çizilir; toplam 640 ms. Hareket azaltma açıkken iş hemen değişir.

- [x] Golden testleri yaz: her bileşen açık ve koyu; `GorevSatiri` ayrıca yazı boyutu 2 kat iken
- [x] Test yaz: `yazı 2 kat iken zaman adın üstüne çıkar, bloktaki halka gizlenir ve hiçbir şey taşmaz`
- [x] Test yaz: `halkanın dokunma alanı en az 48 × 48` ve ekran okuyucu etiketi “Tamamla”
- [x] Bileşenleri yaz, golden görüntülerini tuvalle karşılaştırıp onayla
- [x] Commit: `feat(tema): Mim teması ve temel bileşenler`

## Görev 3: Tarih ve saat tipleri

**Sonuç:** Tarih ve saat ayrı, yerel ve saat diliminden bağımsız tutulur.

**Dosyalar:** `lib/shared/zaman/gun.dart`, `gun_saati.dart`, `zaman_metni.dart`

**Verdiği:**

```dart
final class Gun implements Comparable<Gun> {
  const Gun(this.yil, this.ay, this.gun);
  factory Gun.an(DateTime an);
  factory Gun.coz(String iso);      // '2026-12-24'
  Gun ekle(int gunSayisi);
  int get haftaGunu;                // pazartesi 1, pazar 7
  String get iso;
}
final class GunSaati { const GunSaati(this.saat, this.dakika); String get metin; }
String satirZamani(Gun tarih, GunSaati? saat, {required Gun bugun, bool gunBasligiVar = false});
String uzunGun(Gun g);              // '24 Aralık Perşembe'
```

- [x] Test yaz: `Gun(2026, 12, 31).ekle(1)` → `2027-01-01`; `Gun(2028, 2, 28).ekle(1)` → `2028-02-29`; `Gun(2026, 12, 24).haftaGunu` → `4`
- [x] Test yaz, bugün 24 Aralık 2026 iken `satirZamani`: dün → “Dün”; bugün 15:00 → “15:00”; yarın 10:30 → “Yarın 10:30”; 1 Ocak → “1 Oca”; bugün saatsiz → “Saatsiz”
- [x] Test yaz, planda olmayan hâller tuvalden: 1 Ocak 10:30 → “1 Oca 10:30”; geçmiş günde saat yazmaz; gün başlığı altında yalnız saat veya “Saatsiz” yazar
- [x] Tipleri yaz, testleri geçir
- [x] Commit: `feat(zaman): gün ve saat tipleri`

## Görev 4: Çözücü, tarih

**Sonuç:** Cümledeki gün anlaşılır ve yeri işaretlenir.

**Dosyalar:** `lib/features/yazma/domain/cozucu.dart`, `cozum.dart`, `tarih_kaliplari.dart`, `turkce.dart`

**Verdiği:**

```dart
enum IsaretTuru { zaman, etiket, oncelik }
enum Oncelik { yok, dusuk, orta, yuksek }
typedef Isaret = ({int bas, int son, IsaretTuru tur, String metin});
final class Cozum {
  final String ad; final Gun? tarih; final GunSaati? saat;
  final List<String> etiketler; final Oncelik oncelik; final List<Isaret> isaretler;
}
Cozum coz(String metin, {required DateTime simdi,
    GunBolumleri bolumler = const GunBolumleri(), Set<String> yoksay = const {}});
String kucult(String s);   // Türkçe küçük harf, uzunluk hiç değişmez
```

Bütün örneklerde şu an 24 Aralık 2026 Perşembe, 20:00.

| Yazılan | Beklenen tarih |
| --- | --- |
| bugün ekmek al | 24 Ara 2026 |
| yarın kargo | 25 Ara 2026 |
| öbür gün spor | 26 Ara 2026 |
| cuma elektrik faturası | 25 Ara 2026 |
| perşembe toplantı | 31 Ara 2026 |
| haftaya cuma dişçi | 1 Oca 2027 |
| haftaya rapor | 28 Ara 2026, gelecek haftanın pazartesisi |
| 3 gün sonra ilaç | 27 Ara 2026 |
| 5 ocak vergi | 5 Oca 2027 |
| ayın 15’inde aidat | 15 Oca 2027 |

- [x] Tablodaki her satırı `test/features/yazma/tarih_test.dart` içine ad ve tarih beklentisiyle yaz; düştüğünü gör
- [x] Test yaz: “yarınki toplantı notları” tarih almaz, çünkü tanıma yalnız tam sözcüktedir
- [x] Test yaz, tabloda olmayan hâller: “cuma günü” ve “gelecek hafta cuma” bütün olarak alınır; “haftaya bugün” yedi gün sonrasıdır; “5 ocak 2028” yılıyla okunur, geçmiş yıl ve olmayan gün (30 şubat) tarih sayılmaz; cümlede iki tarih varsa ilki alınır
- [x] Çözücüyü yaz: sözcüklere ayır, soldan sağa en uzun kalıbı eşle, eşleşen aralığı işaretle, kalan metni ad yap
- [x] Commit: `feat(yazma): Türkçe tarih çözücü`

## Görev 5: Çözücü, saat

**Sonuç:** Saat yalnız açıkça yazıldığında alınır.

**Dosyalar:** `lib/features/yazma/domain/cozucu.dart`, `gun_bolumleri.dart`, `saat_kaliplari.dart`, `saat_secimi.dart`

**Kullandığı:** Görev 4’teki `coz`. **Verdiği:** `GunBolumleri({GunSaati sabah = 09:00, oglen = 12:30, aksam = 19:00, gece = 22:00})`

| Yazılan | Beklenen |
| --- | --- |
| yarın 15’te Ayşe’yi ara | 25 Ara 15:00 |
| yarın 15te Ayşe’yi ara | 25 Ara 15:00, kesme işareti şart değil |
| haftaya cuma dişçi 10:30 | 1 Oca 10:30 |
| yarın saat 9 spor | 25 Ara 09:00 |
| yarın 3’te kahve | 25 Ara 15:00 |
| yarın sabah 5’te uçak | 25 Ara 05:00 |
| 8’de ilaç | 25 Ara 08:00, çünkü bugünün 08:00’i ve 20:00’si geçti |
| 2 saat sonra çamaşırı as | 24 Ara 22:00 |
| yarın akşam annemi ara | 25 Ara 19:00 |
| bu akşam ütü | 24 Ara, saatsiz; akşam saati geçti |
| 3 yumurta al | tarih ve saat yok |
| gece lambası al | tarih ve saat yok |

- [x] Tabloyu `saat_test.dart` içine yaz; düştüğünü gör
- [x] Test yaz: şu an 07:00 iken “8’de ilaç” → bugün 08:00; şu an 10:00 iken → bugün 20:00
- [x] Test yaz, tabloda olmayan hâller:
  - Bugün yazıldıysa ve saat geçtiyse görev bugüne saatsiz düşer; “bu akşam ütü” ile aynı kural
  - “08:00” ve “15:00” olduğu gibidir, akşama kaydırılmaz; “saat 15.30”, “15.30’da” ve “9 buçukta” da saattir
  - “gece 12’de” yazılan günün sonudur; “yarın gece 2’de” yarının 02:00’si, “bu gece 2’de” sıradaki 02:00’dir
  - Yan yana gün ve saat tek işarettir: “yarın 15’te”
- [x] Kuralları ekle. Gün bölümü yalnız bir gün sözcüğünün veya “bu”nun yanında saat sayılır
- [x] Commit: `feat(yazma): Türkçe saat çözücü`

## Görev 6: Çözücü, etiket, öncelik ve 200 cümle

**Sonuç:** Çözücü 200 örnek cümleyi hatasız geçer.

**Dosyalar:** `cozucu.dart`, `ek_kaliplari.dart`, `tekrar_kaliplari.dart`, `test/features/yazma/ornekler.csv` (yazılan, şu an, ad, tarih, saat, etiketler, öncelik)

- [x] Test yaz: “yarın rapor gönder #iş !yüksek” → ad “rapor gönder”, etiket `iş`, öncelik yüksek, 25 Ara saatsiz
- [x] Test yaz: “!dusuk” ve “!düşük” aynı sonucu verir; “C# kursu” etiket almaz; aynı etiket iki kez yazılırsa bir kez eklenir
- [x] Test yaz: “İstanbul biletini yarın al” → işaretin kapsadığı metin tam olarak “yarın”
- [x] Test yaz: işaret kapatılınca (`yoksay: {'yarın'}`) tarih boş, ad “yarın kargo”
- [x] Test yaz: “her pazartesi 9’da haftalık plan” olduğu gibi ad olur ve tarih almaz. Tekrar üçüncü dilimde geleceği için yarım anlaşılmasın
- [x] Test yaz, listede olmayan hâller: iki öncelik varsa ilki alınır, ikincisi adda kalır; “#42” etiket değildir, en az bir harf gerekir; tekrar cümlesinde etiket ve öncelik yine alınır
- [x] 200 satırlık örnek dosyasını yaz; tasarım metnindeki örnekler, yanlış anlaşılmaya açık cümleler ve büyük harfli yazımlar içinde olsun
- [x] Dosyanın her satırını tek testte dolaş, hatalıları listele, sıfıra indir
- [x] Commit: `feat(yazma): etiket, öncelik ve örnek cümleler`

## Görev 7: Veritabanı ve listeler

**Sonuç:** Görevler telefonda kalır; Bugün ve Gelen kutusu doğru sırayla okunur.

**Dosyalar:** `lib/features/gorev/data/veritabani.dart`, `gorev_deposu.dart`, `gorev_saglayicilari.dart`, `lib/features/gorev/domain/gorev.dart`, `bugun_listesi.dart`

**Tablolar:** `gorev`, `etiket`, `gorev_etiket`, `degisiklik`. Tarih `YYYY-MM-DD`, saat `HH:MM`, tamamlanma ve silinme UTC. Liste, alt görev ve tekrar kendi dilimlerinde geçişle eklenir.

**Verdiği:**

```dart
final class Gorev { final String kimlik, ad; final String? not; final Gun? tarih;
  final GunSaati? saat; final Oncelik oncelik; final List<Etiket> etiketler; }
enum SiradakiNeden { geciken, saatli, saatsiz }   // bekliyor ikinci dilimde eklenir
typedef BugunListesi = ({Gorev? siradaki, SiradakiNeden? neden, List<Gorev> kalan});
class GorevDeposu {
  GorevDeposu(Veritabani vt, {required DateTime Function() simdi, required String Function() kimlikUret});
  Future<Gorev> ekle(Cozum c);
  Future<void> guncelle(String kimlik, {String? ad, String? not, (Gun?, GunSaati?)? zaman});
  Stream<BugunListesi> bugun(DateTime an);
  Stream<List<Gorev>> gelenKutusu();
  Stream<Gorev?> gorev(String kimlik);
}
```

- [x] Testleri bellek içi veritabanıyla yaz; `simdi` sabit, 24 Aralık 2026 15:05
- [x] Test yaz: dünün görevi ve bugün 13:00 gecikmiştir (üstünden 1 saat geçti); bugün 15:00 henüz gecikmemiştir
- [x] Test yaz: `siradaki` en eski gecikendir; geciken yoksa ilk saatli, o da yoksa ilk saatsiz görevdir; hiç görev yoksa `null`
- [x] Test yaz: `siradaki` olan görev `kalan` içinde yer almaz
- [x] Test yaz: `kalan` sırası gecikenler, 15:00, 18:30, sonra saatsizlerden yüksek öncelikli, sonra önceliksiz
- [x] Test yaz: tarihsiz görev yalnız `gelenKutusu` içinde; yeni eklenen en üstte
- [x] Test yaz: var olan `İş` etiketi varken `#iş` ikinci etiket açmaz
- [x] Test yaz: her ekleme ve güncelleme, değişen alan kadar `degisiklik` satırı yazar; ikisi aynı işlemdedir
- [x] Test yaz, listede olmayan hâller:
  - Geçmiş günün saatsiz görevi, o günün saatlilerinden sonra gelir; eşitlikte önce eklenen öndedir
  - Boş ad eski adı korur, boş not notu siler, tarihsiz saat kabul edilmez
  - Değeri aynı kalan alan için `degisiklik` satırı yazılmaz; yeni açılan etiketin de satırı vardır
  - Yeni etiketin rengi `gri`dir; rengi kullanıcı dördüncü dilimde seçer
- [x] Drift’i ekle ve sürümünü sabitle, şemanın 1. sürümünü `drift_dev schema dump` ile kaydet, depoyu yaz
- [x] Commit: `feat(gorev): yerel veritabanı ve depo`

## Görev 8: Tamamlama, erteleme, silme ve geri alma

**Sonuç:** Dört eylem de geri alınabilir ve iki kez uygulanmaz.

**Verdiği:**

```dart
typedef GeriAlma = Future<void> Function();
// GorevDeposu içine; görev uygun durumda değilse null döner
Future<GeriAlma?> tamamla(String kimlik);
Future<GeriAlma?> birSaatErtele(String kimlik);
Future<GeriAlma?> yarinaAl(String kimlik);
Future<GeriAlma?> sil(String kimlik);
```

- [x] Test yaz: `tamamla` sonra geri al → görev aynı yerinde ve aynı sırada
- [x] Test yaz: aynı göreve iki kez `tamamla` → ikincisi `null`, tek `degisiklik` satırı
- [x] Test yaz: `birSaatErtele` görevin saatine değil şu ana 1 saat ekler: 15:05 → 16:05; 23:30 → ertesi gün 00:30; saatsiz görev bugün 16:05 olur
- [x] Test yaz: `yarinaAl` geciken görevi bugünün ertesi gününe taşır, saati korur; tarihsiz görevde yarına saatsiz yazar
- [x] Test yaz: `sil` kaydı veritabanından atmaz, `silinme` zamanını yazar; geri alınca listeye döner
- [x] Test yaz, listede olmayan hâller:
  - Zaten yarında olan görevde `yarinaAl` `null` döner; tamamlanmış görev de silinebilir
  - Geri alma bir kez çalışır; bu arada görevin zamanı veya durumu başka yoldan değiştiyse dokunmaz, değişen adı korur
- [x] Eylemleri yaz, testleri geçir
- [x] Commit: `feat(gorev): tamamla, ertele, sil, geri al`

## Görev 9: Yazma alanı

**Sonuç:** + düğmesinden kayda en kısa yol. Tuvalde “Yazma” satırındaki boş, tarih ve saat, etiket ve öncelik, tarih yok ekranları.

**Dosyalar:** `lib/features/yazma/presentation/hizli_ekleme.dart`, `isaretli_denetleyici.dart`, `yazma_saglayicisi.dart`; elle seçim için `lib/features/gorev/presentation/zaman_sayfasi.dart`, `etiket_sayfasi.dart`, `oncelik_sayfasi.dart`, `platform_secici.dart` (Görev 11 de kullanır)

**Verdiği:** `Future<void> yazmaAlaniAc(BuildContext context, WidgetRef ref)`, `final taslakSaglayici` (yazılan metin ve kapatılan işaretler)

- [x] Test yaz: “yarın 10:30’da dişçi” yazılınca “Yarın 10:30” çipi görünür; çipteki çarpı tarihi kaldırır, metin değişmez
- [x] Test yaz: klavyedeki tamam tuşu kaydeder, alanı boşaltır ve açık bırakır
- [x] Test yaz: boş alanda ve yalnız “yarın 15’te” yazılıyken kaydet kapalıdır
- [x] Test yaz: aşağı kaydırıp yeniden açınca yazılan metin durur
- [x] Test yaz: kaydete art arda iki dokunuş tek görev ekler
- [x] Test yaz, listede olmayan hâller:
  - İşarete dokununca bilgi kalkar, sözcük kalır; kapatılan sözcük silinip yeniden yazılınca yine tanınır
  - Elle seçilen zaman ve öncelik yazılanın yerine geçer, elle seçilen etiket yazılanlara eklenir; seçimler de taslakta durur
  - Seçim sayfası açılınca kart kapanır, seçimden sonra taslakla geri gelir; iki sayfa üst üste açılmaz
  - Gün seçilmeden saat seçilirse bugün, saat geçtiyse yarın alınır; cumartesi günü “Hafta sonu” gelecek cumartesidir
  - Kaydedilemezse yazılan geri gelir ve “Kaydedilemedi. Yeniden dene.” yazar; hata raporunda görev metni yoktur
  - Yapıştırılan satırlar tek satıra iner; 2 kat yazıda klavye açıkken kart ekrana sığar
- [x] Yüzen kartı yaz. Zaman, Etiket ve Öncelik simgeleri elle seçim açar, bilgi verilince yerlerini çip alır; Liste simgesi dördüncü dilime kadar gösterilmez
- [x] Commit: `feat(yazma): hızlı ekleme alanı`

## Görev 10: Bugün ve Gelen kutusu

**Sonuç:** İki liste, sekme çubuğu, boş hâller ve geri al. Tuvalde “İlk açılış”, “Bugün” (hatırlatma uyarısı dışında) ve Gelen kutusu ekranları.

**Dosyalar:** `lib/app/yonlendirme.dart`, `lib/features/bugun/presentation/bugun_ekrani.dart`, `lib/features/gelen_kutusu/presentation/gelen_kutusu_ekrani.dart`, `lib/shared/zaman/an_saglayici.dart`, `lib/app/ana_kabuk.dart` (sekme çubuğu), `lib/features/gorev/presentation/gorev_dizisi.dart` ve `gorev_eylemleri.dart` (iki listenin ortak satırları), `lib/shared/bilesenler/sekme_ekrani.dart`, `ekran_basligi.dart`

**Verdiği:** `final anSaglayici` (her dakika ve uygulama öne gelince yenilenen `DateTime`; Bugün listesi `depo.bugun(an)` ile bunu izler)

- [x] Test yaz: saat 23:59’dan 00:01’e geçince başlık “25 Aralık Cuma” olur ve dünkü görev blokta “Dünden kaldı” diye görünür
- [x] Test yaz: blokta Tamamla’ya basınca hareket biter, sonra sıradaki iş bloğa gelir ve listeden çıkar; “Geri al” önceki işi bloğa döndürür
- [x] Test yaz: “1 saat” ve “Yarın” aynı biçimde çalışır; metinler “16:05’e alındı: …” ve “Yarına alındı: …”
- [x] Test yaz: “Saatsiz” yalnız ilk saatsiz görevde yazar
- [x] Test yaz: listede halkaya dokununca görev 600 ms yerinde kalır, sonra çıkar; “Tamamlandı: …” ve “Geri al” 5 saniye, ekran okuyucu açıkken 10 saniye durur
- [x] Test yaz: sağa kaydırma tamamlar, sola kaydırma yarına alır
- [x] Test yaz: hiç görev eklenmemişken “Aklındakini buraya bırak”, o günün işleri bitince “Bugünlük bu kadar”
- [x] Test yaz: rozet, Gelen kutusu’ndaki görev sayısıdır; sıfırsa görünmez
- [x] Test yaz, listede olmayan hâller:
  - Bloğun üst yazısı: “Dünden kaldı”, “21 Aralık’tan kaldı”, “Geciken, 14:05”, “Şimdi, 15:00”, “Sıradaki, 18:30”, “Bugün, saatsiz”
  - “1 saat” gece yarısını aşarsa “Yarın 00:30’a alındı: …” yazar; saatin eki okunuşuna uyar
  - Halkaya 600 ms içinde yeniden dokunmak vazgeçer; bu sırada başka sekmeye geçilse de görev tamamlanır
  - Bloktaki düğmeye art arda iki dokunuş yalnız bir işi değiştirir
  - Kaydedilemezse görev yerinde kalır ve “Kaydedilemedi. Yeniden dene.” yazar
  - Bugüne iş yoksa ve bir şey bitmediyse “Bugün için iş yok” yazar, “Bugünlük bu kadar” değil
  - Android’de geri tuşu Gelen kutusu’ndan Bugün’e döner
- [x] Golden: Bugün ve Gelen kutusu, açık ve koyu
- [x] Ekranları yaz. Yaklaşan ve Listeler sekmeleri dördüncü dilime kadar gizlidir
- [x] Commit: `feat(bugun): Bugün ve Gelen kutusu`

Sonraki dilimlere kalan metinler: ilk açılıştaki “vakti gelince üç kez hatırlatır” hatırlatmayla (ikinci dilim), “Zamanı ve listesi olmayan … görev” ve “Yarına bak” düğmesi Listeler ve Yaklaşan ile (dördüncü dilim) tuvaldeki hâline döner.

## Görev 11: Görev ekranı

**Sonuç:** Yazdığın bir şeyi düzeltebilir, zamanını değiştirebilir ve silebilirsin. Tekrar, liste, öncelik, etiket ve alt görev satırları kendi dilimlerinde eklenir.

**Dosyalar:** `lib/features/gorev/presentation/gorev_ekrani.dart`, `zaman_sayfasi.dart` (Görev 9’da yazıldı), `gorev_eylemleri.dart`, `lib/app/yonlendirme.dart`

- [x] Test yaz: ad değişince kaydet düğmesi olmadan kaydedilir; ad boş bırakılırsa eski ad korunur
- [x] Test yaz: “Ne zaman?” sayfasında Yarın → tarih 25 Aralık, saat korunur; “Tarihi kaldır” → tarih ve saat boş
- [x] Test yaz: sil → önceki ekrana döner ve “Silindi: …” geri al ile görünür
- [x] Test yaz, listede olmayan hâller:
  - Ad ve not, yazma durunca yarım saniye sonra kaydedilir; ekrandan çıkınca ve uygulama arka plana gidince beklemeden
  - Boş bırakılan ada, başka yere dokununca eski ad geri yazılır; yapıştırılan satırlar tek satıra iner
  - Not birden çok satır olabilir; silinince kalkar
  - Tamamla ve Yarına al önceki ekrana döner ve geri alınabilir; görev zaten yarınsa Yarına al kapalıdır
  - Kaydedilemezse ekran kapanmaz, yazılan kalır; geri dönerken olursa listede söylenir
  - Gelen kutusu’ndan açılan görev oraya döner
  - Yazıya Material’ın harf aralığı sızmaz (tema üreticisi)
- [x] Ekranı ve zaman sayfasını yaz; tarih ve saat seçici platformun kendi seçicisidir
- [x] Commit: `feat(gorev): görev ekranı`

## Görev 12: Telefona kurulum ve kapanış

**Sonuç:** Uygulama Redmi Note 15’inde ve bir iPhone’da çalışır.

**Dosyalar:** `.github/workflows/apk.yml`, `.github/workflows/ios.yml`, uygulama ikonları, açılış ekranı, `docs/kurulum.md`

- [x] İmza anahtarını üreten ve GitHub gizli değerlerine koyan betiği yaz (`tool/imza-anahtari.sh`)
- [x] Betiği çalıştır (sen); anahtarın bir kopyasını sen saklarsın, kaybolursa uygulama güncellenemez
- [x] İmzalı APK üreten iş akışını yaz; aynı anahtarla ikinci sürümü üstüne kurup görevlerin durduğunu gör (emülatörde, geçici anahtarla)
- [x] TestFlight iş akışını Omvila’daki örnekten uyarla
- [x] App Store Connect kaydını aç ve gizli değerleri ekle; iki iş akışını ilk kez çalıştır
- [x] Uygulama ikonu ve açılış ekranı; görevler telefonun kendi yedeğine girer (senin kararın, 24 Aralık 2026)
- [x] İki telefonda elle dene: uçak modunda ekle, tamamla, geri al, uygulamayı kapatıp aç, büyük yazı, koyu tema (Redmi Note 15 ve iPhone, 25 Aralık 2026)
- [x] Tuvalle yan yana karşılaştır, farkları `docs/dilimler/dilim-01-tasarim-karsilastirma.md` içine yaz
- [x] Sana göster; onayınla dilim kapanır

## Sonraki dilimler

Her dilimin ayrıntılı planı, önceki dilim kapanırken yazılır.

| Dilim | Tuvaldeki ekranlar |
| --- | --- |
| 2. Hatırlat | Bildirimler, Hatırlatma kontrolü, deneme, Bugün’deki uyarı, bildirimden açılan görev |
| 3. Tekrarla | Yazma · tekrarlayan, Tekrar ve Özel tekrar |
| 4. Düzenle | Yaklaşan, Listeler, Liste, Etiket, Arama, Tamamlananlar, alt görev, öncelik |
| 5. Ritim | Haftalık bakış, Ayarlar, Günlük bildirimler, Gün bölümleri, Tema |
| 6. Hızlı erişim | Widget’lar, Hızlı Ayarlar, simge kısayolu, Siri |
| 7. Koru | Yedek, yedekten yükleme, Çöp kutusu |
