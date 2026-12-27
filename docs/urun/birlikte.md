# Dilim 9 tasarımı: Birlikte

27 Ara 2026 · Durum: **taslak, onay bekliyor**. Ekranlar ve yapım planı onaydan sonra gelir. Arkasındaki sunucu: [sunucu.md](../sunucu.md).

Bu belge [ilk sürümün](ilk-surum.md) ve [Söyle’nin](soyle.md) üstüne gelen davranışı anlatır. Burada yazmayan her şey eskisi gibidir.

## Amaç

Mim’i iki kişi kullanacak: ürün sahibi ve nişanlısı. Onun sözü: “birbirimizin arasında bir iletişim tarzı bir şey olabilir mi?” Karar: sohbet değil, **iş üzerinden iletişim**. Sohbet için telefonda zaten uygulama var; orada kaybolan şey, konuşulan işin kimde kaldığı.

İki soruya cevap verir: bu iş kimde, ve haberi var mı?

**Başarı:** “Eczaneden ilacı al” işini verirsin, öbür telefonda saatinde hatırlatır, “aldı” yazısını görürsün ve ayrıca mesaj atman gerekmez.

**Başarısızlık:** ortak bir işin iki kişide de “öteki yapıyor” sanılması, ulaşmamış işin ulaşmış görünmesi, birinin öbürünü bildirimle yorması veya kişisel görevlerin öbür telefona sızması.

**Bu dilimde yok:** sohbet ve yorum, ikiden çok kişi, bir işi iki kişiye verme, yazarken “@ad” ile verme, sesle verme, kişinin yerini veya son görülmesini gösterme, kişisel listeleri telefonlar arasında eşitleme. Web sürümü hiç olmayacak (ürün sahibi, 27 Aralık 2026).

## Nasıl kullanılır

Örneklerde sen Sefa’sın, öbür kişi Ayşe.

### Giriş

Giriş yalnız birlikte kullanmak içindir. Mim’in geri kalanı girişsiz çalışır, ilk açılışta giriş ekranı çıkmaz.

- **Android’de Google, iPhone’da Apple veya Google** ile tek dokunuş. Mim parola istemez, e-posta doğrulatmaz.
- Giriş ekranı ne olacağını söyler: “Giriş yalnız ortak listeler içindir. Diğer görevlerin bu telefonda kalır.”
- Ayarlar’da **Hesap** satırı çıkar: neyle girildiği, **Başka giriş ekle**, **Çıkış yap**, **Hesabı sil**. iPhone’dan Android’e geçecek kişi önce Google’ı da ekler.
- **Çıkış:** ortak listeler telefonda durur ama eşitlenmez; yeniden girince kaldığı yerden sürer.
- **Hesabı silme:** sunucudaki her şey silinir, ortak listeler iki telefonda da kişisel liste olarak kalır.

**Yeni telefon:** aynı hesapla girersin. Ortak listenin anahtarı sunucuda olmadığı için Ayşe’nin telefonunda (ya da duruyorsa eski telefonunda) “Sefa yeni bir telefondan girdi” çıkar; iki telefondaki altı rakam aynıysa **Onayla** denir ve listeler gelir. Onay, hesabını ele geçiren birinin görevleri okumasını da önler. Kişisel listeler bugünkü gibi yedekten gelir.

### Bağlanma

1. Listeler’de bir listeyi açar, **Birlikte kullan**’a basarsın. Girmediysen önce giriş çıkar, sonra Mim adını sorar.
2. Bir davet bağlantısı çıkar, istediğin uygulamadan gönderirsin. Tek kullanımlıktır ve 24 saat geçer.
3. Ayşe bağlantıya dokunur, girer, adını yazar, **Katıl** der. İki telefonda da “Ayşe katıldı” / “Sefa ile birliktesin” yazar.

İkinci bir listeyi paylaşmak için yeniden davet gerekmez. Paylaşmadan önce Mim ne olacağını söyler: “Bu listedeki 12 görev Ayşe’nin telefonunda da görünecek.” Tamamlananlar ve çöptekiler gitmez.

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

Yalnız beş durumda, yalnız ilgili kişiye:

