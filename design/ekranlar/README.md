# Ekranlar

Tuvaldeki her ekranın 2× görüntüsü. Koyu tema aynı adın sonuna `Koyu` eklenmiş dosyadadır (`Main.png`, `MainKoyu.png`). Ekran 390 genişliktedir.

Turuncu notlardaki davranış kuralları her bölümün altındadır.

## İlk açılış

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Acilis](Acilis.png) | Açılış | 1 |
| [BugunIlk](BugunIlk.png) | Bugün · ilk açılış | 1, örnekler 8, giriş cümlesi 9a |

- Hesap, tanıtım turu ve izin isteği yok; uygulama doğrudan Bugün ekranına gelir.
- İzinler ilk saatli görev kaydedilirken istenir, çünkü nedeni o an bellidir.
- Örneğe dokununca cümle yazma alanına gelir; kaydetmek yine sana kalır. İlk görev kaydedilince örnekler bir daha görünmez.

## Bugün

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Main](Main.png) | Bugün (düğmeler çalışır) | 1 |
| [BugunGeriAl](BugunGeriAl.png) | Bugün · görev tamamlandı | 1 |
| [BugunYarina](BugunYarina.png) | Bugün · yarına alındı | 1 |
| [BugunSilindi](BugunSilindi.png) | Bugün · görev silindi | 1 |
| [BugunUyari](BugunUyari.png) | Bugün · hatırlatma ayarı kapalı | 2 |
| [BugunBitti](BugunBitti.png) | Bugün · bütün işler bitti | 1 |
| [BugunIpucu](BugunIpucu.png) | Bugün · widget ipucu | 8 |
| [BugunBuyuk](BugunBuyuk.png) | Bugün · yazı boyutu 2 kat | 1 |

- Koyu blok tek işi gösterir: önce hatırlatması yanıt bekleyen, sonra en eski geciken, sonra sıradaki saatli, sonra saatsiz. Bloktaki iş listede tekrar etmez.
- Liste sırası: geciken, saatli (saate göre), saatsiz (önceliğe göre).
- Tamamla’ya basınca nokta halkaya oturur, tik çizilir ve sıradaki iş gelir.
- Safran nokta: hatırlatma geldi, yanıt bekliyor.
- Sağa kaydırma tamamlar, sola kaydırma yarına alır. Aynı eylemler görev ekranında düğme olarak da var.
- Geri al 5 saniye durur; ekran okuyucu açıkken 10 saniye.
- Widget ipucu bir kez, beşinci görevden sonra ve ana ekranda widget yoksa çıkar. Uyarı varken bekler.

## Yazma

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Yaz](Yaz.png) | Yazma · boş | 1, mikrofon 8 |
| [YazZaman](YazZaman.png) | Yazma · tarih ve saat | 1 |
| [YazTekrar](YazTekrar.png) | Yazma · tekrarlayan | 3 |
| [YazEtiket](YazEtiket.png) | Yazma · etiket ve öncelik | 1 |
| [YazTarihsiz](YazTarihsiz.png) | Yazma · tarih yok | 1 |
| [YazOrnek](YazOrnek.png) | Yazma · örnekten | 8 |

- Yalnız ad gerekir; simgelerin hiçbiri zorunlu değil. Bilgi verilince simgenin yerini çip alır.
- Tanınan sözcük işaretlenir. İşarete veya çipteki çarpıya dokununca bilgi kalkar, sözcük adda kalır.
- Kaydettikten sonra alan boşalır ve açık kalır. Aşağı kaydırmak kapatır.
- “3 yumurta al” içindeki 3 saat sayılmaz.

## Sesle ekleme

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [YazSes](YazSes.png) | Dinliyor | 8 |
| [YazSesYazi](YazSesYazi.png) | Sözler geliyor | 8 |
| [YazSesSon](YazSesSon.png) | Bitti | 8 |
| [YazSesYok](YazSesYok.png) | Duyulmadı | 8 |
| [YazSesIzin](YazSesIzin.png) | İzin kapalı | 8 |
| [YazSesPaket](YazSesPaket.png) | Türkçe paketi yok (Android) | 8 |

