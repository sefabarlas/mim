# Sabah kararları

Gece, sorulmadan seçilen yollar. Her satır geri alınabilir; istemediğini söylemen yeter.

## Dilim 2, Hatırlat

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 2 planı](dilimler/dilim-02-hatirlat.md) yazıldı ve beklenmeden kodlandı | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| “Yanıt bekliyor” ne zaman biter? | Saatinden 1 saat sonra; üçüncü hatırlatmayla birlikte görev “Geciken” olur | Birinci dilimdeki “üstünden 1 saat geçti” kuralıyla aynı sınır | Sen bir şey yapana kadar beklesin | Küçük: tek işlev |
| iPhone’da sonraki hatırlatma öncekini yenilesin mi? | Yenileyemez; aynı görevinkiler tek grupta durur ve uygulama ya da düğme çalışınca eskisi kalkar | iPhone, uygulama çalışmadan gösterilmiş bildirimi değiştirtmez | Yalnız tek hatırlatma | iPhone’da başka yol yok |
| Bugün’de hangi iş blokta durur? | Yanıt bekleyen görev en önde; öteki sıra Dilim 1’deki gibi | “Sen ilgilenene kadar hatırlatmak” ve tuvaldeki Main | Yalnız saate göre sıra | Küçük: tek işlev |
| Hatırlatma kontrolü ne zaman kendiliğinden açılır? | İlk saatli görev kaydedilince, bir kez. 0.1.0’dan gelen ve saatli görevi olan kişide açılmaz, Bugün’de uyarı görünür | Belgedeki “ilk hatırlatmalı görevden sonra” kuralı; açılır açılmaz araya girmemek | Güncellemeden sonra bir kez açmak | Küçük |
| Gelmedi ekranı Xiaomi olmayan telefonda ne gösterir? | Android’de yalnız Pil, iPhone’da yalnız Bildirim adımı; metin “bu ayar kapalıdır” olur | Tuvalde yalnız Xiaomi hâli var | Ayrı tasarım | Küçük: metin |
| Pil dışındaki kapalı ayarlarda Bugün ne yazar? | “Hatırlatmalar gelmiyor” (bildirim), “geç gelebilir” (alarm), “gelmeyebilir” (otomatik başlatma), altında nedeni | Tuvalde yalnız pil var, kontrol dört ayarı da izliyor | Hepsinde tek metin | Küçük: metin |
| Son hatırlatmanın bildirimine dokununca görev ekranı ne der? | “Bu son hatırlatmaydı. Yeni bir zaman seçebilirsin.” ve aynı erteleme satırları | Tuvaldeki “yeniden hatırlatır” cümlesi artık doğru olmaz | Olağan görev ekranı | Küçük |
| “Rahatsız Etmeyin’de de göster” Android’de nasıl çalışır? | Telefonun Rahatsız Etmeyin erişimi istenir, verilirse hatırlatma kanalı muaf tutulur | Kanalı muaf tutmanın tek yolu bu izin | Anahtarı yalnız iPhone’da göstermek | Orta: izin ve satır kalkar |
| iPhone’da Odak için “zamana duyarlı bildirim” yetkisi | Uygulamaya eklendi | Tuvaldeki anahtar bunsuz çalışmaz. İlk TestFlight yüklemesinde Apple’daki uygulama kimliğine bu yetki de eklenir; gece yükleme yapılmadı | Anahtarı kaldırmak | Küçük; yükleme düşerse önce buna bak |
| Kilit ekranında görev adı görünsün mü? | Görünür; gizleme ayarı Dilim 5’e, Ayarlar’a kaldı | Ayarlar ekranı o dilimde | Şimdiden gizlemek | Küçük |
| İki bağlantı aynı anda yazınca ne olsun? | Öteki en çok 5 saniye bekler | Emülatörde açılış ile arka plan çakıştı ve biri hatayla düştü | Yalnız görev yazmayı yeniden denemek (önceki hâl) | Küçük: tek işlev |
| Sürüm numarası | 0.2.0 yapıldı | Telefonda hangi sürümün kurulu olduğu bilinsin | 0.1.0’da kalmak | Küçük |
| iPhone simülatöründe denensin mi? | Gece atlandı, sabah denendi | Araç gece izin istiyordu | Yalnız gerçek telefonda denemek | Yok |

