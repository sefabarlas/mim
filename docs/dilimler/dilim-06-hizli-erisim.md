# Yapım planı: Dilim 6, Hızlı erişim

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda aklına geleni yazmak için Mim’i bulup açman gerekmez: ana ekrandan, Hızlı Ayarlar’dan, kilit ekranından, simgeden veya Siri’den tek dokunuşla yazma alanı klavyesiyle gelir. Widget bugünün ilk işlerini de gösterir.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Yakalama, Kararlar), [ekran görüntüleri](../../design/ekranlar/README.md) (HizliAndroid, HizliIphone) ve [HomeWidget kılavuzu](../../design/sistem/mobil/components/HomeWidget/README.md).

**Mimari:** Widget’ın ne göstereceğine Dart karar verir. Görevlerden, şimdiden başlayıp 14 gün ileriye giden kareler çıkarır: her kare bir andan sonra görünecek metinlerdir. Yerel taraf veritabanını açmaz; özeti okur ve anı gelen kareyi çizer. Sıralama Bugün ekranınınkiyle aynı işlevden gelir.

```
görev, ayar veya bildirim düğmesi
  → Dart özeti yazar (widget/ozet.json)
  → Android: dosyayı izleyen uygulama widget’ı çizer, sıradaki kareye alarm kurar
  → iPhone: App Group’a yazılır, WidgetKit bütün kareleri birden alır
```

**Teknolojiler:** Yeni Flutter paketi yok. Android Kotlin ve RemoteViews, iPhone Swift, WidgetKit ve App Intents.

## Belgelerden doğrulananlar

| Konu | Sonuç |
| --- | --- |
| Android kilit ekranı widget’ı | Ana ekran widget’ının aynısıdır; Android 16’dan sonraki ilk ara sürümle ve tablette gelir, telefonun üreticisi açar. Etkinlik açmak kilidi açtırır |
| Bildirim düğmesinin arka plan motoru (Android) | Paket kendi motorunu kurar; bizim kanalımız orada yoktur. Bu yüzden özet dosyadır, kanal değil |
| `home_widget` paketi | Kılavuz öneriyordu. Glance ve WorkManager’ı da getirir, bize gereken bir dosya ve bir çağrıdır; alınmadı |
| Sabit (static) simge kısayolu | Açık uygulamayı kapatıp yeniden açar, yazılan taslak kaybolur. Kısayol çalışırken (dynamic) kurulur |
| Widget’ta yazı tipi (Android) | RemoteViews uygulamanın yazı tipini yüklemez; telefonunki kullanılır |

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- Şema 4’te kalır.
- Hiçbir yol görevi arka planda kaydetmez; widget görev tamamlamaz.
- Görev adları yalnız uygulamanın kendi alanında veya App Group’ta durur, günlüğe yazılmaz. Özet telefonun yedeğine girmez: görevlerden yeniden çıkar.
- Yerel taraftaki renkler temayla aynıdır; testi vardır.
- Özet yoksa, okunamıyorsa veya süresi geçtiyse widget çökmez; “Aklında ne var?” ve ekleme düğmesi kalır.

## Özellikle denenecek durumlar

