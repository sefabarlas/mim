# İlk sürüm tasarımı

24 Ara 2026 · @Sefa Barlas

## Amaç

Görevler akılda tutuluyor ve unutuluyor. İlk sürüm iki iş yapar: akla geleni birkaç saniyede dışarı alır, zamanı gelince de sen ilgilenene kadar hatırlatır.

Bu yüzden yakalama ve hatırlatma öndedir. Alt görev, etiket ve öncelik de vardır, ama görev yazarken hiçbiri zorunlu değildir. Eski bir listen olmadığı için içe aktarma da gerekmez.

**Başarı:** 14 gün üst üste kullanım, sıfır kaçan hatırlatma ve akşam sorusuna “aklımda bir şey kalmadı” diyebilmek.

**Başarısızlık:** özellikleri çok ama görev yazması uzun süren bir uygulama. Hiçbir özellik tek satırlık yazmayı uzatmamalı.

## Ekranlar

*Diagram: Yaz, gör, unutma: üç ana an (ekran taslağı · yerleşim için, görsel tasarım değil)*

Yeni görev · yarın 15’te Ayşe’yi ara · Yarın, 25 Ara · 15:00 · Liste · Etiket · Öncelik · Kaydet · Klavye açık gelir\
Bugün · 25 Aralık Cuma · Geciken · Çamaşırı as · dün 22:00 · Bugün · İlacı iç · 09:00, her gün · Ayşe’yi ara · 15:00 · Rapor gönder · #iş, yüksek · Market · alt görev 2/5 · Bugün · Gelen · Yaklaşan · Listeler\
15:00 · 25 Aralık Cuma · Ayşe’yi ara · Şimdi, 15:00 · Tamamla · 1 saat · Yarın · Yanıt yoksa 15:10’da · ve 16:00’da yine gelir\
1\. Yaz · Tarih cümleden anlaşılır · 2. Gör · Geciken hep en üstte · 3. Unutma · Kilit ekranından yönetilir

Uygulama Bugün ekranıyla açılır. Dört sekme vardır:

- **Bugün:** en üstte şimdi yapılacak tek iş, büyük bir blokta. Altında gecikenler, ardından bugünün görevleri. Saatliler saat sırasında, saatsizler altta ve öncelik sırasında.
- **Gelen kutusu:** ne tarihi ne de listesi olan görevler.
- **Yaklaşan:** yarından başlayarak gün gün görevler.
- **Listeler:** kendi açtığın listeler, etiketler, arama, tamamlananlar, çöp kutusu ve ayarlar. Arama görev adına, nota ve alt görevlere bakar; Türkçe işaretsiz yazılan da bulur (“cop” ile “çöp”); etiket seçerken arama da böyledir. Listeye uzun basıp sürükleyince yeri değişir; yeni sıra liste seçerken de geçerlidir. Yeni liste sona eklenir.

Bloğa hangi iş gelir: önce hatırlatması yanıt bekleyen, sonra en eski geciken, sonra günün ilk saatli işi, sonra ilk saatsiz iş. Bloktaki düğmeler bildirimle aynıdır: Tamamla, 1 saat, Yarın.

Göreve dokununca ad, not, zaman, tekrar, liste, öncelik, etiketler ve alt görevler düzenlenir.

### Alt görev, etiket ve öncelik

- **Alt görev:** tek düzeydir; adı ve tamamlandı bilgisi vardır, kendi tarihi yoktur. Listede “2/5” gibi ilerleme görünür.
- **Ana görev tamamlanınca** açık alt görevler de tamamlanır; “Geri al” hepsini eski hâline döndürür. Bütün alt görevler bitince ana görev kendiliğinden tamamlanmaz.
- **Etiket:** bir görevde birden çok olabilir. Etikete dokununca o etiketli görevler açılır.
- **Öncelik:** yok, düşük, orta, yüksek. Saatsiz görevlerin sırasını belirler, hatırlatma sayısını değiştirmez.
- **Tekrarlayan görevde** liste, etiket ve öncelik yeni sefere aynen, alt görevler işaretsiz olarak geçer.
- **Liste veya etiket silinince** görevler kalır; listesiz veya etiketsiz olur.
- **Tamamlanan iş yeniden açılabilir.** Tekrarlayan işte sıradaki sefere dokunulmadıysa o kalkar; dokunulduysa açılan iş tek seferlik olur ve seri sürer.

