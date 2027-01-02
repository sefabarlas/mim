# Dilim 9 tasarımı: Birlikte

27 Ara 2026 · Durum: **onaylandı** (27 Aralık 2026). Dilim 9a’nın ekranları ve planı da onaylandı, kodu yazıldı, sunucusu 1 Ocak 2027’de kuruldu; telefon denemeleri sürüyor. 9b’nin ekranları da onaylandı (1 Ocak 2027); [planı](../dilimler/dilim-09b-ortak-liste.md) da aynı gün onaylandı, kodu 2 Ocak 2027’de bitti. 10’un [kodu](../dilimler/dilim-10-aldim.md) da yazıldı; ekranları onay bekliyor. 9b ve 10’un dağıtımı ve telefon denemesi duruyor. Arkasındaki sunucu: [sunucu.md](../sunucu.md).

Bu belge [ilk sürümün](ilk-surum.md) ve [Söyle’nin](soyle.md) üstüne gelen davranışı anlatır. Burada yazmayan her şey eskisi gibidir.

## Amaç

Mim’i iki kişi kullanacak: ürün sahibi ve nişanlısı. Onun sözü: “birbirimizin arasında bir iletişim tarzı bir şey olabilir mi?” Karar: sohbet değil, **iş üzerinden iletişim**. Sohbet için telefonda zaten uygulama var; orada kaybolan şey, konuşulan işin kimde kaldığı.

İki soruya cevap verir: bu iş kimde, ve haberi var mı?

Yanında görevler telefona bağlı olmaktan çıkar: girince bütün görevlerin hesabınla eşitlenir, yeni veya ikinci telefonunda da durur (ürün sahibinin isteği, 27 Aralık 2026).

**Başarı:** “Eczaneden ilacı al” işini verirsin, öbür telefonda saatinde hatırlatır, “aldı” yazısını görürsün ve ayrıca mesaj atman gerekmez. Telefonun değişince girersin, görevlerin eksiksiz gelir.

**Başarısızlık:** ortak bir işin iki kişide de “öteki yapıyor” sanılması, ulaşmamış işin ulaşmış görünmesi, birinin öbürünü bildirimle yorması, kişisel görevlerin öbür kişiye sızması veya eşitlemenin görev kaybettirmesi.

**Bu dilimde yok:** sohbet ve yorum, ikiden çok kişi, bir işi iki kişiye verme, yazarken “@ad” ile verme, sesle verme, kişinin yerini veya son görülmesini gösterme. Web sürümü hiç olmayacak (ürün sahibi, 27 Aralık 2026).

## Nasıl kullanılır

Örneklerde sen Sefa’sın, öbür kişi Ayşe.

### Giriş

Mim girişsiz de bugünkü gibi çalışır; ilk açılışta giriş ekranı çıkmaz. Giriş iki yerden açılır: Ayarlar’daki **Hesap** ve bir listedeki **Birlikte kullan**. İlk ekranın altında yalnız bir cümle bunu hatırlatır: “Hesabın varsa Ayarlar’dan gir.”

- **Android’de Google, iPhone’da Apple veya Google** ile tek dokunuş. Mim parola istemez, e-posta doğrulatmaz.
- Giriş ekranı ne olacağını söyler: “Girince bütün görevlerin şifreli olarak hesabınla eşitlenir. Başka telefonda girince hepsi gelir. Onları yalnız sen görürsün.”
- **Bu telefonda görev varsa silinmez,** hesaptakilerle birleşir. Mim önce sayıyı söyler: “Bu telefondaki 23 görev hesabındakilerle birleşecek.”
- **Hesap** ekranında: neyle girildiği, son eşitleme zamanı, telefonların, **Başka giriş ekle**, **Çıkış yap**, **Hesabı sil**.
- **Telefonu çıkarma:** Hesap’ta öbür telefonuna dokununca çıkarılır. Orada eşitleme durur; görevler uzaktan silinemez, Mim bunu söyler.
- **Çıkış:** Mim sorar: görevler bu telefonda kalsın mı, silinsin mi. Henüz gönderilmemiş değişiklik varsa önce onu söyler. Kalırsa eşitlenmez; yeniden girince birleşir.
- **Hesabı silme:** sunucudaki her şey silinir, görevler telefonlarda kalır.