| Ne oldu | Kime | Bildirim |
| --- | --- | --- |
| Sana iş verildi veya geri döndü | Sana | “Sefa sana iş verdi” ve işin adı; düğme: **Aldım**. Dokununca görev açılır |
| Sende olan işin günü veya saati değişti | Sana | “Sefa saati değiştirdi”, işin adı ve yeni zamanı |
| Verdiğin iş alındı | Verene | “Ayşe aldı” ve işin adı, sessiz |
| Verdiğin iş bitti | Verene | “Ayşe bitirdi” ve işin adı, sessiz |
| Karşındaki yeni telefondan girdi | Sana | “Sefa yeni bir telefondan girdi”; dokununca onay sorulur |

Başka hiçbir değişiklik (ad, not, alt görev, yeni eklenen “belli değil” işler) bildirim göndermez. Geciken iş için karşı tarafa haber gitmez; Mim kimseyi şikâyet etmez. “Bildirimlerde adı gizle” açıksa işin adı burada da yazmaz. Alındı ve bitti haberleri Ayarlar’dan kapanır. İş verme ve saat değişikliği kapanmaz: iPhone’da kapalı Mim’e iş ancak görünen bir bildirimle ulaşır.

Cümleler ada ek getirmeyecek biçimde kurulur; “Ayşe’ye”, “Sefa’nın” gibi ekleri her ad için doğru üretmek gerekmesin.

### Ayrılma

**Birlikte kullanmayı bırak** iki tarafta da vardır, onay ister, karşı tarafın iznini istemez. Ortak listeler iki telefonda da kişisel liste olarak kalır; kimse öbürünün görevlerini silemez. O andan sonra hiçbir değişiklik gidip gelmez, sunucudaki şifreli kopya silinir. Tek bir listeyi paylaşmaktan çıkarmak da böyledir.

## Neler paylaşılır

| Öbür telefona gider | Telefonunda kalır |
| --- | --- |
| Ortak listedeki görevin adı, notu, tarihi, saati, tekrarı, önceliği, alt görevleri, kim yapacağı, tamamlanması | Ortak olmayan her liste, Gelen kutusu, arama, ayarlar |
| Listenin adı ve rengi, senin yazdığın ad | Etiketler, listelerin sırası, tamamlananların eskisi |

- Kişisel bir görevi ortak listeye taşımak onu paylaşır; geri çıkarmak öbür telefondan kaldırır.
- Etiket kişiseldir: aynı işe ikiniz ayrı etiket koyabilirsiniz. Tekrarlayan işte herkesin etiketi kendi telefonunda sonraki sefere geçer.

## İki kişi aynı işe dokununca

- **Ayrı alanlar birleşir:** sen saati, Ayşe adı değiştirirse ikisi de kalır.
- **Aynı alanda** son değiştiren geçerlidir.
- **Tamamlama** düzenlemeye, **silme** ikisine de üstün gelir. Silinen iş iki telefonun da çöpünde 30 gün durur, ikiniz de geri alabilirsiniz.
- **Tekrarlayan işi ikiniz de bitirirseniz** bir tane sonraki sefer oluşur, iki tane değil.
- **1 saat ve Yarın** işin saatini ikiniz için de değiştirir; iş birdir.
- **İnternet yokken** her şey eskisi gibi çalışır, değişiklikler bağlantı gelince gider.
- **Fazladan hatırlatma olabilir:** “belli değil” bir işi Ayşe bitirdiğinde haber senin telefonuna geç ulaşırsa sana bir kez daha hatırlatabilir. Şüphede hatırlatmak seçildi.
- **“Belli değil” işte söz sınırlıdır:** ekleyenin telefonunda her zaman, öbüründe ancak iş oraya ulaştıysa hatırlatır. Kaçmaması gereken iş bir kişiye verilir.

## Gizlilik

Mim bu dilimde ilk kez internete bağlanır. Sınırı şudur:

- **Birlikte kullanmayan Mim hiçbir yere bağlanmaz.** Kod ve izin uygulamada bulunur, ama giriş yapana kadar tek istek gitmez.
- **Sunucu okuyamaz.** Görevler telefonda şifrelenir, anahtar yalnız girdiğiniz telefonlarda durur; giriş yapmak tek başına anahtarı vermez. Anahtar davet bağlantısının sunucuya gitmeyen kısmındadır.
- **Sunucuda yalnız şifreli kopya durur,** o da yalnız ortak listelerin. Ayrılınca silinir, gecelik yedeklerden de 14 günde çıkar. Görevlerin asıl yeri yine iki telefondur.
- **Hesap en az bilgiyle tutulur:** Google veya Apple’ın verdiği numaranın geri çevrilemeyen özeti. E-posta ve ad sunucuya kaydedilmez.
- **Sunucunun görebildiği:** kimin kiminle ortak liste kullandığı (rastgele kimliklerle), telefonların bildirim adresi, bağlandığı IP ve ne zaman ne büyüklükte bir şey gittiği. Bildirimi taşıyan Google ve Apple da işin adını göremez.
- **Davet bağlantısı anahtardır:** onu ilk açan katılır. Sen “Ayşe katıldı” yazısını görürsün; beklediğin kişi değilse bırakırsın.
- Görev metni günlüğe ve hata raporuna yine yazılmaz. Analitik yoktur.

Bedeli: iki telefon birden kaybolursa anahtar da kaybolur. Giriş yapılsa bile ortak liste sunucudan açılamaz, yedek dosyası gerekir.

**Yedek:** ortak listeler ve kim yapacağı yedeğe girer, anahtar girmez. Yedek yüklenince o telefon ortak listeden ayrılmış olur ve Mim bunu yüklemeden önce söyler; öbür kişinin listesi değişmez. Yeniden bağlanınca aynı görevler çoğalmaz, birleşir; yedeğin eski hâli öbür kişinin yeni değişikliklerinin üstüne yazmaz.