## Yakalama

Görev yazmak tek satırdır. Liste, tarih, etiket veya öncelik seçmek zorunlu değildir; tarihsiz görev Gelen kutusu’na düşer.

Uygulamadaki **+** düğmesi her sekmede aynı yerdedir. Uygulama kapalıyken yazma alanına ulaşma yolları:

| Yol | Android | iPhone |
| --- | --- | --- |
| Ana ekran | Widget | Widget |
| Kilit ekranı | Hızlı Ayarlar kutucuğu; telefon destekliyorsa widget | Widget |
| Kısayol | Simgeye uzun basınca “Görev ekle” | Simgeye uzun basınca, Kısayollar ve Siri’de “Görev ekle” |

Hepsi yazma alanını klavye açık olarak getirir. Kısayol görevi arka planda kaydetmez, çünkü hatırlatmanın kurulması için uygulamanın açılması gerekir.

### Türkçe cümle örnekleri

Örnekler 24 Aralık 2026 Perşembe, saat 20:00’de yazılmış gibi okunmalı.

| Yazılan | Görev | Zaman |
| --- | --- | --- |
| yarın 15’te Ayşe’yi ara | Ayşe’yi ara | 25 Aralık Cuma 15:00 |
| cuma elektrik faturası | elektrik faturası | 25 Aralık Cuma, saatsiz |
| haftaya cuma dişçi 10:30 | dişçi | 1 Ocak Cuma 10:30 |
| 2 saat sonra çamaşırı as | çamaşırı as | Bugün 22:00 |
| 15 dakika sonra fırını kapat | fırını kapat | Bugün 20:15 |
| yarım saat sonra Ayşe’yi ara | Ayşe’yi ara | Bugün 20:30 |
| bir buçuk saat sonra yemeğe bak | yemeğe bak | Bugün 21:30 |
| yarın akşam annemi ara | annemi ara | 25 Aralık Cuma 19:00 |
| her pazartesi 9’da haftalık plan | haftalık plan | 28 Aralık Pazartesi 09:00, her hafta |
| her ayın 1’inde kira | kira | 1 Ocak Cuma, her ay |
| yarın rapor gönder #iş !yüksek | rapor gönder; etiket iş, öncelik yüksek | 25 Aralık Cuma, saatsiz |
| 3 yumurta al | 3 yumurta al | Tarihsiz, Gelen kutusu |
| 15 dakika koş | 15 dakika koş | Tarihsiz, Gelen kutusu |
| yemekten 15 dakika sonra ilaç | yemekten 15 dakika sonra ilaç | Tarihsiz, Gelen kutusu |

### Çözme kuralları