### Eşitlenenler

Girince listeler, Gelen kutusu, etiketler, alt görevler, tekrarlar, tamamlananlar, çöp ve listelerin sırası bütün telefonlarında aynıdır. Bir telefonda bitirdiğin iş öbüründe de biter. Ayarlar (gün bölümleri, bildirim saatleri, tema) yeni telefona bir kez gelir, sonra her telefon kendininkini tutar.

İki telefonun varsa ikisi de hatırlatır. Yazdığın telefonda hatırlatma her zaman gelir; öbüründe görev oraya ulaştıysa. Birinde bitirince öbürüne haber geç giderse fazladan bir kez hatırlatabilir.

### Yeni telefon

Aynı hesapla girersin, bütün görevlerin gelir. Kod, onay veya eski telefon gerekmez.

Görevleri açan anahtar ilk girişte senin Google veya iCloud hesabına, yalnız Mim’in görebildiği gizli bir yere konur; yeni telefonda oradan kendiliğinden alınır. Sen anahtar diye bir şey görmezsin.

- **Google’da bir kez izin sorulur:** “Mim kendi uygulama verisini Drive’ında saklasın mı?” Mim Drive’daki dosyalarını göremez. İzin verilmezse eşitleme başlamaz ve Mim nedenini söyler; yarım bir hâl bırakılmaz.
- **Yalnız Apple ile giren kişi Android’e geçemez,** çünkü iCloud orada açılmaz. Bu yüzden Apple ile girince Hesap’ta **Google’ı da ekle** önerilir; ekleyince anahtar iki yerde durur. iPhone’da baştan Google seçen için bu sorun yoktur.
- **Anahtar oradan silinirse** (hesap ayarlarından elle silinebilir) duran telefon bir sonraki açılışta yeniden koyar. Hiç telefon kalmadıysa sunucudaki kopya açılamaz; **Sıfırdan başla** ve yedek dosyası kalır.

### Bağlanma

1. Listeler’de bir listeyi açar, **Birlikte kullan**’a basarsın. Girmediysen önce giriş çıkar, sonra Mim adını sorar.
2. Bir davet bağlantısı çıkar, istediğin uygulamadan gönderirsin. Tek kullanımlıktır ve 24 saat geçer. Liste o anda şifreli olarak ortak alana geçer ki katılan, senin telefonun kapalıyken de listeyi görsün; katılana kadar yalnız sen açabilirsin. İptal edersen kişisel listene döner.
3. Ayşe bağlantıya dokunur, girer, adını yazar, **Katıl** der. İki telefonda da “Ayşe katıldı” / “Sefa ile birliktesin” yazar.

Davet edenin ve listenin adı girişten sonra görünür, çünkü girmeyen Mim hiçbir yere bağlanmaz. Ayşe’de de “Ev” adlı bir liste varsa ikisi ayrı durur; birleşselerdi kişisel görevleri paylaşılırdı.

İkinci bir listeyi paylaşmak için yeniden davet gerekmez. Paylaşmadan önce Mim ne olacağını söyler: “Bu listedeki 12 görev Ayşe’nin telefonunda da görünecek.” Tamamlananlar ve çöptekiler gitmez; eskiden tamamlanmış bir işi ortak listede yeniden açarsan o da ortak olur.

### Kim yapacak

Ortak listedeki görevde yeni bir satır vardır: **Kim yapacak**. Üç seçenek: ben, Ayşe, belli değil. Yazarken seçmek zorunlu değildir; seçilmezse “belli değil” olur. Yazma alanında ortak liste seçilince aynı seçim bir simge olarak çıkar, seçilmeyince hiçbir şey değişmez.

| Kim yapacak | Kimin Bugün’ünde, widget’ında ve özetinde | Kime hatırlatır |
| --- | --- | --- |
| Ben | Benim | Bana |
| Ayşe | Ayşe’nin | Ayşe’ye |
| Belli değil | İkimizin | İkimize, biri alana kadar |