## Dilim 3, Tekrarla

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 3 planı](dilimler/dilim-03-tekrarla.md) yazıldı ve beklenmeden kodlandı; sürüm 0.3.0 oldu | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| Tekrarlayan görev silinince ne olsun? | Seri durur, yeni sefer açılmaz; Geri al seriyi de döndürür. Belgeye eklendi | Belgede yazmıyordu; silmek “artık istemiyorum” demektir | “Yalnız bu sefer mi, hepsi mi?” diye sormak | Orta: yeni sayfa |
| Gece yarısından sonra bitirilen iş hangi günün? | 04:00’ten önce önceki günün | 23:50 işi 00:10’da bitince o akşamın seferi atlanmasın | Takvim günü | Küçük: tek işlev |
| Dünkü iş bugün saatinden önce bitirilirse? | Sonraki sefer yarındır; 08:00’de bitirilen 09:00 işi bugün yeniden hatırlatmaz | Belgedeki “bugünden sonraki ilk zaman” kuralı | Bugünkü seferi de açmak | Küçük: tek işlev |
| Zaman satırından değişiklik seriyi etkiler mi? | Saat değişince serinin saati de değişir. Gün değişince yalnız o sefer kayar; aralıklı tekrarda düzen yeni günden sayılır. Tarih kalkınca tekrar da kalkar | Erteleme için ayrı satırlar var; Zaman görevin kendisini düzenler | Her değişiklikte “bu sefer mi, hepsi mi?” sorusu | Orta |
| Görevin günü seçilen tekrara uymuyorsa? | İlk uyan güne geçer; tarihi yoksa bugünden başlar. Sonradan elle seçilen gün yalnız ilk seferi kaydırır | Tekrar ile tarih birbirini tutsun | Eski günü korumak | Küçük |
| “her hafta”, “her ay” günsüz yazılırsa? | Bugünün günü ve ayın bugünkü günü alınır | Tekrar sayfasındaki satırlarla aynı | Tanımamak | Küçük |
| Yarım anlaşılan tekrar cümlesi? | Zaman da alınmaz, cümle bütünüyle adda kalır: “her saat”, “8 saatte bir”, “günde 2 kez”, “haftada 3 gün”, “her ayın ilk pazartesi”, “her ayın 1’i ve 15’i” | Çözücü tahmin etmez; yanlış kurulan tekrar hiç kurulmayandan kötüdür | Anlaşılan kısmı almak | Kalıp başına küçük |
| “her gün sabah akşam ilaç” | Her gün, saatsiz; “sabah akşam” adda kalır | İki saatli görev yok | İki görev oluşturmak | Orta |
| “her cuma gece 12’de” | Cumartesi 00:00 | Cuma gecesinin sonu o andır; tek seferlik cümleyle aynı | Cuma 00:00 | Küçük |
| Haftanın birden çok günü nasıl seçilir? | Yalnız cümleyle (“her pazartesi ve perşembe”); sayfada “Özel” satırında adıyla görünür | Tuvaldeki Özel tekrar’da gün seçimi yok | Özel’e gün seçimi eklemek; önce tasarım ister | Orta |
| Yazma alanında tekrar simgesi olsun mu? | Yok; tekrar yazılınca çipi çıkar, çipe dokununca sayfa açılır | Tuvaldeki yazma alanında simgesi yok | Simge eklemek | Küçük |
| Günlerce dokunulmayan görev? | Sonraki üç zaman kurulur; ardından, dördüncü zamandan önceki gün 12:00’de “Mim’i bir kez aç” gelir. Gece saatli işte bir gün erken gelebilir | Belgedeki üç zaman kuralı; sessizce susmasın | Daha çok zaman kurmak | Küçük: tek sayı |
| Tekrarlayan görevin son hatırlatması ne der? | “Bu seferin son hatırlatmasıydı. Yeni bir zaman seçebilirsin.” | “Bu son hatırlatmaydı” yanlış olurdu, yarın yine gelir | Aynı metin | Küçük: metin |
| 29 Şubat’ta her yıl | Artık olmayan yılda 28 Şubat | Ay sonu kuralıyla aynı | 1 Mart | Küçük |
| iPhone’da denensin mi? | Yalnız testler ve derleme | Simülatör aracı izin istiyor; gece onay beklenemezdi | Sabah denemek | Yok |