- Boş alanda mikrofona basınca klavye kapanır ve Mim dinler. Sözler yazıldıkça tarih ve saat işaretlenir.
- Susunca kendiliğinden biter; Dinlemeyi bitir hemen bitirir.
- Hiçbir şey kendiliğinden kaydedilmez, Kaydet’e sen basarsın.
- Metne dokununca klavye açılır, yanlış duyulan sözcük düzeltilir. Sağ üstteki mikrofon baştan söyletir.
- Ses telefonda yazıya çevrilir; kaydedilmez, internete gitmez.

## Diğer sekmeler ve listeler

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Gelen](Gelen.png) | Gelen kutusu | 1 |
| [GelenBos](GelenBos.png) | Gelen kutusu · boş | 1 |
| [Yaklasan](Yaklasan.png) | Yaklaşan | 4 |
| [YaklasanBos](YaklasanBos.png) | Yaklaşan · boş | 4 |
| [Listeler](Listeler.png) | Listeler | 4 |
| [Liste](Liste.png) | Liste | 4, iki kişi simgesi 9b |
| [ListeBos](ListeBos.png) | Liste · boş | 4 |
| [ListeDuzenle](ListeDuzenle.png) | Yeni liste (alt sayfa) | 4 |
| [Etiket](Etiket.png) | Etiket | 4 |

- Gelen kutusu yalnız hem tarihsiz hem listesiz görevleri gösterir; rozet sayısı da odur.
- Liste silinince içindeki görevler silinmez, listesiz kalır.
- “Tamamlananlar” ekranı tasarım metninde yoktu; tamamlanan işin görülecek bir yeri olsun diye eklendi.
- Liste ve etiket düzenleme aynı alt sayfadır: ad ve renk; var olanda ayrıca “Sil”.

## Arama, tamamlananlar ve çöp kutusu

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Ara](Ara.png) | Arama · sonuç | 4 |
| [AraYok](AraYok.png) | Arama · sonuç yok | 4 |
| [Tamamlanan](Tamamlanan.png) | Tamamlananlar | 4 |
| [Cop](Cop.png) | Çöp kutusu | 7 |
| [CopBosalt](CopBosalt.png) | Çöpü boşalt (alt sayfa) | 7 |
| [CopBos](CopBos.png) | Çöp kutusu · boş | 7 |

## Görev ayrıntısı

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Gorev](Gorev.png) | Görev | 1 |
| [GorevZaman](GorevZaman.png) | Zaman (alt sayfa) | 1 |
| [GorevTekrar](GorevTekrar.png) | Tekrar (alt sayfa) | 3 |
| [GorevTekrarOzel](GorevTekrarOzel.png) | Özel tekrar (alt sayfa) | 3 |
| [GorevListe](GorevListe.png) | Liste seç (alt sayfa) | 4 |
| [GorevOncelik](GorevOncelik.png) | Öncelik (alt sayfa) | 4 |
| [GorevEtiket](GorevEtiket.png) | Etiketler (alt sayfa) | 4 |
| [GorevBekliyor](GorevBekliyor.png) | Görev · bildirimden açıldı | 2 |

- Kaydet düğmesi yok: değişiklik anında kaydedilir.
- Tarih ve saat seçici her platformun kendi seçicisidir, bu yüzden çizilmedi.
- Ana görev tamamlanınca açık alt görevler de tamamlanır; geri alınca eski hâline döner.
- Erteleme yalnız o seferi kaydırır, tekrarın düzenini değiştirmez.

## Hatırlatma

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Bildirimler](Bildirimler.png) | Bildirimler (metin ve düğmeler) | 2 |
| [KontrolAndroid](KontrolAndroid.png) | Hatırlatma kontrolü · Android (Xiaomi) | 2 |
| [KontrolIphone](KontrolIphone.png) | Hatırlatma kontrolü · iPhone | 2 |
| [KontrolDeneme](KontrolDeneme.png) | Deneme hatırlatması | 2 |
| [KontrolGelmedi](KontrolGelmedi.png) | Deneme gelmedi | 2 |
| [KontrolTamam](KontrolTamam.png) | Hatırlatmalar hazır | 2 |

- Saatli görev üç kez hatırlatır: zamanında, 10 dakika ve 1 saat sonra. Sonrakiler aynı bildirimi yeniler.
- Kontrol ekranı ilk saatli görev kaydedilince açılır. Görev bu sırada zaten kaydedilmiştir.
- “Sonra bakarım” denirse Bugün ekranında uyarı kalır.
- 4. adım yalnız Xiaomi telefonlarda görünür; diğer Android’lerde metin “üç ayar” der. Ayar adları telefon sürümüne göre değişebilir; Redmi Note 15 üzerinde doğrulanacak.