Ayşe’deki iş senin Bugün’ünde durmaz; ortak listede adıyla görünür.

### Aldım

Tek anlamı vardır: **bu iş bende.**

- Sana verilen işte bildirimdeki **Aldım**’a basarsın, veren kişi “Ayşe aldı” yazısını görür.
- Kimde olduğu belli olmayan işte basan kişi işi üstlenir; öbürüne artık hatırlatmaz.
- Aldım demeden bitirmek de olur; Tamamla yeter.
- Yapamayacaksan “Kim yapacak”ı değiştirirsin; iş geri döner ve öbür kişiye haber gider.

Verdiğin işin altında üç hâlden biri yazar:

```
Eczaneden ilacı al
Bugün 18:00 · Ayşe · henüz ulaşmadı     telefonu kapalı veya internetsiz
Bugün 18:00 · Ayşe                      telefonunda, saatinde hatırlatacak
Bugün 18:00 · Ayşe aldı                 Aldım dedi
```

“Henüz ulaşmadı” önemlidir: iş öbür telefona varmadan orada hatırlatma kurulamaz, Mim bunu saklamaz. Verdiğin işin saatini değiştirince de yeni saat ulaşana kadar aynı yazı çıkar. “Gördü” bilgisi yoktur; baskı kurar.

### Haber veren bildirimler

Yalnız dört durumda, yalnız ilgili kişiye:

| Ne oldu | Kime | Bildirim |
| --- | --- | --- |
| Sana iş verildi veya geri döndü | Sana | “Sefa sana iş verdi” ve işin adı; düğme: **Aldım**. Dokununca görev açılır |
| Sende olan işin günü veya saati değişti | Sana | “Sefa saati değiştirdi”, işin adı ve yeni zamanı |
| Verdiğin iş alındı | Verene | “Ayşe aldı” ve işin adı, sessiz |
| Verdiğin iş bitti | Verene | “Ayşe bitirdi” ve işin adı, sessiz |

Başka hiçbir değişiklik (ad, not, alt görev, yeni eklenen “belli değil” işler) bildirim göndermez. Geciken iş için karşı tarafa haber gitmez; Mim kimseyi şikâyet etmez. “Bildirimlerde adı gizle” açıksa işin adı burada da yazmaz. Alındı ve bitti haberleri Ayarlar’dan kapanır. İş verme ve saat değişikliği kapanmaz: iPhone’da kapalı Mim’e iş ancak görünen bir bildirimle ulaşır.

Cümleler ada ek getirmeyecek biçimde kurulur; “Ayşe’ye”, “Sefa’nın” gibi ekleri her ad için doğru üretmek gerekmesin.

### Ayrılma

**Birlikte kullanmayı bırak** iki tarafta da vardır, onay ister, karşı tarafın iznini istemez. Ortak listeler iki telefonda da kişisel liste olarak kalır; kimse öbürünün görevlerini silemez. O andan sonra hiçbir değişiklik gidip gelmez, sunucudaki şifreli kopya silinir. Bırakan taraf önce kendi değişikliklerini gönderir; öbüründe, telefonuna en son ne geldiyse o kalır. Tek bir listeyi paylaşmaktan çıkarmak da böyledir, yalnız sunucudaki kopyası karşı taraf listeyi alınca silinir.

Katılmak, daveti iptal etmek ve bırakmak internet ister. Ortak listeyi silmenin ve ortaklıktan çıkarmanın “Geri al”ı yoktur, önce sayfa sorar. Hesaptan çıkmak bırakmak değildir: aynı hesaba girince ortaklık sürer, başka hesaba girilirse listeler kişisel olur.

**Ortak listeyi silmek** listeyi iki telefondan da kaldırır. İçindeki görevler silinmez, ikisinde de listesiz ve kişisel kalır. Mim bunu silmeden önce söyler ve **Yalnız ortaklıktan çıkar** seçeneğini de verir. (Ürün sahibi ekranlarla birlikte onayladı, 1 Ocak 2027.)

## Neler paylaşılır

