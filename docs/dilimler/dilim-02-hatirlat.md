# Yapım planı: Dilim 2, Hatırlat

25 Ara 2026 · @Sefa Barlas · **Kapandı: 26 Ara 2026** · Seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda saatli görev, sen ilgilenene kadar üç kez hatırlatır. Bildirimden tamamlar veya ertelersin, uygulama kapalı olsa da çalışır. Bundan sonra Mim’i Android telefonunda her gün kullanabilirsin.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Hatırlatma ve Bildirim planlayıcısı), [ekran görüntüleri](../../design/ekranlar/README.md) ve [Mobil Sistem](../../design/sistem/mobil/README.md).

**Mimari:** Hangi hatırlatmanın kurulacağına saf Dart olan planlayıcı karar verir. Kurucu, planı telefonda kurulu olanla karşılaştırır ve yalnız farkı uygular. Aynı kurucu uygulamada, bildirim düğmesinde ve telefon açılırken çalışır; ekranlar bildirim paketini doğrudan görmez.

**Teknolojiler:** `flutter_local_notifications` 23, `timezone`; Android için küçük bir Kotlin, iPhone için küçük bir Swift parçası. Yeni sunucu veya internet izni yoktur.

## Belgelerden doğrulananlar

| Konu | Sonuç |
| --- | --- |
| [Kesin alarm](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) | Android 14 ve üstünde yeni kurulumda kapalı gelir; yedekten dönünce de kapalıdır. İzin yokken kesin alarm kurmak hata verir, yaklaşık alarm kurulabilir |
| Pil kısıtlaması | Kısıtlaması kaldırılan uygulama kesin alarmı izinsiz de kurabilir |
| [iPhone sınırı](https://developer.apple.com/forums/thread/811171) | Bekleyen en çok 64 bildirim; fazlasında son kurulanlar kalır |
| `flutter_local_notifications` 23.2 | `compileSdk` 37 ister. Android’de kurulu alarmların listesini kendi dosyasında tutar; “Durmaya zorla” alarmları siler ama listeyi silmez |
| Xiaomi | Otomatik başlatmanın resmî bir sorgusu yoktur. Yaygın yol belgesizdir; okunamazsa ayara gidilmiş olması yeter sayılır |

## Her görevde geçerli kurallar

[Dilim 1’deki kuralların](dilim-01-yakala-ve-gor.md#her-görevde-geçerli-kurallar) hepsi geçerlidir. Ek olarak:

- Görevin adı yalnız bildirimin başlığına yazılır; bildirimle taşınan veride, günlükte ve hata raporunda yoktur.
- Kapasite: görev hatırlatmaları Android’de 390, iPhone’da 54. Sabah özetinin 7, akşam sorusu, haftalık bakış ve “uygulamayı aç” uyarısının 3 yeri ayrıdır.
- Hatırlatmalar görevin saatinde, 10 dakika ve 1 saat sonra gelir.
- Şema 2 olur; 0.1.0’daki görevler geçişten aynen çıkar.

## Özellikle denenecek durumlar

Tasarım metninde yazmayan, ama hatırlatma kaçırtacak beş durum. Testi parantezdeki görevdedir.

1. **Durmaya zorla:** uygulama yeniden açılınca bütün alarmlar yeniden kurulur, listeye güvenilmez (Görev 4).
2. **Telefon kapalıyken geçen saat:** açılınca o görevin yalnız son hatırlatması gelir, üçü birden değil (Görev 4).
3. **Uygulama açıkken bildirimden Tamamla:** ekrandaki görev de hemen biter (Görev 5).
4. **Gece yarısını aşan hatırlatma:** 23:50 görevi 00:05’te hâlâ yanıt bekler ve bloktadır (Görev 2).
5. **Saat dilimi değişimi:** 09:00 görevi yeni yerin 09:00’unda gelir (Görev 4).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/hatirlatma/domain/` | Planlayıcı, hatırlatma hâli, izinler; saf Dart |
| `lib/features/hatirlatma/data/` | Bildirim paketi, telefon ayarları, kurucu, arka plan girişleri |
| `lib/features/hatirlatma/presentation/` | Hatırlatma kontrolü ve Bugün’deki uyarı |
| `lib/features/gorev/data/` | Yeni tablolar: `hatirlatma`, `ayar` |
| `android/app/src/main/kotlin/` | Pil ve otomatik başlatma ayarı, telefon açılınca yeniden kurma |
| `ios/Runner/` | Arka planda bildirim düğmesi, “Zamana duyarlı” yetkisi |

## Görev 1: Planlayıcı

**Sonuç:** Verilen görevler, saat ve kapasiteyle hangi hatırlatmaların kurulacağı bellidir.

**Dosyalar:** `lib/features/hatirlatma/domain/planlayici.dart`, `test/features/hatirlatma/planlayici_test.dart`

**Verdiği:**

```dart
const hatirlatmaAraliklari = [Duration.zero, Duration(minutes: 10), Duration(hours: 1)];
typedef Hatirlatilacak = ({String kimlik, String ad, DateTime an});
final class Hatirlatma { int bildirim; String kimlik, ad; int sira; DateTime an; DateTime? sonraki; }
typedef HatirlatmaPlani = ({List<Hatirlatma> kurulacak, DateTime? uygulamayiAc});
HatirlatmaPlani planla(Iterable<Hatirlatilacak> isler, {required DateTime simdi, required int kapasite});
```

- [x] Test yaz: 18 görev, kapasite 54 → 54 hatırlatma; her görev üçer kez
- [x] Test yaz: 200 görev sonraki 48 saatte, kapasite 390 → 200 ilk ve en yakın 190 sonraki; kapasite 54 → en yakın 54 ilk
- [x] Test yaz: sıra yakındaki ilkler, yakındaki sonrakiler, uzaktaki ilkler, uzaktaki sonrakilerdir; 48 saat sınırı dahildir
- [x] Test yaz: saati geçmiş görevin yalnız kalan hatırlatmaları kurulur; bir saati geçmişse hiç kurulmaz
- [x] Test yaz: hepsi sığarsa `uygulamayiAc` boştur; sığmayan varsa en erkeninden önceki günün 12:00’si, o geçtiyse aynı günün 12:00’si, o da geçtiyse bir saat öncesidir
- [x] Test yaz: bildirim numaraları çakışmaz, aynı görev ve saat için hep aynıdır, 16’dan küçük (ayrılmış) ve 2²⁸’den büyük olmaz; `sonraki` yalnız kurulan bir sonrakini gösterir
- [x] Planlayıcıyı yaz, testleri geçir
- [x] Commit: `feat(hatirlatma): bildirim planlayıcısı`

## Görev 2: Şema 2 ve yanıt bekleyen görev

**Sonuç:** Hangi hatırlatmanın kurulduğu bilinir; hatırlatması gelen görev Bugün’de öne geçer.

**Dosyalar:** `veritabani.dart`, `gorev_deposu.dart`, `gorev.dart`, `bugun_listesi.dart`, `lib/features/hatirlatma/domain/hatirlatma_hali.dart`, `lib/shared/zaman/zaman_metni.dart`, `drift_schemas/drift_schema_v2.json`

**Verdiği:**

```dart
// hatirlatma(bildirim PK, gorev, gorev_ani, sira) ve ayar(ad PK, deger); ikisi de telefona özeldir, degisiklik yazmaz
enum SiradakiNeden { bekliyor, geciken, saatli, saatsiz }
typedef HatirlatmaHali = ({DateTime son, DateTime? sonraki});
HatirlatmaHali? hatirlatmaHali(Gorev g, DateTime an);   // hiç hatırlatmadıysa null
bool yanitBekliyor(Gorev g, DateTime an);               // hatırlattı ve saatinin üstünden 1 saat geçmedi
String saatinde(GunSaati s);                            // '15:00’te', '15:10’da'
Future<List<Hatirlatilacak>> GorevDeposu.hatirlatilacaklar();   // dünden başlayarak saatli açık görevler
```

- [x] Test yaz: 1. sürümün veritabanındaki görev, etiket ve değişiklik kaydı geçişten sonra aynen durur
- [x] Test yaz: kurulan hatırlatması gelmiş görev bloktadır, ondan eski gecikenden öncedir; hatırlatması kurulmamış görev “Şimdi, 15:00” olarak kalır
- [x] Test yaz: 23:50 görevi 00:05’te yanıt bekler; 00:50’de gecikendir
- [x] Test yaz: görevin saati değişince eski hatırlatma sayılmaz (15:00’ten 14:50’ye alınınca da)
- [x] Test yaz: başka bir bağlantı yazarken bekleyen yazma sonra tamamlanır
- [x] Test yaz: `saatinde` bütün saat ve dakikalarda okunuşa uyar
- [x] Şemayı 2 yap, geçişi yaz, `drift_schemas/` güncelle
- [x] Commit: `feat(gorev): kurulan hatırlatmalar ve yanıt bekleyen görev`

## Görev 3: Bildirim paketi ve telefon ayarları

**Sonuç:** İki platformda bildirim kurulur, izinler okunur ve ayarlar açılır.

**Dosyalar:** `lib/features/hatirlatma/data/bildirimler.dart`, `telefon_bildirimleri.dart`, `telefon_izinleri.dart`, `ayar_deposu.dart`; Android bildirimi, Kotlin, simge ve yedek kuralları; iOS yetkisi ve `AppDelegate.swift`

**Verdiği:**

```dart
abstract interface class Bildirimler {
  int get kapasite;
  Future<void> baslat({void Function(BildirimYaniti)? onDokun});
  Future<BildirimYaniti?> acilis();
  Future<bool> izinVar();
  Future<bool> kesinOlur();
  Future<Map<int, String>> bekleyenler();   // numara → imza (başlık, metin, veri)
  Future<Set<int>> gorunenler();
  Future<void> kur(Bildirim b);
  Future<void> kaldir(int no);
  Future<void> tazele();                    // Android: kurulu alarmları telefona yeniden verir
}
```

- [x] Test yaz: bildirim paketinin alıcıları ve izinleri Android bildiriminde; internet izni yine yok
- [x] Test yaz: paketin kendi listesi telefonun yedeğine girmez, veritabanı girer
- [x] Test yaz: bildirimin verisinde görevin adı yoktur
- [x] Bildirim simgesini Mim’in tek renk ikonundan yap; yayın derlemesinde atılmasın
- [x] Android: `Tamamla`, `1 saat`, `Yarın`; kanal `hatirlatma`; sonraki hatırlatma kuruluysa önceki onun zamanında kalkar
- [x] iPhone: aynı üç düğme; bir görevin hatırlatmaları tek grupta durur
- [x] İki platformun derlendiğini gör
- [x] Commit: `feat(hatirlatma): bildirimler ve telefon ayarları`

## Görev 4: Kurucu

**Sonuç:** Telefonda kurulu olan her zaman plana eşittir.

**Dosyalar:** `lib/features/hatirlatma/data/hatirlatma_kurucu.dart`, `hatirlatma_saglayicilari.dart`, `lib/app/hatirlatma_bekcisi.dart`

**Verdiği:** `class HatirlatmaKurucu { Future<void> kur({bool tazele = false}); }`; aynı anda bir kez çalışır, bu sırada gelen istek bir kez daha çalıştırır

- [x] Test yaz: görev eklenince üç bildirim kurulur; ikinci çalıştırma hiçbir şey yapmaz; ad değişince yenilenir; tamamlanınca kurulular ve ekrandaki kalkar
- [x] Test yaz: geri alınca hatırlatmalar geri gelir
- [x] Test yaz: bildirim izni yoksa hiçbir şey kurulmaz; alarm izni yoksa yaklaşık kurulur, izin gelince kesin olarak yenilenir
- [x] Test yaz: ilk çalıştırma alarmları telefona yeniden verir
- [x] Test yaz: kaçan hatırlatmalardan yalnız sonuncusu bırakılır; 24 saatten eskisi ve biten görevinki kaldırılır
- [x] Test yaz: saat dilimi değişince an yeniden hesaplanır
- [x] Test yaz: bir bildirim kurulamazsa ötekiler kurulur, hata raporunda görev metni yoktur
- [x] Uygulama açılınca, öne gelince ve görev değişince çalıştır
- [x] Commit: `feat(hatirlatma): hatırlatmaları kur ve yenile`

## Görev 5: Bildirim düğmeleri ve yeniden başlatma

**Sonuç:** Uygulama kapalıyken de düğmeler çalışır; telefon yeniden başlayınca hatırlatmalar sürer.

**Dosyalar:** `lib/features/hatirlatma/data/arka_plan.dart`, `YenidenKurAlicisi.kt`, `AppDelegate.swift`, `lib/app/yonlendirme.dart`

- [x] Test yaz: `Tamamla` görevi bitirir, `1 saat` şu andan bir saat sonraya, `Yarın` ertesi gün aynı saate alır; üçünde de plan yenilenir
- [x] Test yaz: bitmiş veya silinmiş görevde düğme bir şey değiştirmez
- [x] Test yaz: açık ekran, başka bir veritabanı bağlantısının yazdığını hemen gösterir
- [x] Test yaz: bildirime dokununca görev, Bugün’ün üstünde açılır; görev artık yoksa Bugün açılır
- [x] Android’de telefon açılınca, saat dilimi değişince, uygulama güncellenince ve alarm izni verilince yeniden kur
- [x] Commit: `feat(hatirlatma): bildirim düğmeleri ve yeniden başlatma`

## Görev 6: Hatırlatma kontrolü

**Sonuç:** İzinler nedenleriyle istenir ve bir dakika sonra deneme gelir. Tuvalde KontrolAndroid, KontrolIphone, KontrolDeneme, KontrolGelmedi, KontrolTamam.

**Dosyalar:** `lib/features/hatirlatma/presentation/hatirlatma_kontrolu.dart`, `lib/features/hatirlatma/domain/izinler.dart`, `lib/shared/bilesenler/izin_adimi.dart`, `ayar_satiri.dart`

- [x] Test yaz: Xiaomi’de dört, öteki Android’de üç, iPhone’da bir adım; metin sayıyı söyler
- [x] Test yaz: ayardan dönünce adım kendiliğinden “Açık” olur; hepsi açılınca deneme kurulur ve “Gelmesi gereken saat 15:06” yazar
- [x] Test yaz: Geldi → hazır ekranı; Gelmedi → iki ayar ve “Yeniden dene”; deneme bildirimine dokunmak Geldi sayılır
- [x] Test yaz: ilk saatli görev kaydedilince ekran bir kez açılır ve görev zaten kayıtlıdır; saatsiz görevde ve ikinci saatlide açılmaz
- [x] Test yaz: “Rahatsız Etmeyin’de de göster” ve “Odak açıkken de göster” açılıp kapanır
- [x] Golden: beş ekran, açık ve koyu; 2 kat yazıda taşma yok
- [x] Commit: `feat(hatirlatma): Hatırlatma kontrolü`

## Görev 7: Bugün, görev ekranı ve cümleler

**Sonuç:** Tuvaldeki Main, BugunUyari, GorevBekliyor ve hatırlatma cümleleri.

**Dosyalar:** `bugun_ekrani.dart`, `gorev_dizisi.dart`, `gorev_ekrani.dart`, `zaman_sayfasi.dart`, `oncelik_sayfasi.dart`, `lib/shared/bilesenler/uyari_seridi.dart`

- [x] Test yaz: blokta “15:00’te hatırlattı” ve nokta; listede bekleyen görevin halkası noktalı
- [x] Test yaz: kapalı her ayarın kendi uyarısı var, düğmesi kontrolü açar; ayar açılınca uyarı kalkar; hiç saatli görev yokken uyarı yok
- [x] Test yaz: bekleyen görevde “15:00’te hatırlattı”, “Bir şey seçmezsen 15:10’da yeniden hatırlatır.”, 1 saat sonra, Yarın, Başka zaman
- [x] Test yaz: BugunIlk, “Ne zaman?” ve Öncelik cümleleri tuvaldeki gibidir
- [x] Golden: Bugün (bekleyen, uyarılı) ve bekleyen görev, açık ve koyu
- [x] Commit: `feat(bugun): hatırlatan görev ve ayar uyarısı`

## Görev 8: Deneme ve kapanış

**Sonuç:** Android emülatöründe denenmiş, sabah telefona kurulmaya hazır dal. Sonradan iPhone simülatöründe de denendi; gerçek iPhone’da hiçbir deneme yapılmadı.

- [x] Android emülatörü (Pixel 9 Pro, Android 16): bildirimin gelmesi, üç düğme uygulama kapalıyken, yeniden başlatma, durmaya zorla, uçak modu, koyu tema, 2 kat yazı, 200 görev
- [x] iPhone simülatörü (iPhone 17, iOS 27.3; 25 Aralık 2026 sabahı, 0.7.0 koduyla): aşağıda
- [x] 0.1.0 üstüne kurulumda görevler durur (emülatörde, iki paket de aynı yerel anahtarla)
- [x] Tuvalle karşılaştır, farkları [dilim-02-tasarim-karsilastirma.md](dilim-02-tasarim-karsilastirma.md) içine yaz
- [x] `AGENTS.md`, `README.md` ve ekran listesini güncelle
- [x] Redmi Note 15: aşağıdaki listenin tamamı sorunsuz (25 Aralık 2026, 0.7.0; gece denemesi 26 Aralık 2026, 0.7.1). Ekran 01:44’ten 09:48’e kadar kapalıyken 07:00–08:30 arasındaki dokuz hatırlatmanın hepsi, telefonun kendi kaydına göre saatinden 1–2 saniye sonra geldi
- [x] iPhone: güncelleme, izin, kilitliyken deneme, bildirim düğmeleri, Odak modu, üç hatırlatmanın tek grupta durması, uçak modu ve yeniden başlatma sorunsuz (25 Aralık 2026, 0.7.0); gece kurulan hatırlatmalar sabah zamanında geldi (26 Aralık 2026)
- [x] Sana göster; onayınla dilim kapanır

### Android emülatöründe görülen

- 0.1.0’daki beş görev, etiketi ve tarihleri güncellemeden sonra durdu. Saatli olanın hatırlatmaları izin verilince kuruldu.
- Uçak modunda ve uygulama kapalıyken hatırlatma dakikasında geldi; Tamamla, 1 saat ve Yarın görevi değiştirdi, plan yenilendi.
- Durmaya zorlayınca bütün alarmlar silindi. Mim açılınca hepsi yeniden kuruldu ve bu arada kaçan tek hatırlatma geldi.
- 200 görevde 390 hatırlatma ve “Mim’i bir kez aç” kuruldu. Telefon yeniden başlayınca, Mim açılmadan, 391’i de geri geldi.
- Bulunan hata: arka plan ile açık uygulama aynı anda yazınca biri “database is locked” ile düşüyordu. Artık sırasını bekliyor; testi `gorev_deposu_test.dart` içinde.

### iPhone simülatöründe görülen

- 0.1.0’ın üstüne 0.7.0 kuruldu: 0.1.0’ın veritabanına elle konan üç görev; notu, saati ve önceliğiyle durdu. Bugün’de “Hatırlatmalar gelmiyor” uyarısı çıktı.
- İlk saatli görevde kontrol açıldı, “İzin ver” iPhone’un sorusunu gösterdi. Deneme ekran kilitliyken geldi; bildirimden açılınca “Hepsi hazır” göründü.
- Mim kapalıyken hatırlatma dakikasında geldi. Kilit ekranında Tamamla görevi bitirdi, 1 saat bir saat sonraya, Yarın ertesi güne aldı; hiçbirinde Mim’in ekranı açılmadı.
- Tamamlanan görevin 10 dakika sonraki hatırlatması gelmedi.
- Simülatör yeniden başladı, Mim açılmadı; dokunulmayan görevin 10 dakika sonraki hatırlatması yine dakikasında geldi.
- Mim kapalıyken bildirimin kendisine dokununca görev “10:04’te hatırlattı” ve yeni zaman satırlarıyla açıldı.
- Koyu tema ve iPhone’un en büyük yazısında Bugün, hatırlatan görev ve Hatırlatma kontrolünün deneme adımı okunuyor. Tek kusur: burada “Gelmedi” düğmesi sözcüğün ortasından bölünüyor (“Gelme / di”). Düzeltilmedi; görünüm kararı.
- Denenmedi: Odak modu, uçak modu, 1 saat sonraki üçüncü hatırlatma, aynı görevin bildirimlerinin tek grupta durması, “Gelmedi” yolu.

### Redmi Note 15’te denenecekler

1. APK’yı 0.1.0’ın üstüne kur. Eski görevlerin durduğuna bak.
2. Saatli bir görevin yoksa bir tane yaz; Bugün’deki uyarıdan Hatırlatma kontrolünü aç. Dört adım görünmeli.
3. Pil adımında Xiaomi’nin “Kısıtlama yok” sayfası, Otomatik başlatma adımında kendi listesi açılmalı. Ayardan dönünce adım “Açık” olmalı.
4. Denemeyi ekran kilitliyken bekle.
5. Birkaç dakika sonraya üç görev yaz, Mim’i son uygulamalardan kaydırıp kapat. Bildirimlerde sırayla Tamamla, 1 saat ve Yarın’a bas, sonra Mim’i açıp görevlere bak.
6. Telefonu yeniden başlat, Mim’i açma; sonraki hatırlatma yine gelmeli.
7. Sabaha bir görev kur, telefonu gece boyu ekranı kapalı bırak. Hatırlatma en çok 1 dakika sapmalı.

### iPhone’da denenecekler

Aşağıdakilerin çoğu önce simülatörde görüldü; telefonda denenen ve kalan adımlar yukarıdaki “iPhone” satırındadır. Simülatör imzayı, pil davranışını ve Odak’ı göstermez.

1. Actions › ios ile TestFlight’a yükle. İmza adımı düşerse önce “zamana duyarlı bildirim” yetkisine bak: `com.sefabarlas.mim` kimliğinde Time Sensitive Notifications açık olmalı.
2. 0.1.0’ın üstüne kur. Eski görevler durmalı.
3. Saatli bir görev yaz. Hatırlatma kontrolü bir kez açılmalı ve “iPhone’da tek izin yeterli.” demeli. “İzin ver” iPhone’un sorusunu açmalı.
4. Ekranı kilitle, bir dakika sonra denemeyi bekle. Bildirime dokununca “Hepsi hazır” görünmeli.
5. Üç dakika sonraya bir görev yaz, Mim’i yukarı kaydırıp kapat, ekranı kilitle. Hatırlatma dakikasında gelmeli.
6. Kilit ekranında bildirime basılı tut; Tamamla, 1 saat ve Yarın görünmeli.
7. Üç ayrı görevde, Mim kapalıyken bu üç düğmeye bas. Mim’i açınca biri bitmiş, biri bir saat sonraya, biri yarına alınmış olmalı.
8. Tamamladığın görevin 10 dakika sonraki hatırlatması gelmemeli.
9. Bir göreve hiç dokunma: 10 dakika ve 1 saat sonra yine gelmeli, bildirimleri tek grupta durmalı.
10. Bildirimin kendisine dokun: görev açılmalı, “…’te hatırlattı” ve yeni zaman satırları görünmeli.
11. “Odak açıkken de göster” anahtarını aç, bir Odak modu başlat, hatırlatma yine görünmeli. Anahtar kapalıyken görünmemeli.
12. Uçak modunda bir hatırlatma bekle.
13. Telefonu yeniden başlat, Mim’i açma; sonraki hatırlatma gelmeli.
14. Koyu temada ve en büyük yazıda Bugün, görev ve Hatırlatma kontrolü ekranlarına bak.

## Bu dilimde olmayan

- Sabah özeti, akşam sorusu ve haftalık bakış beşinci dilimde gelir; yerleri ayrılmıştır.
- Tekrarlayan görevin sonraki üç zamanı üçüncü dilimde kurulur. Planlayıcı aynı görevin birden çok zamanını şimdiden kabul eder.
- “Bildirimlerde adı gizle” Ayarlar ile beşinci dilimde gelir. O zamana kadar telefonun kendi kilit ekranı ayarı geçerlidir.