## Haftalık bakış ve ayarlar

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Haftalik](Haftalik.png) | Haftalık bakış | 5 |
| [Ayarlar](Ayarlar.png) | Ayarlar | 5 |
| [AyarBildirim](AyarBildirim.png) | Günlük bildirimler | 5 |
| [AyarGun](AyarGun.png) | Gün bölümleri | 5 |
| [AyarTema](AyarTema.png) | Tema (alt sayfa) | 5 |
| [Yedek](Yedek.png) | Yedek | 7 |
| [YedekYukle](YedekYukle.png) | Yedekten yükle (alt sayfa) | 7 |
| [YedekHata](YedekHata.png) | Yedek · klasöre ulaşılamadı | 7 |

- iPhone’da klasör satırı yoktur; yedek Dosyalar uygulamasındaki Mim klasörüne yazılır.
- Yedek dosyası iki platformda aynıdır.
- Rahatsız Etmeyin ve Odak ayarları Hatırlatma kontrolü içindedir.

## Hesap ve eşitleme

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Giris](Giris.png) | Giriş · Android | 9a |
| [GirisIphone](GirisIphone.png) | Giriş · iPhone | 9a |
| [GirisSuruyor](GirisSuruyor.png) | Giriş sürüyor · Android | 9a |
| [GirisSuruyorIphone](GirisSuruyorIphone.png) | Giriş sürüyor · iPhone | 9a |
| [GirisIzin](GirisIzin.png) | Giriş · Google izni verilmedi | 9a |
| [GirisBirles](GirisBirles.png) | Bu telefonda görev varsa (alt sayfa) | 9a |
| [HesapGidiyor](HesapGidiyor.png) | Hesap · ilk eşitleme | 9a |
| [BugunGeliyor](BugunGeliyor.png) | Bugün · yeni telefonda | 9a |
| [Hesap](Hesap.png) | Hesap | 9a |
| [HesapIphone](HesapIphone.png) | Hesap · yalnız Apple ile girilmiş | 9a |
| [HesapBekliyor](HesapBekliyor.png) | Hesap · internet yok | 9a |
| [HesapTelefon](HesapTelefon.png) | Telefonu çıkar (alt sayfa) | 9a |
| [HesapCikis](HesapCikis.png) | Çıkış (alt sayfa) | 9a |
| [HesapCikisBekliyor](HesapCikisBekliyor.png) | Çıkış · gönderilmemiş değişiklik (alt sayfa) | 9a |
| [HesapSil](HesapSil.png) | Hesabı sil (alt sayfa) | 9a |
| [HesapAcilmadi](HesapAcilmadi.png) | Hesap · anahtar bulunamadı | 9a |
| [HesapSifirla](HesapSifirla.png) | Sıfırdan başla (alt sayfa) | 9a |
| [YedekYukleHesap](YedekYukleHesap.png) | Yedekten yükle · girilmişken (alt sayfa) | 9a |

- Giriş Ayarlar’dan açılır; girmeyen için hiçbir ekran değişmez. 9b’de bir listedeki iki kişi simgesi ve davet bağlantısı da giriş ekranını açar.
- Google ve Apple düğmeleri kendi kurallarındaki görünümde kalır, Mim’in rengine uymaz.
- Giriş sürerken basılan düğmede işaretin yerinde halka döner ve “Giriş yapılıyor” yazar; öbür düğme solar, alttaki açıklama yerinde kalır. Hareket azaltma açıksa halka dönmez.
- Drive iznini Google kendi penceresinde sorar.
- Eşitleme sürerken Mim kullanılır; bittiğinde bildirim göndermez.
- Hesap ekranı bir şey istemez: yalnız durum, telefonlar ve çıkış.
- Ayarlar’daki Hesap satırında girilince “Eşitlendi”, internet yokken “3 bekliyor” yazar.

## Birlikte kullan: davet

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [BirlikteGiris](BirlikteGiris.png) | Önce giriş | 9b |
| [Birlikte](Birlikte.png) | Davet et | 9b |
| [BirlikteInternet](BirlikteInternet.png) | Davet et · internet yok | 9b |
| [DavetBekliyor](DavetBekliyor.png) | Davet gönderildi | 9b |
| [BugunKatildi](BugunKatildi.png) | Davet eden · karşı taraf katıldı | 9b |