## Dilim 4, Düzenle

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 4 planı](dilimler/dilim-04-duzenle.md) yazıldı ve beklenmeden kodlandı; sürüm 0.4.0 oldu | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| Tekrarlayan iş Tamamlananlar’dan yeniden açılınca sıradaki sefer ne olsun? | Dokunulmadıysa kalkar, iş seriye döner. Ertelendiyse, düzenlendiyse veya açılan iş son sefer değilse iş seriden ayrılıp tek seferlik olur, seri sürer | Bir seride tek açık görev kuralı bozulmasın, elle yapılan değişiklik kaybolmasın | Yeniden açmayı yalnız son sefere izin vermek | Orta: bir işlev ve testleri |
| Liste veya etiket silinince görevleri? | Görevler kalır, listesiz veya etiketsiz olur; onay sorulmaz, Geri al vardır | Belgede ikinci bir soru yok; silmek geri alınabilir | Görevleri de silmek | Orta |
| Tamamlanmış görevin ekranı? | “Tamamlandı, Bugün 11:05” ve tek düğme “Yeniden aç”; ad, not, liste, öncelik ve etiket değişir, alt görevler yalnız okunur | Tuvalde bu hâl yok | Hiç açılmasın | Küçük |
| Aramada “cop” yazınca “çöp” bulunsun mu? | Hayır. Büyük küçük harf fark etmez, ama ş ile s, ı ile i ayrı harftir | Türkçede ayrı sözcükler; çözücü de böyle | İşaretsiz yazılanı da bulmak | Küçük: tek işlev |
| Birden çok sözcük aranınca? | Hepsi geçmeli, sırası önemsiz; sözcükler ad, not ve alt görevlere dağılmış olabilir | “fatura öde” ile “Elektrik faturasını öde” bulunsun | Yazıldığı gibi aramak | Küçük |
| Alt görev nasıl silinir ve taşınır? | Ada dokununca düzenlenir, sağda çarpı çıkar; adı boşaltmak da siler. Uzun basıp sürükleyince taşınır | Tuvalde yalnız ekleme var; kılavuz sıralanabilir liste diyor | Kaydırarak silmek | Küçük |
| İşaretlenen alt görev aşağı insin mi? | Yerinde kalır | Tuvaldeki gibi; yanlış dokunuş kolay geri alınır | Bitenler alta | Küçük |
| Yeni etiketin rengi? | Gri; etiketin ekranından değişir | Yazarken renk sorulmaz | Sırayla renk vermek | Küçük |
| Yeni listenin rengi? | Kullanılmayan ilk renk seçili gelir | Listeler birbirinden ayrılsın | Hep aynı renk | Küçük |
| Yazma alanında seçilen liste sonraki görevde dursun mu? | Bir listenin içinden yazılıyorsa durur, başka yerde durmaz | Fark edilmeden yanlış listeye yazılmasın | Son listeyi hatırlamak | Küçük |
| Listelerin sırası? | Açıldıkları sıra; değiştirilemez | Tuvalde sıralama yok | Sürükleyerek sıralamak | Orta |
| “Yarına bak” ne zaman görünür? | Yarın iş varsa | Boş ekrana götürmesin | Hep | Küçük |
| Çöp kutusu satırı ve Ayarlar düğmesi? | Dilimleri gelene kadar gizli | Çalışmayan düğme gösterilmez | Soluk göstermek | Yok |
| Yazma alanındaki simgeler | 48 yerine tuvaldeki 44 genişlik, yükseklik 48 | Dört simge ve zaman çipi tek satıra sığsın | 48; bayrak simgesi alt satıra iner | Küçük: tek sayı |
| iPhone’da denensin mi? | Yalnız testler ve derleme | Simülatör aracı izin istiyor; gece onay beklenemezdi | Sabah denemek | Yok |