| | Ayşe’ye gider | Yalnız kendi telefonlarına gider |
| --- | --- | --- |
| Ortak listedeki görev | Adı, notu, tarihi, saati, tekrarı, önceliği, alt görevleri, kim yapacağı, tamamlanması | Senin koyduğun etiketler |
| Ortak liste | Adı ve rengi | Sırası |
| Diğer her şey | Yalnız senin yazdığın ad | Öbür listeler, Gelen kutusu, etiketler, tamamlananlar, çöp |

Hiçbir yere gitmeyen: aramalar, izin adımları, yedek klasörü, kurulu hatırlatmalar.

- Kişisel bir görevi ortak listeye taşımak onu paylaşır; geri çıkarmak öbür telefondan kaldırır.
- Etiket kişiseldir: aynı işe ikiniz ayrı etiket koyabilirsiniz. Tekrarlayan işte herkesin etiketi kendi telefonunda sonraki sefere geçer.

## İki kişi aynı işe dokununca

- **Ayrı alanlar birleşir:** sen saati, Ayşe adı değiştirirse ikisi de kalır.
- **Aynı alanda** son değiştiren geçerlidir.
- **Tamamlama** düzenlemeye, **silme** ikisine de üstün gelir. Silinen iş iki telefonun da çöpünde 30 gün durur, ikiniz de geri alabilirsiniz.
- **Tekrarlayan işi ikiniz de bitirirseniz** bir tane sonraki sefer oluşur, iki tane değil.
- **1 saat ve Yarın** işin saatini ikiniz için de değiştirir; iş birdir.
- **Liste silinirken** öbür telefonda ona görev eklendiyse görev kaybolmaz, listesiz kalır.
- **İnternet yokken** her şey eskisi gibi çalışır, değişiklikler bağlantı gelince gider.
- **Fazladan hatırlatma olabilir:** “belli değil” bir işi Ayşe bitirdiğinde haber senin telefonuna geç ulaşırsa sana bir kez daha hatırlatabilir. Şüphede hatırlatmak seçildi.
- **“Belli değil” işte söz sınırlıdır:** ekleyenin telefonunda her zaman, öbüründe ancak iş oraya ulaştıysa hatırlatır. Kaçmaması gereken iş bir kişiye verilir.

## Gizlilik

Mim bu dilimde ilk kez internete bağlanır. Sınırı şudur:

- **Giriş yapılmayan Mim hiçbir yere bağlanmaz.** Kod ve izin uygulamada bulunur, ama tek istek gitmez.
- **Sunucu okuyamaz.** Görevler telefonda şifrelenir, iki ayrı anahtar vardır: kişisel görevlerininki yalnız sende, ortak listelerinki ikinizde. Ayşe’nin telefonu senin kişisel görevlerini hiç almaz. Anahtar Mim’in sunucusuna gitmez; senin Google veya iCloud hesabında, Mim’e ayrılmış gizli yerde durur. Şifreli görevler bir yerde, anahtarı başka yerdedir.
- **Sunucuda yalnız şifreli kopya durur.** Ayrılınca ortak listelerinki, hesap silinince hepsi silinir; gecelik yedeklerden de 14 günde çıkar. Görevlerin asıl yeri yine telefondur.
- **Hesap en az bilgiyle tutulur:** Google veya Apple’ın verdiği numaranın geri çevrilemeyen özeti. E-posta ve ad sunucuya kaydedilmez.
- **Sunucunun görebildiği:** kimin kiminle ortak liste kullandığı (rastgele kimliklerle), telefonların bildirim adresi, bağlandığı IP ve ne zaman ne büyüklükte bir şey gittiği. Bildirimi taşıyan Google ve Apple da işin adını göremez.
- **Davet bağlantısı anahtardır:** onu ilk açan katılır. Sen “Ayşe katıldı” yazısını görürsün; beklediğin kişi değilse bırakırsın.
- Görev metni günlüğe ve hata raporuna yine yazılmaz. Analitik yoktur.

Bedeli: Google veya iCloud hesabını ele geçiren biri görevlerini de okuyabilir. Koruma, o hesabın kendi korumasıdır (iki adımlı giriş açık olmalı). Araya bir onay daha koymak yeni telefonu zorlaştırdığı için seçilmedi (ürün sahibi, 27 Aralık 2026).