- Listenin sağ üstündeki iki kişi simgesi açar. Girilmemişse önce giriş çıkar, sonra kaldığı yerden sürer.
- “Davet bağlantısı gönder” telefonun kendi paylaşma penceresini açar; Mim kimseye mesaj atmaz.
- Ad bir kez sorulur, sonra değiştirilebilir. Karşı taraftan başka kimse göremez.
- Davet beklerken liste eskisi gibi kullanılır. Liste adının altında “Davet bekliyor” yazar.
- Yeniden gönder aynı bağlantıyı gönderir, süresi uzamaz.
- Birlikte kullanım tek kişiyledir.

## Birlikte kullan: katılma

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [DavetSayfasi](DavetSayfasi.png) | Bağlantı · Mim yüklü değilse (tarayıcı) | 9b |
| [KatilGiris](KatilGiris.png) | Davet · önce giriş | 9b |
| [Katil](Katil.png) | Katıl | 9b |
| [ListeKatildi](ListeKatildi.png) | Katılan · liste geldi | 9b |
| [DavetGecmiyor](DavetGecmiyor.png) | Davet artık geçerli değil | 9b |

- Girmeyen telefon hiçbir yere bağlanmaz; bu yüzden davet edenin adı girişten sonra görünür.
- Katıl denmeden hiçbir görev gelmez ve gitmez.
- Katılanda da “Ev” adlı liste varsa ikisi ayrı durur, birleşmez; yoksa kişisel görevler karşıya geçerdi.
- Etiketler kişiseldir: katılan, karşı tarafın etiketlerini görmez.
- Zaten biriyle birlikte kullanan, ikinci daveti kabul edemez; önce bırakması gerektiği yazar.

## Ortak liste

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [ListelerOrtak](ListelerOrtak.png) | Listeler · ortak liste varken | 9b |
| [ListeOrtak](ListeOrtak.png) | Ortak liste | 9b |
| [GorevListeOrtak](GorevListeOrtak.png) | Görevde liste seç (alt sayfa) | 9b |
| [PaylasIkinci](PaylasIkinci.png) | İkinci listeyi paylaş (alt sayfa) | 9b |
| [AyarlarOrtak](AyarlarOrtak.png) | Ayarlar · birlikte satırı | 9b |

- İki kişi simgesi her yerde aynı şeyi söyler: bu görev öbür telefonda da görünür. Yazarken seçilen ortak listenin çipinde de durur.
- Ortak iş ikinizin de Bugün’ünde durur, ikinize de hatırlatır. Biri bitirince öbüründe de biter.
- Değişiklikler Mim açılınca gelir. Kapalıyken gelmesi ve “Kim yapacak” aşağıdaki Aldım bölümündedir.
- Kişisel görevi ortak listeye taşımak onu paylaşır; geri çıkarmak öbür telefondan kaldırır.
- Silinen ortak görev iki telefonun da çöpünde 30 gün durur, ikiniz de geri alabilirsiniz.

## Aldım

Ürün sahibi 2 Ocak 2027’de onayladı; kodda.

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [ListeKim](ListeKim.png) | Ortak liste · kim yapacak | 10 |
| [GorevKim](GorevKim.png) | Kim yapacak (alt sayfa) | 10 |
| [GorevKimBelirsiz](GorevKimBelirsiz.png) | Kim yapacak · belli değil | 10 |
| [GorevVerilen](GorevVerilen.png) | Verdiğin iş | 10 |
| [GorevSana](GorevSana.png) | Sana verilen iş | 10 |
| [GorevAlindi](GorevAlindi.png) | Sana verilen iş · aldın | 10 |
| [YazKim](YazKim.png) | Yazma · ortak liste | 10 |
| [YazKimSecili](YazKimSecili.png) | Yazma · Ayşe yapacak | 10 |
| [BildirimlerOrtak](BildirimlerOrtak.png) | Haber veren bildirimler | 10 |