1. **Uygulama kapalıyken bildirimden “Tamamla”:** iş widget’tan da kalkar (Görev 1, 3).
2. **Gece yarısı:** dünkü iş “Dün” olur, bugünün işleri gelir; Mim açılmaz (Görev 1, 3).
3. **Son uygulamalardan dönmek:** widget’la açılmış Mim’e oradan dönünce yazma alanı kendiliğinden bir daha açılmaz (Görev 3).
4. **Yarım kalan yazı:** Mim açıkken kısayola basınca taslak durur (Görev 2, 3).
5. **App Group kaydı yokken iPhone:** uygulama çalışır, widget boş hâlini gösterir (Görev 4).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/hizli_erisim/domain/widget_ozeti.dart` | Kareler; saf Dart |
| `lib/features/hizli_erisim/data/` | Özeti yazan ve telefonun açma isteklerini getiren |
| `lib/app/disaridan_ac.dart` | Bildirimin ve hızlı erişimin ortak açma yolu |
| `android/…/kotlin/com/sefabarlas/mim/` | Widget, kutucuk, kısayol |
| `ios/MimWidget/` | Widget uzantısı |
| `ios/Ozet/` | Özeti çözen Swift; Mac’te simülatörsüz test edilir |
| `ios/Runner/HizliErisim.swift` | Kısayol, widget ve Siri’den gelen istek |

## Görev 1: Widget özeti

**Sonuç:** Verilen görevler ve saatle widget’ın 14 gün boyunca ne göstereceği bellidir; her değişiklikte telefona yazılır.

- [x] Test yaz: sıra ve zamanlar Bugün ekranıyla aynı; “5 iş, 1 geciken”; saatsiz işte zaman yok; iş yoksa “Bugün için iş yok”
- [x] Test yaz: saat gelince, bir saat geçince ve gün dönünce yeni kare; aynı görünen kare yinelenmez; 14 gün sonrası yok
- [x] Test yaz: tekrarlayan işin sonraki zamanı; yanıt bekleyen iş başta
- [x] Test yaz: adı gizle ayarı özete yazılır
- [x] Test yaz: görev ve ayar değişince, bildirim düğmesinden ve telefon yeniden başlayınca yazılır; içerik aynıysa yazılmaz; yazılamaması hatırlatmayı durdurmaz
- [x] Commit: Görev 2 ile birlikte

## Görev 2: Dışarıdan açmak

**Sonuç:** Telefondan gelen “yaz”, “görev” ve “bugün” isteği uygulama kapalıyken de açıkken de doğru yeri açar.

- [x] Test yaz: yaz isteği yazma alanını klavyesiyle açar; başka ekranda ve sayfa açıkken de; taslak durur
- [x] Test yaz: görev isteği görevi açar, silinmişse Bugün’ü
- [x] Test yaz: istek bir kez karşılanır
- [x] Commit: `feat(hizli-erisim): widget özeti ve dışarıdan açma`

## Görev 3: Android

**Sonuç:** Tuvaldeki HizliAndroid ve destekleyen telefonda kilit ekranı.

- [x] Test yaz (Kotlin): özetten anın karesi ve sonraki an; bozuk veya eski özet boş hâl verir; boya göre satır sayısı
- [x] Test yaz: renkler temayla aynı, bildirim dosyasındaki girişler, özet yedeğe girmez
- [x] Widget: orta ve küçük boy, açık ve koyu, görev, ekleme düğmesi, kilit ekranında ad gizleme
- [x] Hızlı Ayarlar kutucuğu ve simge kısayolu
- [x] Klavye soğuk ve sıcak açılışta gelir
- [x] Commit: `feat(hizli-erisim): Android widget’ı, kutucuk ve simge kısayolu`

## Görev 4: iPhone

**Sonuç:** Tuvaldeki HizliIphone; imzasız derlenir.

- [x] Test yaz (Swift, simülatörsüz): özetten kareler; bozuk ve eski özet boş hâl; açılacak yerin adresi
- [x] Test yaz: renkler temayla aynı, uzantı ve uygulama aynı App Group’ta, sürüm numaraları aynı kaynaktan
- [x] Ana ekran (küçük, orta) ve kilit ekranı (yuvarlak, dikdörtgen) widget’ları
- [x] Simge kısayolu; Kısayollar ve Siri’de “Mim’de görev ekle”
- [x] `docs/kurulum.md`: Apple’da yapılacaklar
- [x] Commit: `feat(hizli-erisim): iPhone widget’ı, simge kısayolu ve Siri`

## Görev 5: Deneme ve kapanış

- [x] Android emülatörü: bütün yollar soğuk ve sıcak, süreleri; gün dönümü, yeniden başlatma, bildirimden tamamlama; 0.5.0 üstüne kurulum, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [x] Tuvalle karşılaştır, farkları `dilim-06-tasarim-karsilastirma.md` içine yaz
- [x] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.6.0
- [ ] Redmi Note 15: aşağıdaki listenin 1–4. adımları sorunsuz, widget’tan yazmak 5 saniyeyi geçmedi (25 Aralık 2026, 0.7.0); 5., 8. ve 10. adımlar sorunsuz (25 Aralık 2026, 0.7.1); tamamlanan işin widget’tan kalkması (6), ertesi sabah (7) ve kilit ekranı (9) kaldı
- [ ] iPhone: ana ekran widget’ı, artıyla 5 saniyede yazma, simge kısayolu, Siri, kilit ekranı widget’ları ve orada ad gizleme sorunsuz (25 Aralık 2026, 0.7.0); küçük boy (5), tamamlanan işin widget’tan kalkması (10), ertesi sabah (11) ve renkli ana ekran (12) kaldı
- [ ] Sana göster; onayınla dilim kapanır

### Android emülatöründe görülen

Pixel 9 Pro emülatörü, Android 16, sürüm derlemesi. Ekran klavyesi bu kez alta yapışıktı.

Dokunuştan klavyenin görünmesine kadar geçen süre. Soğuk, Mim’in süreci kapalıyken demektir:

| Yol | Soğuk | Sıcak |
| --- | --- | --- |
| Widget’taki artı | 0,83-0,94 sn (4 ölçüm) | 0,37-0,53 sn (3 ölçüm) |
| Hızlı Ayarlar kutucuğu | 1,27 sn (1 ölçüm) | 0,79-0,83 sn (2 ölçüm) |
| Simge kısayolu | 0,77 sn (1 ölçüm) | 0,31 sn (1 ölçüm) |

Beş saniyenin en az üç buçuğu yazmaya kalıyor. Emülatör bilgisayarın hızındadır; Redmi’de yeniden ölçülmeli.

- 0.5.0’daki görev güncellemeden sonra durdu. Mim hiç açılmadan konan widget onu gösterdi.
- Yarım kalan yazı, widget’tan yeniden gelince durdu ve kaydedildi.
- Satıra dokununca görev, başlığa dokununca Bugün açıldı. Son uygulamalardan dönünce yazma alanı kendiliğinden açılmadı.
- Mim kapalıyken bildirimden Tamamla’ya basınca iş widget’tan kalktı.
- Mim kapalıyken 18:30 işi 19:30’da “geciken” oldu, gece yarısı “Dün” yazdı. Yeniden başlatınca widget doğru kaldı.
- Orta ve küçük boy, koyu tema, 2 kat yazı, uçak modu ve geri tuşu sorunsuz. Günlükte görev adı geçmedi.

Denemede bulunan ve düzeltilen: 2 kat yazıda adlar alt alta başlamıyordu ve yazı boyutu değişince widget yeniden çizilmiyordu (`widget_is.xml`, `MimUygulamasi.kt`). iPhone widget’ı Mac’te çizilince orta boyda üçüncü işin sığmadığı görüldü (`Gorunumler.swift`). Üçünün de testi yok, yalnız gözle bakıldı.

Denenmeyen: kilit ekranı widget’ı ve orada ad gizleme (emülatörde yok), kilitli ekranda kutucuk (emülatörde kilit açık değildi), tam alarm izni kapalıyken yenilenme, Android 16’dan eski sürümler.

### Redmi Note 15’te denenecekler

1. 0.6.0’ı eskisinin üstüne kur. Eski görevler, saatleri ve tekrarları durmalı.
2. Ana ekrana uzun bas, Widget’lar’dan Mim’i ekle. Bugünün işleri Bugün ekranındaki sırayla görünmeli.
3. Mim’i son uygulamalardan kaydırıp kapat. Artıya bas, “yarın 9 ekmek al” yaz, Kaydet’e bas; süreyi tut. Beş saniyeyi geçmemeli, klavye kendiliğinden gelmeli.
4. Aynısını Hızlı Ayarlar kutucuğuyla dene: perdeyi indir, kalemle düzenle, “Görev ekle”yi ekle. Bir de ekran kilitliyken bas; kilit açılınca yazma alanı gelmeli.
5. Mim simgesine uzun bas, “Görev ekle”ye bas.
6. Birkaç dakika sonrasına görev yaz, Mim’i kapat, bildirimden Tamamla’ya bas. İş widget’tan kalkmalı.
7. Ertesi sabah Mim’i açmadan widget’a bak. Dün kalan “Dün” yazmalı, bugünün işleri gelmeli. Gelmediyse Hatırlatma kontrolü’ndeki otomatik başlatma ve pil adımlarına bak.
8. Telefonu yeniden başlat; widget dolu gelmeli.
9. Telefon kilit ekranında widget’a izin veriyorsa ekle; Ayarlar’dan “Bildirimlerde adı gizle”yi aç. Orada “Görev adları gizli” yazmalı.
10. Widget’ı küçült, telefonu koyu temaya al, yazıyı büyüt.

### iPhone’da denenecekler

Kod imzasız derleniyor; özetin çözümü, zaman çizelgesi ve ad gizleme Mac’te test ediliyor. Hiçbir parçası iPhone’da veya simülatörde çalışırken görülmedi. Önce [kurulum belgesindeki](../kurulum.md#bir-kez-widget-kaydı) widget kaydını yap ve önceki dilimlerin listelerini bitir.

1. TestFlight’tan eskisinin üstüne kur. Eski görevler durmalı.
2. Mim’i bir kez aç, sonra ana ekrana orta boy widget’ı ekle. İşler görünmeli; hep “Aklında ne var?” yazıyorsa App Group kaydı eksiktir.
3. Mim’i kapat, artıya bas; yazma alanı klavyesiyle gelmeli. Süreyi tut.
4. Bir işe dokun; görevi açılmalı. Başlığa dokun; Bugün açılmalı.
5. Küçük boyu ekle. Neresine dokunursan dokun yazma alanı açılır.
6. Kilit ekranına yuvarlağı ve dikdörtgeni ekle. Yuvarlak yazma alanını, dikdörtgen sıradaki işi açmalı.
7. “Bildirimlerde adı gizle”yi aç. Dikdörtgende ad yerine “Bugün” ve iş sayısı yazmalı.
8. Simgeye uzun bas, “Görev ekle”ye bas; Mim kapalıyken ve açıkken.
9. “Hey Siri, Mim’de görev ekle” de. Kısayollar uygulamasında da “Görev ekle” görünmeli.
10. Mim kapalıyken kilit ekranından Tamamla’ya bas; iş widget’tan kalkmalı.
11. Ertesi sabah Mim’i açmadan widget’a bak; dün kalan “Dün” yazmalı.
12. Koyu tema, renkli (tinted) ana ekran ve en büyük yazıda bak.

## Bu dilimde olmayan

- Widget’tan veya Siri’yle konuşarak görev kaydetmek. Siri yalnız yazma alanını açar.
- iPhone Denetim Merkezi düğmesi; tuvalde ve belgede yok.
- iPhone’da ana ekran widget’ı, kilitli telefonda sola kaydırınca açılan sayfada da görünür. “Bildirimlerde adı gizle” orayı kapsamaz; iPhone bunu Ayarlar › Face ID ve Parola’dan kapatır.
- iPhone’da Mim kapalıyken saat dilimi değişirse widget, Mim açılana kadar eski dilime göre kalır.
