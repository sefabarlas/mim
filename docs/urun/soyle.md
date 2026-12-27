# Dilim 8 tasarımı: Söyle

26 Ara 2026 · Durum: **yapıldı**, dilim 27 Aralık 2026’da kapandı. Yapım planı: [Dilim 8](../dilimler/dilim-08-soyle.md).

Bu belge, [ilk sürümün](ilk-surum.md) üstüne gelen davranışı anlatır. Burada yazmayan her şey ilk sürümdeki gibidir; ayrıldığı yerde bu belge geçerlidir.

## Amaç

Mim’in işi, aklına geleni birkaç saniyede dışarı almaktır. Elin doluyken veya yürürken yazmak birkaç saniye sürmez. Ürün sahibinin sözü: “benim işime en çok bu yarar”.

Yanında ilk ekran da düzelir: Mim’i ilk kez açan kişi (ilk olarak ürün sahibinin nişanlısı), anlatılmadan cümleyle yazabileceğini görür.

**Başarı:** telefonu eline alıp “yarın akşam sekizde annemi ara” demek ve Kaydet’e basmak 8 saniyeyi geçmez, saat doğru kurulur.

**Başarısızlık:** yanlış duyulan işin fark edilmeden kaydedilmesi, sesin internete gitmesi veya yazarak eklemenin yavaşlaması.

**Bu dilimde yok:** tek cümleden birden çok görev, sesle etiket, öncelik veya liste verme, sesle düzenleme ve tamamlama, Mim açılmadan kaydetme, ses kaydı saklama, Türkçe dışında dil.

## Sesle ekleme

