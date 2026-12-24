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
| İki bağlantı aynı anda yazınca ne olsun? | Öteki en çok 5 saniye bekler | Emülatörde açılış ile arka plan çakıştı ve biri hatayla düştü | Yalnız görev yazmayı yeniden denemek (önceki hâl) | Küçük: tek satır |
| Sürüm numarası | 0.2.0 yapıldı | Telefonda hangi sürümün kurulu olduğu bilinsin | 0.1.0’da kalmak | Küçük |
| iPhone simülatöründe denensin mi? | Atlandı | Araç izin istiyor; gece onay beklenemezdi | Sabah izin verip denemek | Yok |

## Senden cevap bekleyen

- **“15 dakika sonra” tanınsın mı?** Bugün yalnız “2 saat sonra” kalıbı var; “15 dakika sonra fırını kapat” bütünüyle görev adında kalıyor ve hatırlatma kurulmuyor. Belgedeki örneklerde olmadığı için eklenmedi. Önerim: eklemek; küçük iş.
- **iPhone yüklemesi:** ilk TestFlight yüklemesi Apple’daki kimliğe “zamana duyarlı bildirim” yetkisini de ister. Gece yükleme yapılmadı.

## iPhone’da denenecekler

iPhone’da Dilim 2’nin hiçbir denemesi yapılmadı, simülatörde de. Ayrıntılı liste [planın 8. görevinde](dilimler/dilim-02-hatirlat.md#iphoneda-denenecekler); kısası:

1. TestFlight’a yükle, 0.1.0’ın üstüne kur; eski görevler dursun.
2. İlk saatli görevi yaz; Hatırlatma kontrolünde izni ver, ekran kilitliyken denemeyi bekle.
3. Mim kapalıyken kilit ekranından Tamamla, 1 saat ve Yarın’a bas; sonra Mim’i açıp görevlere bak.
4. Bir göreve dokunma; 10 dakika ve 1 saat sonra yine gelsin, tek grupta dursun.
5. Bildirimin kendisine dokun; görev açılsın.
6. “Odak açıkken de göster” anahtarını Odak modunda açık ve kapalı dene.
7. Uçak modu, yeniden başlatma, koyu tema ve en büyük yazı.