**Yedek dosyası** bugünkü gibi alınmaya devam eder; eşitleme yedeğin yerine geçmez, çünkü yanlışlıkla silinen bir şey bütün telefonlarda silinir. Ortak listeler ve kim yapacağı dosyaya girer, anahtar girmez. Girilmiş telefonda yedek yüklemek:

- kişisel görevleri **bütün telefonlarında** o günkü hâle getirir; Mim bunu yüklemeden önce söyler ve şimdiki hâlin yedeğini alır,
- bağlı olduğun ortak listelere dokunmaz; bağlı değilsen yedekteki ortak listeler kişisel olarak gelir.

## Yollar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| Sunucusuz: görevi mesajla bağlantı olarak göndermek | Hesap, masraf ve sunucu yok | Tek yönlü; “aldı”, “bitti” ve ortak liste olmaz |
| **Kendi sunucumuz: .NET ve PostgreSQL, Omvila’nın makinesinde ayrı yığın** | [Analizdeki](analiz.md#teknoloji) uzun vadeli yapı; ek masraf yok; bilinen araçlar | Bakımı, yedeği ve güncellemesi bizde |
| Cloudflare’de küçük taşıyıcı | Bakım istemez, [ücretsiz sınırı](https://developers.cloudflare.com/workers/platform/pricing/) yeter | Yeni hesap; ileride yine kendi sunucumuza geçilir |
| Hazır eşitleme: Firebase Firestore | Eşitlemenin çoğu hazır | Görevler Google’da durur; telefonda ikinci bir veritabanı olur, bugünkü düzenle çakışır |
| Hazır eşitleme: Supabase | Tanıdık PostgreSQL | Ücretsiz proje [bir hafta az kullanılınca durur](https://supabase.com/docs/guides/platform/free-project-pausing), sürekli açık kalanı [ayda 25 dolardan](https://supabase.com/pricing) başlar |

Kendi sunucumuzu Omvila’nın makinesinde kurmayı ürün sahibi 27 Aralık 2026’da istedi. Test sunucusu seçildi; içi [sunucu.md](../sunucu.md) içindedir.

## Teknik kararlar

**İlk iş telefon denemesi.** Bütün dilim tek soruya bağlı: Mim kapalıyken verilen iş, öbür telefonda hatırlatmayı kurabiliyor mu? Atılacak küçük bir uygulamayla Redmi’de ve iPhone’da denenir:

- **iPhone:** görünen bildirim geldiğinde Mim’in küçük bir eklentisi en çok [30 saniye](https://developer.apple.com/documentation/usernotifications/unnotificationserviceextension/didreceive(_:withcontenthandler:)) çalışabilir; şifreyi o çözer. Aynı sürede saatli hatırlatmayı da kurabildiği kesin değil, denenecek.
- **Android:** öncelikli bildirim telefon uykudayken de [hemen iletilmeye çalışılır](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-priority). Redmi’nin pil kısıtlamasıyla denenecek; “Durmaya zorla” ile kapatılan Mim’e, yeniden açılana kadar ulaşmaz.
- İkisi de Firebase üzerinden gönderilir. Deneme için sunucu gerekmez.
- **Simülatör ve emülatörde oluyor** (28 Aralık 2026): Firebase’den gerçek bildirim gönderilince kapalı uygulama iki platformda da şifreyi açtı, hatırlatmayı kurdu, saatinde hatırlattı ve iptal etti. Android’de “Durmaya zorla” denmişse uygulama açılana kadar gelmiyor. **Kesin yanıt telefonlardadır:** Redmi’nin pil kısıtlaması, kilitli iPhone ve sessiz bildirim orada denenecek.

**Kurulamazsa B planı:** saati gelen işi sunucu bir kez daha haber verir. Bunun için sunucu işin adını değil ama saatini bilir; gizlilik değiştiği için **önce ürün sahibine sorulur.**

Diğerleri:

- **Aynı ada düşen kayıtlar:** iki telefonda ayrı açılmış “Ev” listeleri tek listede birleşir, etiketler de böyle; kural bugünkü Türkçe ad karşılaştırmasıdır. Sıra numarası çakışırsa kimliğe bakılır, iki telefon aynı sırayı gösterir.
- **Kapalı duran kendi telefonun** değişiklikleri sessiz bildirimle alır. iPhone bunu her zaman hemen yapmaz; açılınca tamamlanır.
- **Temel hazır:** kalıcı kimlik, silindi bilgisi ve alan başına değişiklik zamanı ilk günden yazılıyor. Eklenecek olan, değişikliği gönderip alan parça.
- **Sonraki seferin kimliği** serinin ve biten seferin kimliğinden hesaplanır; rastgele olsaydı iki telefon iki sefer açardı, günden hesaplansaydı ayrı günlerde bitirince yine öyle olurdu. Alt görevleri için de böyle. Yine de iki açık sefer kalırsa günü ileride olan seride kalır, öbürü tek seferlik iş olur.
- **Tarih, saat ve tekrar tek alandır;** ayrı birleşselerdi tarihi olmayan ama tekrarlayan iş çıkabilirdi.
- **Ne zaman gider:** yazdıktan 2 saniye sonra, Mim’den çıkarken beklemeden. Mim açılınca hemen, açıkken dakikada bir alır. Mim kapalıyken bildirimden bitirilen iş Mim açılınca gider; Dilim 10’da hemen.
- **Çıkıp yeniden girince** arada öbür telefonda kalıcı silinmiş iş, bu telefonda duruyorsa geri gelir.
- **Yeni telefona ayarlardan** yalnız orada dokunulmamış olanlar gelir.
- **Not** en çok 20.000 harftir; daha uzun eski not kısaltılmaz.
- **Saat farkı:** telefonun saati yanlışsa “son değiştiren” şaşar. Sıralama yalnız telefonun saatine bırakılmaz: görülen değişikliğin üstüne yazılan her zaman sonradır, ileri giden saati sunucu düzeltir.
- **Şifreleme** bilinen bir yöntemle (AES-256-GCM) ve iki telefonda da Google’ın BoringSSL kitaplığıyla yapılır; anahtar Keychain ve Keystore’da durur. Kendi yöntemimiz yazılmaz.
- **Şema 5** Dilim 9a ile, **yedek biçimi 2** ortak listelerle (9b) gelir. Eski yedekler yüklenmeye devam eder.
- **İlk eşitleme** parça parça gider, yarıda kalırsa kaldığı yerden sürer. Bitene kadar Ayarlar’da “340 görevden 120’si gönderildi” gibi yazar; Mim o sırada kullanılır.
- **Bütün telefonlarda uyumlu sürüm gerekir.** Ortak liste kullanan kişinin 0.9 sürümlü telefonunda eşitleme durur, görevleri yerinde kalır; yoksa ortak listeye geçen işi silinmiş sanardı. Eski sürüm anlamadığı değişikliği atmaz, saklar ve “Mim’i güncelle” der.
- **Android’e `INTERNET` izni**, iPhone’a anlık bildirim yetkisi ve yeni bir uygulama eklentisi eklenir.

## Yapım sırası

İlk sürümden bu yana en büyük iş bu. İki dilimdir; Dilim 9 da kendi içinde iki PR’a bölünür ve her adım tek başına işe yarar:

1. **Telefon denemesi:** yukarıdaki soru ve anahtarın yeni telefona Google’dan ve iCloud’dan kendiliğinden gelmesi, iki telefonda. Sonucu sana gelir.
2. **Dilim 9a, Hesap ve eşitleme:** [sunucu](../sunucu.md#yapım-adımları), giriş, bütün görevlerin eşitlenmesi, yeni telefon, yedek. Önce bu yapılır, çünkü ortak liste de aynı eşitlemenin üstüne kurulur ve yanlış bir şey olursa yalnız senin telefonunda görülür.
3. **Dilim 9b, Ortak liste:** davet, paylaşma, iki kişinin çakışmaları, ayrılma. “Kim yapacak” henüz yoktur; ortak iş ikinizin de Bugün’ünde durur ve ulaştığı telefonda hatırlatır.
4. **Dilim 10, Aldım:** kim yapacak, haber bildirimleri, Aldım, “henüz ulaşmadı”, Mim kapalıyken hatırlatma. Dilim 9’da değişiklikler Mim açılınca gelir; kapalıyken gelmesi bu dilimdedir.

Dilim 9a gerçek görevlerine dokunduğu için telefonuna kurulmadan önce yedeğin alınır ve ilk deneme boş bir hesapla yapılır.

Ekranlar kodlanmadan önce çizilir ve onaya gelir: giriş, eşitleme durumu, hesap ve telefonlarım, Birlikte kullan, davet, katılma, ortak listenin görünüşü, Kim yapacak, verilen işin üç hâli, bildirimler, ayrılma, Ayarlar.

## Senden gerekecekler

Adımları [hesaplar.md](../hesaplar.md) içindedir:

- Mim için ayrı bir Firebase projesi; bildirimi taşır, Google girişinin ve anahtar yerinin kaydı da ondadır, ücretsiz katmanı yeter.
- Apple geliştirici hesabında Mim’e bildirim, Apple ile giriş ve iCloud yetkisi, eklenti kaydı.
- Mim’in alt alan adı için DNS kaydı.
- Omvila’daki küçük Caddy PR’ına ve sunucudaki her adıma onay.

## Kabul ölçütleri

**Hesap ve eşitleme (Dilim 9)**

- [ ] Giriş yapmayan Mim hiçbir ağ isteği yapmaz ve hiçbir yerde giriş istemez
- [ ] Yeni telefonda girince görevler, listeler, etiketler, alt görevler, tekrarlar, tamamlananlar ve çöp eskisiyle aynı gelir; hatırlatmaları kurulur
- [ ] Yeni telefonda girişten başka hiçbir şey sorulmaz; eski telefon kapalıyken de. Redmi ile iPhone arasında Google ile, iPhone’dan iPhone’a Apple ile denenir
- [ ] Anahtar sunucunun veritabanında, günlüğünde ve isteklerinde geçmez
- [ ] İçinde görev olan telefonda girince hiçbir görev kaybolmaz, aynı adlı liste iki tane olmaz
- [ ] 1.000 görev ilk eşitlemede eksiksiz gider; ortada bağlantı kesilince kaldığı yerden sürer

**Ortak liste (Dilim 9)**

- [ ] Davetten iki telefonda ortak listeye, giriş dahil bir dakikada ulaşılır; parola yazılmaz
- [ ] Hesap silinince sunucuda kişiye ait kayıt kalmaz, görevler telefonlarda durur
- [ ] Sunucudaki kayıtlarda görev adı, not, liste adı ve kişi adı okunamaz; ayrılınca kayıtlar silinir
- [ ] Sunucu kapalıyken Mim’de yazma, bitirme ve hatırlatma eskisi gibi çalışır
- [ ] Ortak olmayan hiçbir liste, görev veya etiket öbür kişinin telefonuna gitmez
- [ ] İki telefon internetsizken yapılan değişiklikler sonra birleşir, iki telefon aynı hâle gelir; tekrarlayan iş iki kez açılmaz
- [ ] Ayrılınca liste iki telefonda da kalır, değişiklik gidip gelmez
- [ ] Önceki bütün testler geçer; 0.8 verisinin üstüne kurulum görev kaybettirmez

**Aldım (Dilim 10)**

- [ ] Öbür telefonda Mim kapalı ve ekran kilitliyken verilen saatli iş, o telefonda zamanında hatırlatır; Redmi’den iPhone’a ve tersine
- [ ] Ulaşmayan iş veren kişide “henüz ulaşmadı” yazar
- [ ] “Belli değil” işi biri alınca öbürüne yeni hatırlatma gelmez (iki telefon internetteyken)
- [ ] Bir hafta kullanımda ikiniz de bildirimden şikâyet etmezsiniz

## Yapana kalan

Bekleyen değişikliklerin ne zaman birleştirileceği, yeniden deneme aralıkları, kod yapısı ve test düzeni.