- **Görünür:** tanınan sözcükler yazarken işaretlenir. İşarete dokununca tarih kalkar ve sözcükler görev adında kalır.
- **Sayı tek başına saat değildir:** saat sayılması için ek (“15’te”), iki nokta (“10:30”) veya “saat” sözcüğü gerekir.
- **1–6 arası saatler** öğleden sonradır: “3’te” 15:00 olur. “Sabah” veya “gece” yazılırsa o geçerlidir.
- **Geçmişte kalan saat:** “8’de” sabah 8 demektir; geçtiyse aynı günün 20:00’si, o da geçtiyse ertesi gün 08:00 seçilir.
- **Gün adı** bir sonraki o gündür. Bugün cumaysa “cuma” gelecek haftayı, “haftaya cuma” da gelecek takvim haftasının cumasını gösterir.
- **Şu andan sonrası:** “2 saat sonra”, “15 dakika sonra”, “15 dk sonra”, “yarım saat sonra”, “bir buçuk saat sonra” ve “1 saat 15 dakika sonra” o ana kurulur; gece yarısını aşarsa ertesi güne düşer. “Sonra” yazmıyorsa süre adda kalır. “Yemekten 15 dakika sonra” ve “ameliyattan 3 gün sonra” gibi başka bir şeye bağlı süre de adda kalır; o şeyin ne zaman olduğu bilinmez.
- **Gün bölümleri:** sabah 09:00, öğlen 12:30, akşam 19:00, gece 22:00. Ayarlardan değişir. “Cuma akşamı” da “cuma akşam” gibi anlaşılır.
- **Etiket ve öncelik:** “#iş” etiket ekler; “!düşük”, “!orta” ve “!yüksek” öncelik verir. Yeni etiket, görev kaydedilirken oluşur.
- **Anlaşılmayan ifade** olduğu gibi görev adında kalır; uygulama tahmin etmez.

## Hatırlatma

Tek bildirim kolayca kaydırılıp unutulur. Bu yüzden saatli görev, sen bir şey yapana kadar üç kez hatırlatır: zamanında, 10 dakika sonra ve 1 saat sonra. Ardından Bugün ekranında “Geciken” olarak kalır ve ertesi sabahın özetinde yer alır.

Bildirimde iki platformda da aynı üç düğme vardır: **Tamamla**, **1 saat**, **Yarın**. İlki görevi bitirir, diğerleri yeni bir zaman kurar; “Yarın” ertesi gün aynı saattir. Bildirimin kendisine dokununca görev açılır ve başka bir zaman seçilebilir. Bildirimi kaydırıp kapatmak hiçbir şey yapmış sayılmaz.

Ayarlar’daki “Bildirimlerde adı gizle” açıksa bildirimde görevin adı yerine “Bir hatırlatman var” yazar; telefon açıkken de böyledir. Kilit ekranı widget’ı da adı göstermez, ana ekran widget’ı gösterir.

### Günlük ritim

| Bildirim | Varsayılan zaman | İçerik |
| --- | --- | --- |
| Sabah özeti | Her gün 08:30 | O günün görevleri ve gecikenler |
| Akşam sorusu | Her gün 21:00 | “Aklında kalan bir şey var mı?” Dokununca yazma alanı açılır |
| Haftalık bakış | Pazar 19:00 | Bekleyen bütün tarihsiz görevler, listede olanlar da |

Saatsiz ama tarihli görev kendi bildirimini göndermez, o sabahın özetine girer. Üç bildirimin saati ayarlardan değişir, her biri kapatılabilir. Gösterecek görev yoksa sabah özeti ve haftalık bakış gönderilmez.

### Bildirim planlayıcısı

Hatırlatmaları telefona kuran tek bir planlayıcı vardır. Kuralları iki platformda aynıdır, yalnız kapasitesi değişir.

| Kullanım | Android | iPhone |
| --- | --- | --- |
| Sabah özeti, sonraki 7 gün | 7 | 7 |
| Akşam sorusu, haftalık bakış, “uygulamayı aç” uyarısı | 3 | 3 |
| Görev hatırlatmaları | 390 | 54 |
| **Toplam** | **400** | **64** |