## Yollar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| Sunucusuz: görevi mesajla bağlantı olarak göndermek | Hesap, masraf ve sunucu yok | Tek yönlü; “aldı”, “bitti” ve ortak liste olmaz |
| **Kendi sunucumuz: .NET ve PostgreSQL, Omvila’nın makinesinde ayrı yığın** | [Analizdeki](analiz.md#teknoloji) uzun vadeli yapı; ek masraf yok; bilinen araçlar | Bakımı, yedeği ve güncellemesi bizde |
| Cloudflare’de küçük taşıyıcı | Bakım istemez, [ücretsiz sınırı](https://developers.cloudflare.com/workers/platform/pricing/) yeter | Yeni hesap; ileride yine kendi sunucumuza geçilir |
| Hazır eşitleme: Firebase Firestore | Eşitlemenin çoğu hazır | Görevler Google’da durur; telefonda ikinci bir veritabanı olur, bugünkü düzenle çakışır |
| Hazır eşitleme: Supabase | Tanıdık PostgreSQL | Ücretsiz proje [bir hafta az kullanılınca durur](https://supabase.com/docs/guides/platform/free-project-pausing), sürekli açık kalanı [ayda 25 dolardan](https://supabase.com/pricing) başlar |

Kendi sunucumuzu Omvila’nın makinesinde kurmayı ürün sahibi 27 Aralık 2026’da istedi. Hangi makine olduğu ve içi [sunucu.md](../sunucu.md) içinde; orada onay bekleyen seçim test sunucusudur.

## Teknik kararlar

**İlk iş telefon denemesi.** Bütün dilim tek soruya bağlı: Mim kapalıyken verilen iş, öbür telefonda hatırlatmayı kurabiliyor mu? Atılacak küçük bir uygulamayla Redmi’de ve iPhone’da denenir:

- **iPhone:** görünen bildirim geldiğinde Mim’in küçük bir eklentisi en çok [30 saniye](https://developer.apple.com/documentation/usernotifications/unnotificationserviceextension/didreceive(_:withcontenthandler:)) çalışabilir; şifreyi o çözer. Aynı sürede saatli hatırlatmayı da kurabildiği kesin değil, denenecek.
- **Android:** öncelikli bildirim telefon uykudayken de [hemen iletilmeye çalışılır](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-priority). Redmi’nin pil kısıtlamasıyla denenecek; “Durmaya zorla” ile kapatılan Mim’e, yeniden açılana kadar ulaşmaz.
- İkisi de Firebase üzerinden gönderilir. Deneme için sunucu gerekmez.

**Kurulamazsa B planı:** saati gelen işi sunucu bir kez daha haber verir. Bunun için sunucu işin adını değil ama saatini bilir; gizlilik değiştiği için **önce ürün sahibine sorulur.**

Diğerleri:

- **Temel hazır:** kalıcı kimlik, silindi bilgisi ve alan başına değişiklik zamanı ilk günden yazılıyor. Eklenecek olan, değişikliği gönderip alan parça.
- **Sonraki seferin kimliği** bugün rastgele üretiliyor. Serinin kimliğinden ve gününden hesaplanır olmalı; yoksa iki telefon iki sefer açar. Alt görevleri için de böyle.
- **Saat farkı:** telefonun saati yanlışsa “son değiştiren” şaşar. Sıralama yalnız telefonun saatine bırakılmaz: görülen değişikliğin üstüne yazılan her zaman sonradır, ileri giden saati sunucu düzeltir.
- **Şifreleme** bilinen bir yöntemle (AES-256-GCM) ve platformların kendi kitaplıklarıyla yapılır; anahtar Keychain ve Keystore’da durur. Kendi yöntemimiz yazılmaz.
- **Şema 5, yedek biçimi 2.** Eski yedekler yüklenmeye devam eder.
- **İki telefonda uyumlu sürüm gerekir.** Eski sürüm anlamadığı değişikliği atmaz, saklar ve “Mim’i güncelle” der.
- **Android’e `INTERNET` izni**, iPhone’a anlık bildirim yetkisi ve yeni bir uygulama eklentisi eklenir.

## Yapım sırası

İlk sürümden bu yana en büyük dilim bu. İki parça hâlinde, her parça tek başına işe yarayarak çıkar:

1. **Telefon denemesi:** yukarıdaki soru, iki telefonda. Sonucu sana gelir.
2. **Dilim 9, Ortak liste:** [sunucu](../sunucu.md#yapım-adımları), giriş, davet, paylaşma, eşitleme, çakışmalar, ayrılma, yedek. Bildirim yoktur; değişiklikler Mim açılınca gelir. Bu yüzden “kim yapacak” henüz yoktur; ortak iş ikinizin de Bugün’ünde durur ve ulaştığı telefonda hatırlatır.
3. **Dilim 10, Aldım:** kim yapacak, haber bildirimleri, Aldım, “henüz ulaşmadı”, Mim kapalıyken hatırlatma.

Ekranlar bu belge onaylanınca çizilir ve ayrıca onaya gelir: giriş, hesap, yeni telefon onayı, Birlikte kullan, davet, katılma, ortak listenin görünüşü, Kim yapacak, verilen işin üç hâli, bildirimler, ayrılma, Ayarlar.

## Senden gerekecekler

Hesapları ben açamam. Sırası gelince adımlarını yazarım:

- Mim için ayrı bir Firebase projesi; bildirimi taşır ve Google girişinin kaydı da ondadır, ücretsiz katmanı yeter.
- Apple geliştirici hesabında Mim’e bildirim ve Apple ile giriş yetkisi, eklenti kaydı.
- Mim’in alt alan adı için DNS kaydı.
- Omvila’daki küçük Caddy PR’ına ve sunucudaki her adıma onay.
- GitHub ödeme uyarısının giderilmesi: iPhone’a TestFlight sürümü ve sunucu imajı oradan çıkıyor.

## Kabul ölçütleri

**Ortak liste (Dilim 9)**

- [ ] Davetten iki telefonda ortak listeye, giriş dahil bir dakikada ulaşılır; parola yazılmaz
- [ ] Giriş yapmayan Mim hiçbir ağ isteği yapmaz ve hiçbir yerde giriş istemez
- [ ] Yeni telefonda girince ortak liste, öbür telefondan onaylanınca gelir; onaylanmadan okunamaz
- [ ] Hesap silinince sunucuda kişiye ait kayıt kalmaz, görevler telefonlarda durur
- [ ] Sunucudaki kayıtlarda görev adı, not, liste adı ve kişi adı okunamaz; ayrılınca kayıtlar silinir
- [ ] Sunucu kapalıyken Mim’de yazma, bitirme ve hatırlatma eskisi gibi çalışır
- [ ] Ortak olmayan hiçbir liste, görev veya etiket öbür telefona gitmez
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