- Aldım tek şey demektir: bu iş bende. Gördü bilgisi yoktur.
- Kim yapacak yalnız ortak listede ve karşı taraf katılmışken vardır. Seçilmezse belli değildir ve satırda yazmaz.
- Ayşe’deki iş senin Bugün’ünde, Yaklaşan’ında, widget’ında ve özetinde durmaz; listesinde adıyla görünür.
- “Henüz ulaşmadı” iş veya yeni saati öbür telefona varana kadar yazar. Varınca yalnız “Ayşe” kalır.
- Belli olmayan işi almak için Kim yapacak’ta Ben seçilir; öbürüne artık hatırlatmaz.
- Ad, not, alt görev ve yeni eklenen belli olmayan iş bildirim göndermez.
- Alındı ve bitti haberleri Birlikte ekranından kapanır. İş verme ve saat haberi kapanmaz.
- Adlara ek getirilmez.

## Birlikte kullanmayı bırakma

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [Kisi](Kisi.png) | Birlikte kullanılan kişi | 9b |
| [PaylasmaBitir](PaylasmaBitir.png) | Tek listeyi ortaklıktan çıkar (alt sayfa) | 9b |
| [BirlikteBirak](BirlikteBirak.png) | Tamamen bırak (alt sayfa) | 9b |
| [OrtakListeSil](OrtakListeSil.png) | Ortak listeyi sil (alt sayfa) | 9b |
| [BugunAyrildi](BugunAyrildi.png) | Karşı taraf bırakınca | 9b |

- İki taraf da izin istemeden bırakabilir. Kimse öbürünün görevlerini silemez.
- Sunucudaki şifreli ortak kopya silinir.
- Hesabı silmek de bırakmak demektir; o sayfada bu da yazar.
- Çıkış yapmak bırakmak değildir; yeniden girince ortak listeler kaldığı yerden sürer.
- Ortak liste düzenlenirken “Sil”e basınca silme sayfası çıkar. Ad ve renk iki telefonda da değişir.

## Hızlı erişim

| Dosya | Ekran | Dilim |
| --- | --- | --- |
| [HizliAndroid](HizliAndroid.png) | Android | 6, mikrofon 8 |
| [HizliIphone](HizliIphone.png) | iPhone | 6, mikrofon 8 |

- Görev ekle yazma alanını klavye açık, Sesle ekle dinleyerek getirir; amaç 5 saniyede kayıt.
- Mikrofon yalnız orta boy widget’tadır; telefon Türkçeyi cihazında tanıyamıyorsa hiçbirinde çıkmaz.
- Widget’tan görev tamamlanmaz. Göreve dokununca görev açılır.
- Menü ve kilit ekranının çevresini telefon çizer; burada yalnız bizim öğelerimiz var.

## Durum

Dilim 9a’nın ekranları kodda (29 Aralık 2026), telefonda denenmedi; tuvalden farkları [dilim-09a-tasarim-karsilastirma.md](../../docs/dilimler/dilim-09a-tasarim-karsilastirma.md) içindedir ([birlikte.md](../../docs/urun/birlikte.md)). 9b’nin ekranları onaylandı (1 Ocak 2027) ve kodlandı. 10’un ekranları çizildi ve kodlandı (2 Ocak 2027); onay bekliyor.

Dilim 8 kapandı (27 Aralık 2026); tuvalden farkları [dilim-08-tasarim-karsilastirma.md](../../docs/dilimler/dilim-08-tasarim-karsilastirma.md) içindedir ([soyle.md](../../docs/urun/soyle.md)).

Dilim 1 ve 2 kapandı. Dilim 3, 4, 5, 6 ve 7: kod tamam, telefon denemelerinin son adımları bekliyor; tuvalden farkları [dilim-02-tasarim-karsilastirma.md](../../docs/dilimler/dilim-02-tasarim-karsilastirma.md), [dilim-03-tasarim-karsilastirma.md](../../docs/dilimler/dilim-03-tasarim-karsilastirma.md), [dilim-04-tasarim-karsilastirma.md](../../docs/dilimler/dilim-04-tasarim-karsilastirma.md), [dilim-05-tasarim-karsilastirma.md](../../docs/dilimler/dilim-05-tasarim-karsilastirma.md), [dilim-06-tasarim-karsilastirma.md](../../docs/dilimler/dilim-06-tasarim-karsilastirma.md) ve [dilim-07-tasarim-karsilastirma.md](../../docs/dilimler/dilim-07-tasarim-karsilastirma.md) içindedir.