Ekranlar: [design/ekranlar](../../design/ekranlar/README.md#sesle-ekleme).

1. **Başlar:** yazma alanı boşken Kaydet’in yerinde mikrofon durur. Basınca klavye kapanır ve alanda “Dinliyorum” yazar; mikrofon açılınca telefon kısaca titrer. 60 saniye de o an başlar, izin sorulurken işlemez. İlk harf yazılınca mikrofon Kaydet olur; yazarak ekleme değişmez.
2. **Dinler:** sözler geldikçe alana yazılır. Yazarken olduğu gibi tarih ve saat işaretlenir, çipi çıkar.
3. **Biter:** konuştuktan sonra 2 saniye susunca, Dinlemeyi bitir’e basınca veya 60 saniye dolunca. Telefon yine titrer. Hiç söz gelmezse 8 saniyede biter. Bu süreler iPhone içindir; Android’de telefonun kendi süresi geçerlidir, denemede ölçülür.
4. **Kaydedersin:** hiçbir şey kendiliğinden kaydedilmez. Klavye kapalı kalır, Kaydet’e basınca alan boşalır ve mikrofon geri gelir; sıradaki iş için yeniden basarsın.

Düzeltmek için metne dokununca klavye açılır. Sağ üstteki **Yeniden söyle** metni siler ve baştan dinler; elle seçtiğin liste, zaman, etiket ve öncelik kalır. Metin elle değişince bu düğme kalkar. Çipler ve simgeler bilinen işlerini yapar.

Dinlerken arama gelir, Mim arka plana gider veya alan aşağı kaydırılırsa dinleme durur. İlk ikisinde o ana kadar gelen sözler alanda kalır; kaydırınca alan bugünkü gibi kapanır.

**Yarım kalan metin silinmez.** “Sesle ekle” veya ilk ekrandaki bir örnek, içinde yarım kalmış metin olan alanı açarsa dinlemez ve üstüne yazmaz: metin durur, klavye açılır, altında “Yarım kalan görevin duruyor.” yazar.

### Dinlenemeyen durumlar

| Durum | Ne olur |
| --- | --- |
| Söz gelmedi veya anlaşılmadı | “Bir şey duyulmadı. Yeniden söyle ya da yaz.” |
| Mikrofona ilk basış | Telefon izin sorar. Android bir, iPhone iki izin ister (mikrofon ve konuşma tanıma). iPhone’un penceresinde Apple’ın değiştirilemeyen “konuşma verileri Apple’a gönderilir” cümlesi de yazar; Mim yalnız cihazda tanıtır, ses gönderilmez |
| İzin kapalı | “Sesle eklemek için mikrofon izni gerekir.” ve **Ayarları aç**; klavye açılır |
| Android’de Türkçe paketi inmemiş | “Telefonunda Türkçe ses paketi yok. Bir kez indirince internetsiz çalışır.” ve **Paketi indir**; klavye açılır. İndirmeyi telefon yapar, Mim internete bağlanmaz |
| Paket iniyor | Aynı yerde “Türkçe ses paketi iniyor. Bu sırada yazarak ekleyebilirsin.” Bitince yazı kalkar. Bunu bildirmeyen telefonda (Android 13) mikrofona her basışta yeniden bakılır |
| Paket inmedi | “Paket inmedi.” ve **Yeniden dene** |
| Mikrofon başka uygulamada veya tanıma hata verdi | “Şu an dinlenemiyor. Yazarak ekleyebilirsin.”; klavye açılır |
| Telefon Türkçeyi cihazında hiç tanıyamıyor | Mikrofon, widget’ta ve simge menüsünde de görünmez; bugünkü hâl. Siri’deki “sesle ekle” gizlenemez, yazma alanını klavyeyle açar |

### Ses nereye gider

Ses telefonda yazıya çevrilir, internete gönderilmez ve saklanmaz. Cihaz içi tanıma yoksa internetli tanımaya **geçilmez**. Tanınan metin günlüğe yazılmaz.

### Hızlı yollar

“Sesle ekle” yazma alanını dinleyerek açar:

- **Android ve iPhone:** simgeye uzun basınca “Görev ekle”nin altında; orta boy ana ekran widget’ında artının solunda.
- **iPhone:** Kısayollar’da ve Siri’de “Mim’de sesle ekle”. iPhone’un Eylem düğmesine de Kısayollar’dan bağlanabilir.

Küçük widget, kilit ekranı widget’ı ve Hızlı Ayarlar kutucuğu değişmez.

## Söylenen sayılar

Bugün “yarın akşam sekizde annemi ara” 20:00 yerine 19:00’a kurulur, “sekizde” adda kalır. Kural: **yazıyla söylenen sayı, rakamla yazılanla aynı sonucu verir;** kesirler, “onda” ve “birde” aşağıdaki gibi ayrılır. Yazarken de geçerlidir.

Örnekler 24 Aralık 2026 Perşembe, saat 20:00’de söylenmiş gibi okunmalı.

| Söylenen | Görev | Zaman |
| --- | --- | --- |
| yarın akşam sekizde annemi ara | annemi ara | 25 Aralık Cuma 20:00 |
| yarın üçte Ayşe’yi ara | Ayşe’yi ara | 25 Aralık Cuma 15:00 |
| yarın on beşte kargo | kargo | 25 Aralık Cuma 15:00 |
| yarın dokuz buçukta dişçi | dişçi | 25 Aralık Cuma 09:30 |
| yarın saat on bir toplantı | toplantı | 25 Aralık Cuma 11:00 |
| yarın dokuza çeyrek kala çıkış | çıkış | 25 Aralık Cuma 08:45 |
| yarın sekizi yirmi geçe servis | servis | 25 Aralık Cuma 08:20 |
| yarın yediye çeyrek kala uyan | uyan | 25 Aralık Cuma 06:45 |
| yarın on dört otuzda toplantı | toplantı | 25 Aralık Cuma 14:30 |
| yarın saat sekiz otuz ilaç | ilaç | 25 Aralık Cuma 08:30 |
| yarın beşte bir arkadaşımla buluş | bir arkadaşımla buluş | 25 Aralık Cuma 17:00 |
| üç gün sonra kargoyu sor | kargoyu sor | 27 Aralık Pazar, saatsiz |
| on beş ocak vergi | vergi | 15 Ocak Cuma, saatsiz |
| ayın beşinde aidat | aidat | 5 Ocak Salı, saatsiz |
| her ayın birinde kira | kira | 1 Ocak Cuma, her ay |
| beşte bir indirim | beşte bir indirim | Tarihsiz |
| anahtar onda kaldı | anahtar onda kaldı | Tarihsiz |
| iki ekmek al | iki ekmek al | Tarihsiz |

- Saat için ek (“sekizde”, “buçukta”) veya “saat” sözcüğü gerekir; yalın sayı saat değildir.
- Önünde gün, gün bölümü veya “saat” yoksa ve ardından bir sayı sözcüğü geliyorsa kesirdir, saat sayılmaz: “beşte bir indirim”. “Yarın beşte bir arkadaşımla” saattir.
- **“Onda” ve “birde”** başka anlama da gelir. Yalnız hemen önünde “saat”, gün veya gün bölümü varsa saat sayılır: “yarın onda dişçi” 10:00 olur.
- **Çeyrek, kala ve geçe** yenidir; rakamla yazılanı da anlaşılır (“9’a çeyrek kala”, “8’i 20 geçe”). Sabah mı öğleden sonra mı olduğuna söylenen saat karar verir: yediye çeyrek kala 06:45, üçe çeyrek kala 14:45.
- **Saat ve dakika** art arda söylenebilir: “sekiz otuzda”, “saat sekiz otuz”, “saat 8 30”, “on dört sıfır beşte”. Dakika 10’dan küçükse “sıfır” ister; “dokuz beşte” saat sayılmaz. Ardından sayılan bir şey veya ay adı gelirse sayı dakika değildir: “saat 9 20 kişi” 09:00, “saat 10 15 ocak” 15 Ocak 10:00.
- **“Bir”**, yalnız saat olduğu belliyse sayıdır: “saat bir”, “bir buçukta”.
- **Günün adından sonra “akşamı” da “akşam”dır:** “cuma akşamı”, “her salı sabahı 10'da”, “5 ocak akşamı”; yazınca da geçerlidir. Gün adı yoksa (“akşamı planla”) adda kalır.
- **Saat gün bölümünden sonra da gelebilir:** “yarın akşam annemi sekizde ara” 20:00 olur.
- Telefon sayıyı kendisi rakama çevirirse (“10’da”) rakamın bugünkü kuralı geçer; “anahtar 10’da kaldı” o zaman saat sanılır. Sesle gelen “5’te 1” ise kesirdir.
- **Redmi “kala”yı yanlış yazıyor** (“dokuza çeyrek kala” → “9.45”, 26 Aralık 2026 denemesi). Sesle gelen noktalı ve eksiz saat, günün yanında ve dakikası 30’a kadarsa alınır (“yarın 8.15 servis”). Yarımdan sonrası saat sayılmaz, adda kalır: yanlış saate kurmaktansa saatsiz kalır. Bazen “9'a çrek kala” yazıyor; “kala” ve “geçe” önünde harfi düşmüş “çeyrek” de tanınır (08:45).
- Cümle sesle geldiyse sondaki nokta atılır. Yazılanda olduğu gibi kalır.
- Mevcut bütün örnek cümleler aynı sonucu vermeyi sürdürür.

## İlk ekran

Hiç görev yokken Bugün’de üç örnek cümle durur; altlarında ne anlaşıldığı yazar. Örneğe dokununca cümle işaretli hâliyle yazma alanına gelir, kaydedilmez. İlk görev kaydedilince örnekler bir daha görünmez.

- Örneklerin altındaki zaman o ana göre çözücüyle hesaplanır, elle yazılmaz.
- “Yaz ya da söyle” cümlesi mikrofonu olmayan telefonda bugünkü metniyle kalır: “Zamanını da yazarsan vakti gelince üç kez hatırlatır.”
- En altta “Hesap gerekmez, görevlerin bu telefonda durur.” yazar.

## Widget ipucu

Bugün listesinin sonunda, bir kez: “Mim’i ana ekrana koy”. İşlerin önüne geçmez, safran değildir.

- **Çıkar:** o telefonda en az beş görev yazılmış, ana ekranda Mim widget’ı yok, Bugün’de iş var ve üstte uyarı yoksa.
- **Kalkar:** çarpıya basınca veya widget eklenince; bir daha gelmez. Yedeğe girmez.
- **Android:** Widget ekle telefonun kendi ekleme penceresini açar. Pencere desteklenmiyorsa veya basıldığı hâlde widget eklenmediyse ipucu, iPhone’daki gibi yolu metinle söyler. Redmi’de denenir.
- **iPhone:** uygulama widget ekleyemez. Düğme yerine metin yolu söyler: “Ana ekranda boş yere uzun bas, Düzenle’den Mim widget’ını ekle.”

## Yollar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| Yalnız klavyenin mikrofonu | Bugün de çalışır, kod istemez | İki dokunuş uzak; widget’tan başlamaz; ses internete gidebilir, Mim bilemez |
| **Mim’in mikrofonu, telefonun cihaz içi tanıması (seçildi)** | Tek dokunuş, internetsiz, uygulama büyümez | Türkçe desteği telefona bağlı; önce denenmeli |
| Uygulamaya gömülü tanıma modeli | Her telefonda aynı | Uygulama çok büyür, eski telefonda yavaş |

Yol ürün sahibine sunuldu ve 26 Aralık 2026’da onaylandı.

## Teknik kararlar

- **İlk iş telefon denemesi:** Redmi Note 15’te ve iPhone’da cihaz içi Türkçe tanıma küçük, atılacak bir uygulamayla denenir: çalışıyor mu, sayıları nasıl yazıyor, uçak modunda çalışıyor mu, ne kadar susunca bitiyor. **İkisinden birinde çalışmazsa durulur ve ürün sahibine sorulur;** söylenen sayılar ve ilk ekran yine yapılır.
- **iPhone’da Türkçe dikte dosyası:** yokken tanıma “desteklenmiyor” görünebilir. Denemede böyle çıkarsa mikrofon gizlenmez, dosyanın nasıl indirileceği söylenir; metni onaya gelir.
- **Android:** `SpeechRecognizer.createOnDeviceSpeechRecognizer`, Türkçe paketinin denetimi ve indirilmesi `checkRecognitionSupport` ve `triggerModelDownload` ile. İkincisi Android 13 ister, bu yüzden Android 10, 11 ve 12’de mikrofon görünmez. `RECORD_AUDIO` izni eklenir, `INTERNET` eklenmez.
- **iPhone:** `SFSpeechRecognizer(tr-TR)`, `requiresOnDeviceRecognition = true`. `supportsOnDeviceRecognition` yanlışsa mikrofon görünmez. Susma süresi Swift’te ölçülür. Simge menüsünde “Görev ekle” `Info.plist`’ten gelir, “Sesle ekle” çalışırken eklenir ki gerektiğinde gizlenebilsin.
- **Paket yerine kendi kodumuz:** hızlı erişimdeki gibi küçük bir Kotlin ve Swift parçası. İnternetli tanımaya hiç geçmemesi ve paketin indirilmesi bizim elimizde olmalı.
- **Çözücü ortak kalır:** ses yalnız metin üretir; ayrı bir çözme yolu yoktur.

## Kabul ölçütleri

Boş kutular kapanışta denenmemişti; listesi [planın sonunda](../dilimler/dilim-08-soyle.md#görev-7-deneme-ve-kapanış).

- [ ] Redmi’de ve iPhone’da, uçak modunda, sesle görev eklenir
- [x] Simgeden “Sesle ekle” ile Kaydet’e kadar 8 saniye yeter (Redmi)
- [ ] Ürün sahibinin söylediği 20 cümlenin en az 18’inde ad düzeltmesiz, saatlilerin hepsinde saat doğru
- [x] Tablodaki söylenen sayılar ve eski bütün örnek cümleler testten geçer
- [ ] İzin kapalıyken, paket yokken ve hiç konuşulmadığında yazma alanı yazarak çalışır
- [x] Mim’in internet izni yine yoktur, günlükte söylenen metin geçmez (Redmi)
- [ ] Yeni ekranlar koyu temada, 2 kat yazıda ve ekran okuyucuyla kullanılabilir

## Yapana kalan

Ses düzeyi çizgilerinin hareketi (hareketi azalt açıksa durur), titreşimin biçimi, kod yapısı ve test düzeni.

## Sonrası

Dilim 9, Birlikte: nişanlıyla ortak liste, kimin yapacağı ve “Aldım” yanıtı. Uygulama içi sohbet yoktur. Tasarımı: [birlikte.md](birlikte.md).
