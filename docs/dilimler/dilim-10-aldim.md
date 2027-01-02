# Yapım planı: Dilim 10, Aldım

2 Oca 2027 · @Sefa Barlas · Ürün sahibinin “dilim 9 ve 10’daki tüm işleri bitir” sözüyle, ekranları ve planı ayrıca onaylanmadan kodlandı. **Ekranları 2 Ocak 2027’de onaylandı**; sunucusu aynı gün dağıtıldı, telefon denemesi bekliyor. Seçilen yollar [sabah kararlarındadır](../sabah-kararlari.md#dilim-10-aldım); hepsi geri alınabilir.

> **Kodu yazan ajan için:** görevler sırayla yapılır, önce test yazılır, biten adımın kutusu işaretlenir. **Onay** yazan adımdan önce durulur ve sorulur.

Bu planın sonunda ortak bir işin kimde olduğu bellidir: bir kişiye verirsin, onun telefonunda Mim kapalıyken de hatırlatma kurulur, “Aldım” deyince sen görürsün.

**Dayanak:** [Birlikte](../urun/birlikte.md) (“Kim yapacak”, “Aldım”, “Haber veren bildirimler”), [Mim sunucusu](../sunucu.md), [bildirim denemesi](dilim-09-mim-deneme.md). Çelişirse bunlar geçerlidir.

**Mimari:** İşin kimde olduğu, ortak görevin eşitlenen tek alanıdır. Yazan telefon, karşıya en son ne gönderdiğini bilir; gönderirken farktan hangi haberin gideceğini çıkarır ve şifreli olarak sunucuya verir. Sunucu Firebase ile iletir. Alan telefon işi yazıp hatırlatmasını kurunca “ulaştı” der. Android’de bunu kapalı Mim’in Dart kodu yapar. iPhone’da Dart çalıştırılamadığı için görünen bildirimi küçük bir Swift eklentisi açar, hatırlatmayı o kurar; Mim ilk fırsatta aynı hesabı yeniden yapar.

**Bu planda yok:** sohbet, ikiden çok kişi, sunucunun saati bilmesi (B planı), varınca hatırlatma (Dilim 11).

## Kim yapacak

`gorev.yapacak`, `<üye>/<hâl>` biçiminde tek sütun ve yalnız ortak alanda tek eşitlenen alandır; kişi ile hâl ayrı birleşirse “Ayşe aldı” yazısı Sefa’ya geçebilirdi. Boşsa “belli değil”dir.

| Hâl | Ne zaman | Karşı tarafta |
| --- | --- | --- |
| `verildi` | Öbür kişi verdi | “Ayşe” veya “Ayşe · henüz ulaşmadı” |
| `alindi` | Verilen işte Aldım’a bastı | “Ayşe aldı” |
| `kendi` | Belli olmayan işi üstlendi veya kendini seçti | “Ayşe aldı” |

- Karşıdakindeki iş Bugün’de, Yaklaşan’da, haftalık bakışta, widget’ta, sabah özetinde ve gün sonu sayısında yoktur, hatırlatmaz. Listesinde, aramada ve Tamamlananlar’da vardır.
- Karşıdaki daha katılmadıysa seçim çıkmaz. Kişisele dönen işte kim yapacağı kalkar.
- Tekrarlayan işin sonraki seferi aynı kişide, aynı hâlde açılır.

## Hangi haber gider

Yazan telefon, işin karşıya en son giden hâlini `gonderilen_hal` tablosunda tutar; gönderirken bugünküyle karşılaştırır. Yapılıp geri alınan şey haber olmaz. Bir işten bir gönderimde en çok bir haber gider; ilk uyan satır geçerlidir.

| Fark | Haber | Türü |
| --- | --- | --- |
| Bendeki verilmiş işi bitirdim | “Ayşe bitirdi” | sessiz görünen |
| İş bitti, silindi veya bana geçti | yok, öbür telefon hemen uyanır | uyandırma |
| İş karşıya geçti veya orada yeniden açıldı | “Sefa sana iş verdi”, **Aldım** | sesli |
| Bana verilmişti, belli değil yaptım | “Ayşe işi bıraktı” | sesli |
| Bana verilen işi aldım | “Ayşe aldı” | sessiz görünen |
| Karşıdakindeki işin günü veya saati değişti | “Sefa saati değiştirdi” ve yeni zamanı | sesli |

Şifreli içerik ortak anahtardan türeyen ayrı bir anahtarla (`mim/1/bildirim`) yazılır; bağlamı alan ve kayıttır. İçinde tür, gönderenin adı, işin kimliği, adı (en çok 200 harf), günü ve saati vardır; not ve alt görev yoktur.

## Henüz ulaşmadı

Karşıdaki, okuduğunu veritabanına yazıp hatırlatmalarını kurduktan sonra “N’ye kadar aldım” der. Veren telefon, kim yapacağı veya zamanı giden her iş için o gönderimin sırasını `ulasma` tablosunda tutar; onay o sıraya gelince satır silinir. Satır duruyorsa veya değişiklik daha gönderilmediyse “henüz ulaşmadı” yazar. iPhone eklentisi yalnız açtığı işi onaylar: öbür değişiklikleri görmemiştir. Kurulamayan hatırlatma olduysa “aldım” denmez, sonraki eşitlemede yeniden denenir.

Eklenti “ulaştı” dedikten sonra Mim, işi okuyana kadar onun kurduğu hatırlatmaya dokunmaz: hatırlatmanın verisindeki `sira`, Mim’in okuduğu sıradan büyüktür. O sırada basılan Tamamla, 1 saat ve Yarın da Aldım gibi saklanır ve iş gelince basıldığı ana göre uygulanır. Tamamla hatırlatmayı hemen susturur; ertelenen iş, gelene kadar eski saatinde bir kez daha çalabilir.

## Sözleşmeye eklenenler

Yalnız ekleme; `X-Mim-Surum` 2 kalır.

| İstek | Gövde → yanıt | Kural |
| --- | --- | --- |
| `PUT /v1/cihaz/bildirim` | `{adres, haber}` → 204 | Boş adres bildirimi kapatır. `haber`: alındı ve bitti görünsün mü |
| `PUT /v1/alan/{a}/ulasti` | `{nesil, sira, kayit?}` → 204 | `kayit` varsa yalnız o iş |
| `GET /v1/alan/{a}/degisiklik` | yanıta `ulasti: {sira, kayitlar}` | Ortak alanda; karşı üyenin en ileri telefonu |
| `POST /v1/alan/{a}/degisiklik` | gövdeye `bildirimler: [{kayit, tur, veri}]` | `tur`: `is`, `haber`, `sessiz`. Yalnız o istekte gerçekten yazılan kayıt için |

Her yazma öbür telefonları sessizce uyandırır, cihaz başına en çok 30 saniyede bir.

## Her görevde geçerli kurallar

Önceki dilimlerinkilerin hepsi. Ek olarak:

- **Girilmeden Firebase’e de istek gitmez:** adres girişten sonra alınır, çıkınca silinir. Firebase’in kendiliğinden başlayan parçaları kapatılır; analitik paketi yoktur.
- Bildirim adresi, içerik ve işin adı günlüğe yazılmaz. Firebase hizmet hesabı depoya girmez.
- Ada ek getirilmez.
- Şüphede hatırlatılır: kimde olduğu okunamayan iş ikisine de hatırlatır.

## Özellikle denenecek durumlar

1. **Verdikten sonra hemen vazgeçersin.** Gönderilmediyse haber gitmez; gittiyse Ayşe’nin hatırlatması kalkar (Görev 4).
2. **Ayşe Aldım derken sen saati değiştirirsin.** İkisi de kalır, yeni saat ulaşana kadar “henüz ulaşmadı” yazar (Görev 5).
3. **Bildirim iki kez gelir veya işten önce gelir.** Tek bildirim durur; iş o sırada eşitlenemese de bildirim açılır (Görev 7).
4. **Ayşe’nin iki telefonu var.** Birine ulaşması yeter; birinde Aldım deyince öbüründeki bildirim kalkar (Görev 5, 7).
5. **Birlikte kullanma biter.** Ayşe’deki iş sende kişisel olarak, yeniden sana hatırlatacak biçimde kalır (Görev 4).

## Görevler

### Görev 1: Ekranlar

- [x] Tuvalde “Aldım” satırı: Kim yapacak sayfası, yazma simgesi, ortak listede üç hâl, görev ekranında verilen iş, haber bildirimleri, Ayarlar anahtarı
- [x] Görüntüler ve `design/ekranlar/README.md`

### Görev 2: Sunucu

- [x] `0003_bildirim.sql`, dört istek, kuyruk, Firebase göndereni; sahte Firebase ile testler
- [x] `MIM_FIREBASE_ANAHTARI` isteğe bağlı; `docs/sunucu.md`

### Görev 3: Telefondaki veri

- [x] Şema 7: `gorev.yapacak`, `gonderilen_hal`, `ulasma`, `ortaklik.ulastirilan`; geçiş testi
- [x] `yapacak` eşitlenen ortak alan; yedeğe girer, kişiselde boşalır

### Görev 4: Kimde olduğu

- [x] `yapacakSec`, `aldim`; süzgeçler; sonraki sefer; geri alma
- [x] Haberin farktan çıkması, bütün tablo

### Görev 5: Eşitleme

- [x] Gönderirken bildirimler, `ulasma`; okurken `ulasti`; hatırlatma kurulduktan sonra onay
- [x] Gerçek sunucuyla ve rastgele denemede kim yapacak

### Görev 6: Ekranların kodu

- [x] Görev ekranı, yazma alanı, satırlar, Ayarlar; golden

### Görev 7: Android

- [x] Firebase servisi, kapalıyken eşitleme, haber bildirimleri, Aldım düğmesi
- [x] Bildirimden yapılan iş hemen gider; internet yoksa bağlanınca

### Görev 8: iPhone

- [x] Bildirim yetkisi, sessiz bildirimle uyanma, `MimBildirim` eklentisi
- [x] Şifreleme ve numara hesabı `test/features/esitleme/ornekler` içindeki ortak örneklerle denetlenir

Simülatör bildirim eklentisini çalıştırmaz (`simctl push` eklentiyi atlar). Eklentinin kodu bu yüzden geçici olarak uygulamanın içinden çağrılarak denendi; eklentinin kendisi ve Apple'ın gerçek bildirimi telefon denemesindedir.

### Görev 9: Denetim ve kapanış

- [x] Bağımsız inceleme, bütün testler, emülatör ve simülatör denemesi, belgeler, 0.11.0

İki bağımsız incelemenin bulduğu, düzeltilen hatalar:

- iPhone sessiz bildirimi Mim’e hiç vermiyordu: Flutter, hiçbir eklenti istemeyince o yöntemi yok sayar.
- Mim, internet yokken açılınca veya bir düğmeye basılınca eklentinin kurduğu hatırlatmayı siliyordu; veren kişide ise “ulaştı” görünüyordu.
- İş telefona yazılmadan basılan Tamamla, 1 saat ve Yarın kayboluyordu.
- Hatırlatma kurulamasa da “ulaştı” deniyordu.
- Android’de hızlı iş hakkı bitince eşitleme hiç kurulmuyordu. Kurulan iş artık yeniden başlatmada da durur.
- Küçükler: ters sırayla gelen iki haber, sırada bekleyen iPhone uyanışının süresi, yanıt vermeyen Firebase’in eşitlemeyi bekletmesi, silinen veya hesaptan çıkarılan iPhone’da eklentinin jetonunun kalması.

Bilerek bırakılanlar, ikisi de çok nadir: çakışmayı kaybeden “iş verdi” için de bildirim gider, Mim eşitlenince düzelir; iki ekransız Mim aynı anda hatırlatma kurarsa biri öbürününkini silebilir, sonraki uyanışta yeniden kurulur.

### Görev 10: Telefon denemesi

Ürün sahibiyle. **Onay** her adımda.

- [x] **Onay** Sunucuya Firebase anahtarı ve dağıtım (2 Ocak 2027, `92fed6d`). Sunucu anahtarla açıldı; gerçek bildirim telefonda denenecek
- [x] **Onay** İmzalı kurulumlar; iPhone’dan önce yedek (2 Ocak 2027: Redmi 0.11.0 (6), iki iPhone 0.11.0 (7))
- [x] Kilitli ve kapalı iPhone’a verilen saatli iş zamanında hatırlatır: Sefa’dan Ayşe’ye, kısa süreyle (ürün sahibi, 2 Ocak 2027)
- [ ] Aynısı ters yönde ve en az bir saat bekleyerek
- [ ] iPhone’da simülatörün gösteremediği üçü: Mim arkadayken sessiz bildirimle uyanıyor mu (Ayşe işi bitirince hatırlatman kalkar); hiç açılmamış Mim’de kilit ekranındaki Aldım gidiyor mu; Odak açıkken eklentinin kurduğu hatırlatma çıkıyor mu
- [x] Redmi’de kapalı Mim gerçek Firebase bildirimiyle uyanır (2 Ocak 2027): iPhone’da yazılan saatli iş bir saniyede sunucudan alındı. Telefon kabloda ve uyanıktı; kablosuz, uzun beklemiş hâli denenmedi
- [ ] Redmi’de Mim birkaç gün açılmamışken basılan Aldım gidiyor mu
- [ ] Bir hafta kullanım