iPhone’da [64 bekleyen bildirim](https://developer.apple.com/forums/thread/811171) kesin sınırdır. Android’deki 400, Samsung telefonlarda bildirilen [500 alarm sınırının](https://pub.dev/packages/flutter_local_notifications) altında kalmak için seçildi.

Görev hakları şu sırayla dağıtılır:

1. Sonraki 48 saatteki görevlerin ilk hatırlatması, ardından aynı görevlerin ikinci ve üçüncü hatırlatması; hep en yakından başlayarak
2. Daha uzaktaki görevlerin ilk hatırlatması
3. Yer kalırsa uzaktaki görevlerin ikinci ve üçüncü hatırlatması

Tekrarlayan görevin sonraki üç zamanı kurulur. Planlayıcı şu durumlarda her şeyi yeniden hesaplar: uygulama açılınca, görev değişince, bildirim düğmesine basılınca ve Android’de telefon yeniden başlayınca.

“Uygulamayı aç” uyarısı yalnız sığmayan hatırlatma varsa veya sabah özetinin 7 günü bitmek üzereyse, bunlardan erken olanından önce gelir.

### Hatırlatma kontrolü

İlk saatli görev kaydedilirken açılan kısa bir ekran gerekli izinleri nedenleriyle ister ve 1 dakika sonrasına bir deneme hatırlatması kurar.

| Ayar | Android | iPhone |
| --- | --- | --- |
| Bildirim izni | Gerekir | Gerekir |
| Alarmlar ve hatırlatıcılar izni | Gerekir; yeni kurulumda [kapalı gelir](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) | Yok |
| Pil kısıtlaması | Kaldırılmalı; bazı üreticiler [arka planı durdurur](https://pub.dev/packages/flutter_local_notifications) | Yok |
| Sessiz modda görünme | Rahatsız Etmeyin istisnası, isteğe bağlı | “Zamana duyarlı” bildirim, isteğe bağlı |

- Gerekli bir ayar kapalıysa Bugün ekranının üstünde kalıcı bir uyarı ve ayara giden bir düğme durur.
- Android’de alarm izni verilmezse hatırlatma yaklaşık zamanla kurulur ve uyarı bunu söyler.
- Android’de uygulama ayarlardan “Durmaya zorla” ile kapatılırsa, yeniden açılana kadar hatırlatma gelmez.

## Tekrar ve tamamlama

Tekrarlayan görev tamamlanınca o kayıt geçmişe geçer ve sonraki zaman için yeni bir görev oluşur. cs-tasker’da eksik olan davranış buydu.

- **Takvime bağlı tekrar:** her gün, her iş günü, her pazartesi, her ayın 1’i, ayın son günü, 3 günde bir.
- **Tamamlanmaya bağlı tekrar:** “bitince 3 gün sonra”. Çiçek sulamak gibi son yapılışa göre ilerleyen işler için.
- **Birikme olmaz:** üç gün yapılmayan günlük görev listede bir kez, gecikmiş olarak görünür. Tamamlanınca bugünden sonraki ilk zamana geçer.
- **Ay sonu:** ayın 31’ine kurulan görev, 30 çeken ayda 30’unda gelir; sonraki uzun ayda yine 31’ine döner.
- **İş günü** pazartesi–cuma demektir. Resmî tatiller ilk sürümde hesaba katılmaz.
- **Saat yereldir:** 09:00 görevi yurt dışında da oranın 09:00’unda gelir.
- **Geri alma:** tamamlama ve silme sonrası 5 saniye “Geri al” görünür. Tekrarlayan görevde geri alma, yeni oluşan görevi de kaldırır.
- **Erteleme** yalnız o seferi kaydırır, serinin düzenini değiştirmez.
- **Silme** seriyi durdurur, yeni sefer açılmaz. Geri alınca seri de döner.

## Veri ve yedek

Veri yalnız telefonda durur; tek istisna, telefonun kendi bulut yedeğidir (Android’de Google, iPhone’da iCloud). Yedeği telefon alır, Mim internete bağlanmaz. (Dilim 9a ile isteyen hesaba girip görevlerini eşitler: [birlikte.md](birlikte.md).) Yapı, senkron sonradan eklenince değişmeyecek biçimde kurulur.

| Kayıt | Alanlar |
| --- | --- |
| Görev | kimlik, ad, not, liste, öncelik, etiketler, tarih, saat, tekrar kuralı, seri kimliği, serinin kendi günü ve saati, sıra, tamamlanma zamanı |
| Alt görev | kimlik, ana görev, ad, sıra, tamamlanma zamanı |
| Etiket | kimlik, ad, renk |
| Liste | kimlik, ad, renk, sıra |
| Değişiklik kaydı | hangi kaydın hangi alanı ne zaman değişti |
| Ayarlar | özet saatleri, gün bölümleri, tema |

- Kimlikler telefonda üretilir (UUID v7).
- Erteleme görevin tarihini ve saatini değiştirir; serinin kendi günü ve saati ayrı durur.
- Tarih ve saat ayrı ve yerel saklanır; tamamlanma gibi olmuş anlar UTC’dir.
- Silinen görev 30 gün çöp kutusunda kalır, sonra yalnız silindi bilgisi tutulur.
- Günde bir otomatik JSON yedek alınır, son 14 yedek saklanır. Android’de senin seçtiğin klasöre, iPhone’da Dosyalar uygulamasına yazılır. Yedek dosyası iki platformda aynıdır; birinden alınan diğerine yüklenir. Elle dışa aktarma ve geri yükleme vardır.
- Günlük yedek Mim açılınca veya öne gelince alınır; Mim hiç açılmayan günün yedeği olmaz. Android’de klasör seçilene kadar yedek alınmaz; üç açık görev birikince Bugün’de kapatılabilir tek bir uyarı bunu söyler. Uyarı kapatılınca veya klasör seçilince bir daha gelmez, hatırlatma uyarısı varken bekler, günlük yedek kapalıyken çıkmaz. Elle alınan ve yüklemeden önce alınan yedekler kendiliğinden silinmez.
- Yedeğe girmeyenler: değişiklik kaydı, kurulu hatırlatmalar, yedek klasörü, kapatılan klasör uyarısı ve o telefonun izin adımları. Yüklemeden sonra hatırlatmalar yeniden kurulur.
- Geri yüklemeden önce o anki verinin yedeği alınır.
- Görev metni günlüğe veya hata raporuna yazılmaz. İlk sürümde analitik yoktur.

## Kararlar

**Seçilen yol:** önce telefon, sonra senkron. Baştan sunucu kurmak ve yalnız iPhone’a Swift ile yazmak elendi; karşılaştırma Analiz sekmesinde.

**Ad:** Mim. “Mim koymak”, unutmamak için işaretlemek demektir. CS Tasker elendi, çünkü Android’de köklü bir uygulama olan Tasker ile karışır. Marka tescili ayrıca kontrol edilecek.

**Tasarım sistemi:** [Mim Marka Sistemi](https://claude.ai/artifact/CMCFsEWeqkMc7vVMD4a8Xg) logo, renk, yazı ve sesi; [Mim Mobil Sistemi](https://claude.ai/artifact/161PREeBGkN3CJYcAKLKhq) bileşenleri ve Flutter temasını tanımlar.

**Deneme telefonu:** Xiaomi Redmi Note 15. Hatırlatma kontrolü ekranında Xiaomi telefonlar için dördüncü bir adım vardır: otomatik başlatma.

İlk iki satır senin kararın, kalanlar benim önerim:

| Karar | Neden |
| --- | --- |
| Alt görev, etiket ve öncelik seviyeleri ilk sürümde var | İşleri düzenlemek için gerekli; yazarken zorunlu olmadıkları için yakalama hızlı kalır |
| İlk sürüm Android ve iPhone’u birlikte destekler | Günlük telefonun Android, uygulama iki platformda da kullanılacak |
| En düşük sürümler Android 10 ve iOS 17 | Daha eski sürümler test yükünü artırır |
| Bildirimde dört yerine üç düğme | Android en çok üç düğme gösterir; iki platform aynı davranır |
| Türkçe çözücü kurallarla çalışır, yapay zekâ kullanmaz | Hızlı ve internetsizdir, aynı cümleye hep aynı sonucu verir |
| Widget görevleri gösterir ve yazma alanını açar, görev tamamlamaz | Tamamlama ve bildirim kurma tek yerde kalır |
| Yeni ve gizli bir GitHub deposu | cs-tasker’dan yalnız fikirler ve çeviriler alınır |

**İlk sürümde yok:** hesap, senkron, mağaza yayını, takvim görünümü, sesle ekleme, paylaşım menüsünden ekleme, paylaşılan liste, abonelik ve susturulana kadar çalan alarm.

## Yapım sırası

Her dilim Android ve iPhone’da denenmeden kapanmaz. İkinci dilimden sonra uygulamayı Android telefonunda günlük kullanmaya başlayabilirsin.

1. **Yakala ve gör:** Türkçe çözücü, yazma alanı, Bugün, Gelen kutusu, tamamlama, geri alma ve temel görev ekranı
2. **Hatırlat:** bildirim planlayıcısı, ısrar, bildirim düğmeleri, Hatırlatma kontrolü ekranı
3. **Tekrarla:** tekrar kuralları ve seriler
4. **Düzenle:** Yaklaşan ve Listeler ekranları, alt görev, etiket, öncelik, arama
5. **Ritim:** sabah özeti, akşam sorusu, haftalık bakış, ayarlar
6. **Hızlı erişim:** widget’lar, Hızlı Ayarlar kutucuğu, simge kısayolu, Siri. Android tarafı Kotlin, iPhone tarafı Swift ile ayrı yazılır
7. **Koru:** otomatik yedek, geri yükleme, çöp kutusu

Ekran tasarımları ilk dilimden önce Omvila’daki gibi tasarım tuvalinde hazırlanır ve onayına sunulur.

Ekranlar: [Mim Uygulama Tasarımları](https://claude.ai/artifact/RG7vxychtxiSbpiSgbvLdG). İlk dilimin ayrıntılı planı: [Dilim 1](../dilimler/dilim-01-yakala-ve-gor.md).

### Telefona kurulum

- **Android:** GitHub Actions imzalı APK üretir, telefona doğrudan kurulur. Güncellemede verinin kalması için imza anahtarı ve uygulama kimliği baştan sabitlenir.
- **iPhone:** TestFlight ile kurulur. Yapılar 90 gün sonra geçersiz olduğu için süre dolmadan yeni yapı yükleyen zamanlanmış bir yayın kurulur.

## Kabul ölçütleri

Her ölçüt gerçek bir Android telefonda ve gerçek bir iPhone’da sağlanır.

- [x] Widget’a dokunmaktan göreve “Kaydet” demeye kadar 5 saniye yeter
- [ ] Türkçe çözücü en az 200 örnek cümlelik testten geçer; yukarıdaki örnekler içindedir
- [ ] Uçak modunda her özellik çalışır
- [ ] 200 saatli görev varken sonraki 48 saatteki görevlerin hepsi en az bir kez hatırlatır (iPhone’da 54’e kadar); 18 veya daha azsa üçer kez
- [x] Gece boyu ekranı kapalı kalan Redmi Note 15’te hatırlatma en çok 1 dakika sapar
- [x] Alt görevli tekrarlayan görev tamamlanınca yeni seferin alt görevleri işaretsiz gelir
- [ ] Uygulama kapalıyken bildirimden “Tamamla” görevi bitirir ve sonraki tekrarı kurar
- [x] Telefon yeniden başlayınca hatırlatmalar gelmeye devam eder
- [ ] Bir ay boyunca ertelenen, kaçan ve tamamlanan günlük görevde seri kopmaz
- [x] Android’de alınan yedek iPhone’a yüklenince görevler, alt görevler, listeler, etiketler ve tekrarlar aynen gelir
- [ ] Büyük yazı, ekran okuyucu ve koyu temada bütün ekranlar kullanılabilir