## Dilim 5, Ritim

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 5 planı](dilimler/dilim-05-ritim.md) yazıldı ve beklenmeden kodlandı; sürüm 0.5.0 oldu | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| “Bugün 7 işin var” neyi sayar? | O gün yapılacakları ve gecikenleri; tekrarlayan iş bir kez sayılır | Bugün ekranında gördüğün sayıyla tutsun | Gecikenleri ayrı saymak | Küçük: tek işlev |
| “Bildirimlerde adı gizle” nerede geçerli? | Bildirimin her yerinde; açık telefonda da, sabah özetinde de ad yazmaz | Kullanılan bildirim paketinde kilit ekranına ayrı metin verme yolu yok | Android’e özel kod yazmak; iPhone’da karşılığı ayrıca araştırılır | Orta |
| Günlük bildirimler ne kadar dikkat çeksin? | Sesli gelir, ekranın üstüne açılmaz, Rahatsız Etmeyin’i delmez. Android ayarlarında ayrı durur | Acil değiller; hatırlatmalardan ayrı kapatılabilsin | Hatırlatmalar gibi | Küçük; kanal kurulduktan sonra adı değişmeli |
| Telefon o saatte kapalıysa? | Sabah özeti aynı gün açılınca gelir. Kaçan akşam sorusu ertesi gün sorulmaz | Özet gün boyu işe yarar, dünkü soru yaramaz | İkisi de gelsin | Küçük |
| Gece 06:00’dan önceye alınırsa? | “bu gece” takvimde ertesi gündür; 00:30 o gecenin sonudur | “cuma gece 12’de” ile aynı kural | Aynı takvim günü | Küçük: tek işlev |
| Haftalık bakışta “Kalsın” ne yapar? | Satırı o bakışlık kaldırır, işi değiştirmez; haftaya yine sorar | Belgede ertelenen bir süre yok | Bir daha sormamak | Orta: yeni sütun ister |
| Haftalık bakışta “Tarih ver” geri alınır mı? | Alınmaz; yalnız Sil’de Geri al var | Tarih görevden değiştirilebilir | Geri al eklemek | Küçük |
| Kapalı bildirimin saat satırı? | Gizlenir | Etkisi olmayan ayar sorulmasın | Soluk göstermek | Küçük |
| Haftanın günü nasıl seçilir? | “Gün ve saat” sayfası: yedi gün, saat ve Tamam | Tuvalde sayfası yok; var olan parçalarla yapıldı | Ayrı tasarım | Küçük |
| Lisanslar ekranı? | Flutter’ın hazır ekranı | Bütün paketlerin lisansını kendiliğinden toplar | Mim görünümünde ekran | Orta |
| Yedek ve Çöp kutusu satırları? | Dilim 7’ye kadar gizli | Çalışmayan satır gösterilmez | Soluk göstermek | Yok |
| iPhone’da denensin mi? | Yalnız testler ve derleme | Simülatör aracı izin istiyor; gece onay beklenemezdi | Sabah denemek | Yok |

