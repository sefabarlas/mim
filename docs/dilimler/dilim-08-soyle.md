# Yapım planı: Dilim 8, Söyle

26 Ara 2026 · @Sefa Barlas · Kapandı (27 Aralık 2026)

> **Kodu yazan ajan için:** görevler sırayla, `superpowers:executing-plans` ile yapılır; biten adımın kutusu işaretlenir.

Bu dilimin sonunda mikrofona basıp “yarın akşam sekizde annemi ara” dersin, saat işaretlenir ve Kaydet’e basarsın. Mim’i ilk kez açan kişi de cümleyle yazabileceğini ilk ekranda görür.

**Dayanak:** [Söyle tasarımı](../urun/soyle.md), [ilk sürüm tasarımı](../urun/ilk-surum.md), [ekran görüntüleri](../../design/ekranlar/README.md#sesle-ekleme), [QuickAdd](../../design/sistem/mobil/components/QuickAdd/README.md), [EmptyState](../../design/sistem/mobil/components/EmptyState/README.md) ve [Tip](../../design/sistem/mobil/components/Tip/README.md) kılavuzları.

**Mimari:** Telefon yalnız metin üretir. Metin, yazılanla aynı taslağa (`TaslakDenetimi.metinYaz`) girer; işaret, çip ve kaydetme değişmez. Söylenen sayılar çözücünün girişinde rakama çevrilir, var olan kalıplar aynen çalışır.

```
mikrofon → SesDinleyici (Kotlin / Swift, cihaz içi) → metin
  → taslak → sözcükler → “sekizde” = “8’de” → var olan kalıplar → çip
```

**Teknolojiler:** Yeni Flutter paketi yok. Android `SpeechRecognizer`, iPhone `Speech` ve `AVFoundation`.

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- Şema değişmez. Android’e yalnız `RECORD_AUDIO` eklenir; `INTERNET` eklenmez.
- İnternetli tanımaya hiçbir durumda geçilmez. Ses ve söylenen metin saklanmaz, günlüğe yazılmaz.
- Android 13’ten eskide mikrofon görünmez.
- Hiçbir görev kendiliğinden kaydedilmez.
- Ekrandaki metinler [soyle.md](../urun/soyle.md) içindekilerin aynısıdır.

## Özellikle denenecek durumlar

1. **Geç gelen söz:** Kaydet’ten veya kapattıktan sonra gelen son sonuç yeni, boş alana yazılmaz (Görev 4).
2. **Mikrofona iki kez basmak:** tek dinleme başlar (Görev 4).
3. **Ekran okuyucu:** telefon kendi sesini görev adına yazmaz; “Dinliyorum” okunmaz, yalnız titrer (Görev 4).
4. **İzin sonradan kapatılırsa:** düğme sessizce ölmez, Ayarları aç çıkar (Görev 4).
5. **Dinlerken Hatırlatma kontrolü veya bildirim açılırsa:** dinleme durur, sözler taslakta kalır (Görev 4).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/yazma/domain/soz_sayi.dart` (yeni) | Sayı sözcüklerini rakama çevirir; saf Dart |
| `lib/features/yazma/domain/saat_kaliplari.dart` | Saat ve dakika, çeyrek, kala, geçe |
| `lib/features/ses/data/ses_dinleyici.dart` (yeni) | Telefonun dinleyicisi; testler sahtesini verir |
| `lib/features/ses/presentation/dinleme.dart` (yeni) | Dinlemenin hâli; sözleri taslağa yazar |
| `lib/features/yazma/presentation/hizli_ekleme.dart` | Mikrofon, dinleme ve mesaj hâlleri |
| `android/…/mim/SesKanali.kt`, `ios/Runner/SesKanali.swift` (yeni) | Cihaz içi tanıma; `mim/ses` kanalı |
| `lib/features/bugun/presentation/ilk_ekran.dart` (yeni) | Örnek cümleler |
| `lib/features/bugun/presentation/widget_ipucu.dart` (yeni) | İpucunun koşulu ve kutusu |
| `lib/shared/bilesenler/ipucu_kutusu.dart` (yeni) | `Tip` bileşeni |

## Görev 1: Ses denemesi

**Sonuç:** Redmi Note 15’te ve iPhone’da cihaz içi Türkçe tanımanın çalışıp çalışmadığı bilinir. Uygulama atılır, depoya girmez.

- [x] Yalnız dinleyip sonucu ve süreleri gösteren küçük uygulama
- [x] İki telefonda aşağıdaki on cümle (sen). Redmi uçak modunda da denendi; iPhone’un uçak modu kabul denemesinde kesinleşir
- [x] Sonucu bu belgeye yaz: destek, paket veya dikte dosyası, sayıların yazılışı, susunca bitme süresi, sondaki nokta
- [x] **Biri çalışmazsa dur ve sor.** İkisi de çalıştı, dilim sürüyor

Cümleler: yarın akşam sekizde annemi ara · yarın üçte Ayşe’yi ara · yarın dokuz buçukta dişçi · yarın on dört otuzda toplantı · yarın dokuza çeyrek kala çıkış · on beş dakika sonra fırını kapat · her pazartesi dokuzda haftalık plan · ayın beşinde aidat · beşte bir indirim · iki ekmek al

### Redmi Note 15 sonucu (26 Aralık 2026)

Android 16. Türkçe paket kuruluydu, cihaz içi tanıma uçak modu açıkken de çalıştı. Tablo uçak modu kapalıyken yapılan ilk turdur. Son sütun, bugünkü çözücünün telefonun yazdığından çıkardığıdır (24 Aralık 2026, 20:00).

| Söylenen | Telefonun yazdığı | Bugünkü sonuç |
| --- | --- | --- |
| yarın akşam sekizde annemi ara | yarın akşam 8.00'de annemi ara | doğru |
| yarın üçte Ayşe’yi ara | yarın 3.00'te ayşe'yi ara | doğru |
| yarın dokuz buçukta dişçi | yarın 9.30'da dişçi | doğru |
| yarın on dört otuzda toplantı | yarın 14.30'da toplantı | doğru |
| yarın dokuza çeyrek kala çıkış | yarın 9.45 çıkış | **yanlış**: saat yok; telefonun yazdığı saat de yanlış |
| on beş dakika sonra fırını kapat | 15 dakika sonra fırını kapat | doğru |
| her pazartesi dokuzda haftalık plan | her pazartesi 9.00'da haftalık plan | doğru |
| ayın beşinde aidat | ayın 5'inde aidat | doğru |
| beşte bir indirim | 5'te 1 indirim | **yanlış**: 17:00 oluyor |
| iki ekmek al | iki ekmek al | doğru |

- Dinleme, son sözden sonra en çok 0,7 saniyede bitti; cümle arasında durana kısa gelebilir.
- Sonda nokta gelmedi. Özel adlar küçük harfle geldi.
- Bilgisayar sesiyle dinletilen kayıtlarda (yalnız ara sonuç alınabildi) başka yazışlar görüldü: “9'a 10 kala”, “8.20 geçe” (sekizi yirmi geçe), “saat 8.30”, “üçe çeyrek kala”.
- Uçak modu turunda on cümlenin yedisi aynı yazıldı; “yarın 3.00'de” yine doğru çözülüyor.
- **Telefon “kala”yı yanlış çeviriyor:** “dokuza çeyrek kala” üç turda da “9.45”, “yediye on kala” “7.50” geldi; doğruları 8.45 ve 6.50. Son ara sonuç ve öteki seçenekler de aynı yanlışı taşıyor. “Sekizi çeyrek geçe” doğru: “8.15”.
- Cümle ortasında kısa duraksama dinlemeyi kesmedi: “yarın akşam 8.00'de annemi ara”.
- “Beşte bir indirim” ikinci turda “1/5 indirim” geldi; adda kalıyor, doğru.
- “Yarın akşam sekizde annemi ara” ikinci turda bütünüyle “y****” geldi: telefon yanlış duyduğu sözcüğü küfür sayıp yıldızlamış. Yıldızlı sonuç alana yazılmamalı; öteki seçenekler yıldızsızsa ilki alınır, yoksa “Bir şey duyulmadı” denir.

### iPhone 16 Plus sonucu (26 Aralık 2026)

iOS 27.2.1. Yalnız cihaz içi tanıma istendi ve çalıştı. Dikte kapalıyken ne olduğu denenmedi.

| Söylenen | Telefonun yazdığı | Bugünkü sonuç |
| --- | --- | --- |
| yarın akşam sekizde annemi ara | Yarın akşam sekizde annemi ara | **yanlış**: 19:00, “sekizde” adda |
| yarın üçte Ayşe’yi ara | Yarın üçte Ayşe'yi ara | **yanlış**: saat yok |
| yarın dokuz buçukta dişçi | Yarın 9:30'da dişçi | doğru |
| yarın on dört otuzda toplantı | Yarın 14:30'da toplantı | doğru |
| yarın dokuza çeyrek kala çıkış | Yarın 8:45 çıkış | doğru |
| on beş dakika sonra fırını kapat | 15 dakika sonra fırını kapat | doğru |
| her pazartesi dokuzda haftalık plan | Her pazartesi dokuzda plan | **yanlış**: saat yok; “haftalık” da gelmedi |
| ayın beşinde aidat | Ayın 5'inde aidat | doğru |
| beşte bir indirim | Beşte bir indirim | doğru |
| iki ekmek al | İki ekmek al | doğru |

- Üç yanlış da yazıyla gelen saattendir; Görev 2’nin kuralları bunun içindir.
- Dinleme bitirildikten sonra son sonuç iki saniyeye kadar gecikti; ara sonuç o sırada hep aynıydı. Ekran son sonucu beklemeden ara metinle devam eder.
- Sonda nokta gelmedi, cümle büyük harfle başladı.

## Görev 2: Söylenen sayılar

**Sonuç:** [Tasarımdaki tablo](../urun/soyle.md#söylenen-sayılar) testten geçer, eski örneklerin hiçbiri değişmez. Görev 1’in sonucu gelmeden başlamaz: telefonun yazışı kalıpları değiştirebilir.

**Verdiği:** `List<Sozcuk> sozSayilari(List<Sozcuk> sozcukler, {bool sesli})`, `coz(…, {bool sesli})`. Sözcük tipi `cozucu.dart` içindeki `_Sozcuk`’tur, herkese açılır. Birden çok sözcük tek sözcük olur: `bas` ilkinin, `son` sonuncunun yeri, `oz` rakamlı hâli (“on beşte” → “15’te”).

- [x] Test yaz: tasarım tablosunun bütün satırları `ornekler.csv` sonuna, tablodaki an ve sonuçlarla
- [x] Test yaz: çift eşitliği; “sekizde/8’de”, “on beşte/15’te”, “dokuz buçukta/9 buçukta”, “on beş ocak/15 ocak”, “üç gün sonra/3 gün sonra”, “ayın beşinde/ayın 5’inde”, “her ayın birinde/her ayın 1’inde” aynı `Cozum`’u verir
- [x] Test yaz: “yüz beş dakika sonra”, “haftada bir”, “3 günde bir”, “iki ekmek al”, “onu ara”, “ona sor” değişmez; “ameliyattan üç gün sonra kontrol” adda kalır
- [x] Test yaz: “saat 8 30 ilaç” 08:30; “yarın 9’a çeyrek kala” 08:45; “yarın 8’i 20 geçe” 08:20; “yarın üçe çeyrek kala” 14:45; “yarın yediye çeyrek kala” 06:45
- [x] Test yaz: sesle gelen, günün yanındaki eksiz saat. Dakikası 30’a kadarsa saattir (“yarın 8.15 servis” 08:15). 30’dan büyükse “kala” yanlış çevrilmiş olabilir, saat alınmaz (“yarın 9.45 çıkış” adda kalır). Ekli gelen (“9.45'te”) her zaman saattir; “saat 9.45” ise “saat dokuza çeyrek kala” da olabilir, alınmaz. Klavyeyle yazılanda kural değişmez
- [x] Test yaz: işarete dokununca “on beşte” bütünüyle adda kalır
- [x] Düştüğünü gör: `fvm flutter test test/features/yazma`
- [x] `soz_sayi.dart`: 1–59 arası sayı ve şu ekler: bulunma (sekizde), ayın gününde (beşinde), `kala` önünde yönelme (dokuza), `geçe` önünde belirtme (sekizi). Önünde “yüz” olan sayı çevrilmez; “bir” yalnız “saat bir” ve “bir buçukta” içinde çevrilir. “Onda” ve “birde” yalnız önlerinde “saat”, gün veya gün bölümü varken; kesir kuralı tasarımdaki gibi
- [x] `saat_kaliplari.dart`: saat ve ardından 10–59 dakika; çeyrek, kala, geçe. Öğleden sonra kararı söylenen saate göre, çıkarma ondan sonra
- [x] Geçtiğini gör: `fvm flutter test test/features/yazma`
- [x] Commit: `feat(yazma): yazıyla söylenen saat ve sayı anlaşılır`

## Görev 3: Telefonun dinleyicisi

**Sonuç:** İki platform aynı olayları gönderir; ekran henüz değişmez.

**Verdiği:**

```dart
enum SesDurumu { yok, hazir, paketYok }
enum SesSonu { tamam, duyulmadi, izinYok, paketYok, hata }

sealed class SesOlayi {}
class SesMetni extends SesOlayi { final String metin; }   // o ana kadarki bütün metin
class SesDuzeyi extends SesOlayi { final double duzey; }  // 0–1
class SesBitti extends SesOlayi { final SesSonu sonu; }   // her dinlemede bir kez, en son

abstract interface class SesDinleyici {
  Future<SesDurumu> durum();
  Stream<SesOlayi> dinle();          // izni gerekirse o anda sorar; abonelik bitince dinleme durur
  Future<void> bitir();              // o ana kadarkini sonuçlandırır
  Future<bool> paketIndir();         // indi mi
  Future<void> ayarlariAc();
}
final sesDinleyiciSaglayici = Provider<SesDinleyici>(…);
```

- [x] Test yaz (Dart, sahte kanal): olayların çözülmesi, bilinmeyen olay yok sayılır, `SesBitti` akışı kapatır, kanal hatası `SesSonu.hata` olur
- [x] Test yaz: bildirim dosyasında `RECORD_AUDIO` var, `INTERNET` yok; `Info.plist` içinde mikrofon ve konuşma tanıma açıklamaları var
- [x] Test yaz (Kotlin): tanıma hata kodunun `SesSonu` karşılığı; 7 (eşleşme yok) ve 6 (söz yok) `duyulmadi`, 9 `izinYok`, 13 `paketYok`, kalanı `hata`
- [x] Android: `createOnDeviceSpeechRecognizer`, `tr-TR`, ara sonuçlar açık; paket `checkRecognitionSupport` ve `triggerModelDownload` ile. API 33’ten eskide `yok`
- [x] iPhone: `requiresOnDeviceRecognition = true`; son sözden 2, hiç söz yoksa 8, toplam 60 saniye. Bitirince son sonuç yarım saniyede gelmezse son ara metin sonuç sayılır. `supportsOnDeviceRecognition` yanlışsa `yok`
- [x] iPhone: arama veya başka uygulama sesi alınca dinleme biter
- [x] Android: ses odağı izlenmiyor; dinlerken arama gelmesi Redmi’de denendi, sorun çıkmadı (26 Aralık 2026)
- [x] Mikrofon açılınca telefon `hazir` bildirir; titreşimi ve 60 saniyeyi Dart onunla başlatır (Görev 4)
- [x] Test yaz: yıldızlı sonuç atlanır, ilk yıldızsız seçenek alınır; hiç yoksa `duyulmadi`
- [x] Redmi’de bütün ara sonuçlara bak: “kala” bir an görünüyorsa saat bir eksiltilir, görünmüyorsa Görev 2’nin kuralı kalır. Karar: ara sonuçlara ayrıca bakılmadı; “9.45” gelirse iş saatsiz kalır, “9'a çeyrek/çrek kala” gelirse 08:45 olur
- [x] Kotlin testleri ve iki derleme geçer; `fvm flutter test test/features/ses`
- [x] Commit: `feat(ses): cihaz içi Türkçe tanıma`

İzin açıklamaları (iPhone): mikrofon “Görevi söyleyerek eklemen için. Ses telefonundan çıkmaz.”, konuşma tanıma “Söylediğini telefonunda yazıya çevirmek için.”

## Görev 4: Yazma alanında dinleme

**Sonuç:** Tuvaldeki Yaz, YazSes, YazSesYazi, YazSesSon, YazSesYok, YazSesIzin ve YazSesPaket.

**Kullandığı:** Görev 3’ün `SesDinleyici`’si. **Verdiği:** `yazmaAlaniAc(context, ref, {liste, bool sesle = false})` ve `Notifier` olan `dinlemeSaglayici` (`basla()`, `bitir()`, `yeniden()`, `birak()`).

- [x] Test yaz: boş alanda “Sesle ekle”, ilk harfte “Kaydet”; `SesDurumu.yok` iken kapalı Kaydet
- [x] Test yaz: basınca klavye kapanır, “Dinliyorum” görünür; sözler alana, “Yarın 20:00” çipi yerine gelir; bitince Kaydet ve “Yeniden söyle”
- [x] Test yaz: hiçbir yol kendiliğinden kaydetmez; Kaydet’ten sonra alan boş, klavye kapalı, mikrofon geri gelir
- [x] Test yaz: “Yeniden söyle” metni siler, elle seçilen liste, zaman, etiket ve öncelik kalır; metin elle değişince düğme kalkar
- [x] Test yaz: sesle gelen metnin sonundaki nokta atılır, yazılanınki kalır
- [x] Test yaz: yarım kalan metin varken `sesle: true` dinlemez, “Yarım kalan görevin duruyor.” yazar
- [x] Test yaz: duyulmadı, izin kapalı, paket yok, iniyor, inmedi ve hata metinleri; klavyenin açıldığı ve kapalı kaldığı hâller tasarımdaki gibi
- [x] Test yaz: “Özellikle denenecek durumlar”ın beşi
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/yazma test/features/ses`
- [x] Golden: yedi ekran, açık ve koyu; dinleme ve mesaj 2 kat yazıda. Hareketi azalt açıksa ses çizgileri durur
- [x] Commit: `feat(yazma): sesle ekleme`

## Görev 5: Hızlı yollar

**Sonuç:** “Sesle ekle” simge menüsünde, orta boy widget’ta ve Siri’de; hepsi dinleyerek açar.

**Kullandığı:** `yazmaAlaniAc(sesle: true)`. **Verdiği:** yeni dış istek `"sesle"`; widget özetinde `ses` alanı (`true` ise mikrofon çizilir).

- [x] Test yaz: `"sesle"` isteği kapalıyken ve açıkken dinleyerek açar, bir kez karşılanır; taslak varsa dinlemez; `SesDurumu.yok` iken klavyeyle açar
- [x] Test yaz: özette `ses`; alanı olmayan eski özet mikrofonsuz çizilir (Dart, Kotlin, Swift)
- [x] Android: ikinci kısayol, orta boyda mikrofon. `kisayolKur` bugün kısayol varsa hiçbir şey yapmıyor; 0.7’den gelen telefonda da ikincisi eklenir
- [x] iPhone: simge menüsünde “Görev ekle” `Info.plist`’te kalır, “Sesle ekle” çalışırken eklenir; orta boyda mikrofon, `SesleEkle` niyeti: “Mim’de sesle ekle”
- [x] `fvm flutter test test/features/hizli_erisim`, `cd android && ./gradlew :app:testDebugUnitTest`, `swift test --package-path ios/Ozet`
- [x] Commit: `feat(hizli-erisim): sesle ekle`

## Görev 6: İlk ekran ve widget ipucu

**Sonuç:** Tuvaldeki BugunIlk, YazOrnek ve BugunIpucu.

**Verdiği:** `BosDurum(ornekler, dip)`, `IpucuKutusu(baslik, metin, dugme, onBas, onKapat)`, `GorevDeposu.yazilanSayisi()` (silinen ve biten dahil, seri bir sayılır), `HizliErisim.widgetVar()`, `HizliErisim.widgetEkle()`, `Ayar.widgetIpucuKapandi`.

- [x] Test yaz: üç örnek ve o ana göre altlarındaki zaman; “2 saat sonra çamaşırı as” 23:00’te “Yarın 01:00” der
- [x] Test yaz: örneğe dokununca cümle işaretli gelir, görev eklenmez; taslak varken üstüne yazılmaz; ilk görevden sonra örnek yok
- [x] Test yaz: mikrofon yokken metin “Zamanını da yazarsan vakti gelince üç kez hatırlatır.”
- [x] Test yaz: ipucu 4 görevde yok, 5’te var; widget varken, Bugün boşken ve hatırlatma veya yedek uyarısı varken yok; çarpıdan sonra gelmez; yedeğe girmez
- [x] Test yaz: “Widget ekle” Android’de `widgetEkle()` çağırır; eklenmediyse ve iPhone’da yol metni görünür
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/bugun test/features/yedek`
- [x] Golden: BugunIlk (2 kat yazıda da) ve BugunIpucu, açık ve koyu
- [x] Commit: `feat(bugun): örnek cümleler ve widget ipucu`

## Görev 7: Deneme ve kapanış

- [x] `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test`, Kotlin ve Swift testleri
- [x] Bütün dal bağımsız bir gözle incelenir, bulgular düzeltilir
- [x] Android emülatörü ve iPhone simülatörü: 0.7’nin üstüne kurulum, dinleme dışındaki her yol
- [x] Tuvalle karşılaştır, farkları `dilim-08-tasarim-karsilastirma.md` içine yaz
- [x] claude.ai’deki uygulama tasarımları ve Mobil Sistem depodakiyle eşitlenir
- [x] `AGENTS.md`, `README.md`, ekran listesi; sürüm 0.8.0
- [x] Redmi Note 15, 0.8.0, ilk on cümle (26 Aralık 2026): saatli yedi cümlenin yedisinde saat doğru, tarihler doğru. İki adda kusur: “çamaşır as” (söylenen “çamaşırı as”) ve “9'a çrek kala çıkış”; ikincisi için kural eklendi, telefonda yinelenecek
- [x] Redmi'de ikinci tur (26 Aralık 2026): “dokuza çeyrek kala” 08:45'e kuruldu. “Her salı sabahı” ve “her cuma akşamı” derken “sabahı” ve “akşamı” adda kaldı; kural eklendi
- [x] Redmi'de üçüncü tur (26 Aralık 2026): “her cuma akşamı” 19:00, “her salı sabahı onda” 10:00, “cumartesi gecesi on birde” 23:00; üçünün de adı düzgün
- [x] Redmi'de dört kısa deneme (26 Aralık 2026, ürün sahibi): hiç konuşmamak, titreşimi beklemeden konuşmak, dinlerken arama, simgeden “Sesle ekle” ile 8 saniye; hepsi yolunda
- [x] iPhone 16 Plus, 0.8.0 (26 Aralık 2026, ürün sahibi): akşam sekiz, çeyrek kala, cuma akşamı, on dört kırk beş, uçak modu, cümle ortasında duraklama, hiç konuşmamak, Siri ile “Sesle ekle”, dikte kapalı; hepsi yolunda
- [x] Sana göster; onayınla dilim kapanır: 27 Aralık 2026’da ürün sahibi kapattı

Kapanırken denenmemiş olanlar. Dilimi bekletmez, günlük kullanımda bakılır; biri sorun çıkarırsa ayrı düzeltme olur:

- [ ] Redmi'de uçak modunda birkaç cümle (iPhone'da denendi)
- [ ] iPhone'da dinlerken arama ve simgeden “Sesle ekle”
- [ ] İki telefonda mikrofon izni kapalıyken; Android'de Türkçe paketi yokken indirme
- [ ] Gerçek telefonda TalkBack ve VoiceOver, koyu tema, 2 kat yazı
- [ ] 20 cümlenin sayımı: ilk 10 cümlenin saatleri doğru, ikisinin adı kusurluydu; kalanı sayılmadı
- [x] GitHub denetimi: gizli depoların aylık hakkı bittiği için başlamamıştı; depo açılınca 27 Aralık 2026’da ana dalda geçti