## Dilim 6, Hızlı erişim

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 6 planı](dilimler/dilim-06-hizli-erisim.md) yazıldı ve beklenmeden kodlandı; sürüm 0.6.0 oldu | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| Mim hiç açılmazsa widget ne kadar doğru kalır? | 14 gün; sonra “Aklında ne var?” ve artı kalır | Eski işleri yeniymiş gibi göstermesin | Daha uzun süre | Küçük: tek sayı |
| Hazır `home_widget` paketi kullanılsın mı? | Hayır, Kotlin ve Swift ile yazıldı | Paket bize gerekmeyen parçalar da getiriyor; gereken bir dosya ve bir çağrı | Pakete geçmek | Orta |
| iPhone’da küçük widget’a dokununca? | Neresine dokunulsa yazma alanı açılır | iPhone küçük boyda tek dokunma yeri verir; dilimin amacı hızlı yazmak | Bugün’ü açmak | Küçük: tek satır |
| iPhone kilit ekranındaki dikdörtgene dokununca? | Sıradaki iş açılır | Ekran listesindeki “göreve dokununca görev açılır” kuralı; tuvalde Bugün’e bağlı | Bugün’ü açmak | Küçük: tek satır |
| “Bildirimlerde adı gizle” açıkken kilit ekranı widget’ı? | Ad yazmaz, yalnız iş sayısı görünür. Ana ekran widget’ı adları gösterir | Ayarın o günkü adı kilit ekranını söylüyordu | Ana ekranda da gizlemek | Küçük |
| Widget hangi temada? | Telefonunkinde; Ayarlar’daki Tema’ya uymaz | Ana ekranla uyumlu dursun | Uygulamanın temasında | Orta |
| Android widget’ında yazı tipi? | Telefonunki | Android, widget’a uygulamanın yazı tipini yükletmez | Yazıyı resim olarak çizmek; büyük yazı ve ekran okuyucu bozulur | Orta |
| Widget gece yarısı telefonu uyandırsın mı? | Hayır; ekran açılınca yetişir | Pil; kapalı ekranda widget’a bakılmaz | Uyandırmak | Küçük |
| Siri ne yapsın? | Yalnız yazma alanını açar | Hiçbir yol arka planda kaydetmez kuralı | “Ne ekleyeyim?” diye sorup kaydetmek | Orta |
| iPhone’da denensin mi? | Testler, imzasız derleme ve çizimin Mac’te resme çevrilmesi | Simülatör aracı izin istiyor; gece onay beklenemezdi | Sabah denemek | Yok |

## Dilim 7, Koru

| Soru | Seçilen yol | Neden | Diğer seçenek | Değiştirmenin maliyeti |
| --- | --- | --- | --- | --- |
| Plan onaysız uygulansın mı? | [Dilim 7 planı](dilimler/dilim-07-koru.md) yazıldı ve beklenmeden kodlandı; sürüm 0.7.0 oldu | Gece durulmaması istendi | Önce onay | Yok; plan ve kod birlikte incelenir |
| Günlük yedek ne zaman alınır? | Mim açılınca veya öne gelince, o gün alınmadıysa | Her gün açılan uygulamada yeter; pil ve üretici kısıtına takılmaz | Arka planda alma; Mim hiç açılmasa da yedek olur | Orta: iki platformda arka plan işi |
| Android’de klasör seçilmeden ne olur? | Yedek alınmaz, Ayarlar’da “Klasör seç” yazar | Sistem, seçmeden erişim vermez; geniş depolama izni istenmedi | İlk açılışta sormak veya Bugün’de hatırlatmak | Küçük |
| Yedeğe ne girmez? | Değişiklik kaydı, kurulu hatırlatmalar, yedek klasörü, günlük yedeğin açık olup olmadığı ve o telefonun izin adımları | Başka telefonda anlamları yok | Hepsini almak | Küçük |
| Yükleme ayarları da değiştirsin mi? | Evet: tema, gün bölümleri, bildirim saatleri. Sayfa bunu söyler | Yedek, o günkü hâlin kendisidir | Yalnız görevler | Küçük |
| Elle ve yüklemeden önce alınanlar silinsin mi? | Hayır, yalnız günlükler 14’te tutulur | Bilerek aldığın yedek kendiliğinden kaybolmasın | Onlara da sınır | Küçük |
| “Şimdi yedekle” klasör yokken? | Önce klasörü seçtirir; o ilk seferde bir günlük, bir de elle alınan yedek oluşur | Elle alınan 14 gün sonra silinmez | Tek dosya | Küçük |
| Temizlik bir dosyanın Mim’in olduğunu nasıl anlar? | Adı tam uymalı ve ilk satırı Mim’in günlük yedeği olmalı | Klasördeki başka dosyaya dokunmamak | Yalnız ada bakmak | Yok |
| Çöpteki 30 gün nasıl sayılır? | Silindiği andan 30 tam gün; kalan gün yukarı yuvarlanır | “1 gün kaldı” yazan görev o an silinmesin | Takvim günü | Küçük |
| Geri gelen tekrarlı işin yerinde yenisi varsa? | Geri gelen iş tek seferlik olur | Aynı seride iki açık iş olmasın | Yenisini silmek | Orta |
| Klasöre ulaşılamayınca eski yedekler görünsün mü? | Görünmez; tuvalde bir satır var | Okunamayan yedek yüklenemez de | Son bilinen listeyi soluk göstermek | Küçük |
| Klasörün adı? | Telefondaki adıyla, “Documents/Mim” | Dosyalar uygulamasında aynı adı bulasın | “Belgeler/Mim” diye çevirmek | Küçük |
| iPhone’da denensin mi? | Yalnız testler ve imzasız derleme | Simülatör aracı izin istiyor; gece onay beklenemezdi | Sabah denemek | Yok |

## Senden cevap bekleyen

- **iPhone widget’ının Apple kaydı:** App Group ve ikinci uygulama kimliği. Adımlar [kurulum belgesinde](kurulum.md#bir-kez-widget-kaydı). Hesabına dokunulmadı.
  - `ios.yml` içinde değişiklik gerekmiyor görünüyor: imza otomatik, profilleri iş akışı kendisi alıyor. Apple’a karşı denenmedi.
  - İş akışı 1 Ocak 2027’de ana daldan kendiliğinden çalışır. Bu dal o güne kadar birleşir ama kayıt yapılmamış olursa Arşiv adımı büyük olasılıkla düşer ve yeni yapı yüklenmez. Telefondaki uygulama çalışmaya devam eder; 24 Aralık’ta yüklenen yapı yaklaşık 24 Mart’a kadar açılır.
  - Kaydı yapınca **ios** iş akışını elle çalıştır. Kayıttan önce birleştirmek istemezsen dal bekleyebilir.

- **“15 dakika sonra” tanınsın mı?** Bugün yalnız “2 saat sonra” kalıbı var; “15 dakika sonra fırını kapat” bütünüyle görev adında kalıyor ve hatırlatma kurulmuyor. Belgedeki örneklerde olmadığı için eklenmedi. Önerim: eklemek; küçük iş.
- **iPhone yüklemesi:** ilk TestFlight yüklemesi Apple’daki kimliğe “zamana duyarlı bildirim” yetkisini de ister. Gece yükleme yapılmadı.

## iPhone’da denenecekler

### Dilim 2

Dilim 2 iPhone simülatöründe denendi ([görülenler](dilimler/dilim-02-hatirlat.md#iphone-simülatöründe-görülen)), gerçek iPhone’da hiç denenmedi. Ayrıntılı liste [planın 8. görevinde](dilimler/dilim-02-hatirlat.md#iphoneda-denenecekler); kısası:

1. TestFlight’a yükle, 0.1.0’ın üstüne kur; eski görevler dursun.
2. İlk saatli görevi yaz; Hatırlatma kontrolünde izni ver, ekran kilitliyken denemeyi bekle.
3. Mim kapalıyken kilit ekranından Tamamla, 1 saat ve Yarın’a bas; sonra Mim’i açıp görevlere bak.
4. Bir göreve dokunma; 10 dakika ve 1 saat sonra yine gelsin, tek grupta dursun.
5. Bildirimin kendisine dokun; görev açılsın.
6. “Odak açıkken de göster” anahtarını Odak modunda açık ve kapalı dene.
7. Uçak modu, yeniden başlatma, koyu tema ve en büyük yazı.

### Dilim 3

iPhone’da Dilim 3’ün de hiçbir denemesi yapılmadı. Ayrıntılı liste [planın 8. görevinde](dilimler/dilim-03-tekrarla.md#iphoneda-denenecekler); kısası:

1. Eskisinin üstüne kur; eski görevler dursun.
2. “her gün …” ile birkaç dakika sonrasına görev yaz, Mim’i kapat, kilit ekranından Tamamla’ya bas; Mim’i açmadan ertesi gün yine gelsin.
3. 1 saat ve Yarın yalnız o günü kaydırsın, sonraki hatırlatma eski saatinde gelsin.
4. Tekrar ve Özel tekrar sayfalarına açık, koyu ve en büyük yazıda bak.
5. Uygulamada tamamla ve Geri al; listede tek görev kalsın.
6. Üç gün dokunma; ardından “Mim’i bir kez aç” gelsin.

### Dilim 4

iPhone’da Dilim 4’ün de hiçbir denemesi yapılmadı. Ayrıntılı liste [planın 9. görevinde](dilimler/dilim-04-duzenle.md#iphoneda-denenecekler); kısası:

1. Eskisinin üstüne kur; eski görevler, saatleri ve tekrarları dursun.
2. Liste aç, içinden iki görev yaz; bir göreve alt görevler ekle, sürükleyip taşı, birini sil ve Geri al’a bas.
3. Alt görev yazarken tamam tuşu bir sonrakini açsın, yazılan yer klavyenin altında kalmasın.
4. Tekrarlayan ve alt görevli işi kilit ekranından tamamla; yarınki iş işaretsiz gelsin.
5. Tamamlananlar’dan yeniden aç; “IŞIK” gibi büyük harfle ara.
6. Alt ekranlardan sol kenardan kaydırarak dön.
7. Yeni ekranlara açık, koyu ve en büyük yazıda bak.

### Dilim 5

iPhone’da Dilim 5’in de hiçbir denemesi yapılmadı. Ayrıntılı liste [planın 7. görevinde](dilimler/dilim-05-ritim.md#iphoneda-denenecekler); kısası:

1. Eskisinin üstüne kur; eski görevler dursun.
2. Ayarlar’dan üç günlük bildirimi birkaç dakika sonraya al, Mim’i kapat; üçü de gelsin.
3. Akşam sorusuna dokun; yazma alanı klavyesiyle açılsın.
4. Haftalık bakışta Tarih ver, Kalsın ve Sil’i dene.
5. Akşam bölümünü değiştir, “yarın akşam …” yaz; çipte yeni saat görünsün.
6. “Bildirimlerde adı gizle”yi aç; “Bir hatırlatman var” yazsın, düğmeler çalışsın.
7. Tema’yı değiştir; Mim’i kapatıp aç. Yeni ekranlara açık, koyu ve en büyük yazıda bak.

### Dilim 6

iPhone’da Dilim 6’nın da hiçbir denemesi yapılmadı. Ayrıntılı liste [planın 5. görevinde](dilimler/dilim-06-hizli-erisim.md#iphoneda-denenecekler); kısası:

1. Önce [widget kaydını](kurulum.md#bir-kez-widget-kaydı) yap, **ios** iş akışını çalıştır, eskisinin üstüne kur; eski görevler dursun.
2. Mim’i bir kez aç, orta boy widget’ı ekle; işler görünsün. Hep “Aklında ne var?” yazıyorsa kayıt eksiktir.
3. Mim kapalıyken artıya bas; klavyesiyle yazma alanı gelsin, süreyi tut.
4. Kilit ekranına yuvarlağı ve dikdörtgeni ekle; adı gizle’yi açıp bir daha bak.
5. Simgeye uzun basıp “Görev ekle”yi ve “Hey Siri, Mim’de görev ekle”yi dene.
6. Mim kapalıyken bildirimden Tamamla’ya bas; iş widget’tan kalksın. Ertesi sabah Mim’i açmadan widget’a bak.
7. Koyu, renkli ana ekran ve en büyük yazıda bak.

### Dilim 7

iPhone’da Dilim 7’nin de hiçbir denemesi yapılmadı. Ayrıntılı liste [planın 6. görevinde](dilimler/dilim-07-koru.md#iphoneda-denenecekler); kısası:

1. Eskisinin üstüne kur; eski görevler dursun.
2. Ayarlar › Yedek’te bugünün yedeği görünsün.
3. Dosyalar › iPhone’umda › Mim içinde yalnız yedek dosyaları olsun.
4. Bir görev sil, yedeği yükle; görev ve hatırlatması dönsün.
5. Redmi’de alınan yedeği iPhone’da, iPhone’unkini Redmi’de yükle; hepsi aynen gelsin.
6. Çöp kutusu’nda geri getir ve boşalt.
7. İki ekrana açık, koyu, en büyük yazıda ve VoiceOver ile bak.
