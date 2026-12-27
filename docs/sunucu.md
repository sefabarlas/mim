# Mim sunucusu

27 Ara 2026 · Durum: **taslak, onay bekliyor**. Davranış [birlikte.md](urun/birlikte.md) içindedir; bu belge arkasındaki sunucuyu anlatır.

## Görevi

Telefonlar arasında değişiklik taşır, son hâlin şifreli kopyasını tutar ve bildirim gönderir. Görev kuralları (tekrar, tamamlama, hatırlatma, Türkçe çözücü) telefonda kalır; sunucu görevin ne dediğini bilmez.

Üç söz:

1. **Sunucu çökerse Mim çalışır.** Yazmak, bitirmek ve kurulmuş hatırlatmalar sunucu istemez; değişiklikler sırada bekler.
2. **Sunucu okuyamaz.** İçerik telefonda şifrelenir.
3. **Omvila’ya zarar veremez.** Ayrı yığın, ayrı veritabanı, bellek ve işlemci sınırı.

## Nerede çalışır

Omvila’nın iki sunucusu var (kaynak: Omvila deposundaki `canli-ortam.md`, `test-ortami.md` ve compose dosyaları; sunuculara bağlanılıp bakılmadı).

| | Canlı sunucu | Test sunucusu |
| --- | --- | --- |
| Yer | İstanbul | Almanya |
| Güç | 4 çekirdek, 8 GB | 2 çekirdek, 8 GB, 96 GB disk |
| Üstünde | Salonların ve müşterilerinin gerçek verisi; 26 Aralık’ta açıldı | Demo verisi, gerçek müşteri yok |
| Yer var mı | Kapsayıcıların bellek sınırları toplamı 7,25 GB; hepsi dolarsa Mim’e yer kalmaz | Sınır tanımlı değil; ilk iş boş belleğe bakmak |
| Mim sorun çıkarırsa | Salonların randevusu etkilenir | Bir demo aksar |
| Ek masraf | Yok | Yok, yıllığı ödenmiş |

**Önerim test sunucusu.** Canlıya koymanın kazancı küçük, riski ise yeni açılan işin kendisi. Test sunucusunun eksikleri Mim için dayanılır: dağıtımda birkaç saniyelik kesinti telefonda görünmez, içerik şifreli olduğu için yurt dışında durması da içeriği açmaz.

Omvila’nın “test sunucusuna gerçek kişi verisi girilmez” kuralı Omvila’nın kendi verisi içindir; Mim ayrı yığındır. Yine de o belgeye bir satırla yazılır ki kural sessizce delinmiş görünmesin.

**Taşınma kolay tutulur.** Mim mağazaya çıkarsa Türkiye’de kendi sunucusuna geçer: yedek yüklenir, alan adı çevrilir, uygulama değişmez. Omvila’nın canlı sunucusuna geçmek de aynı işlemdir.

## Yerleşim

```
telefon ── https ──► Omvila’nın Caddy’si (80/443)
                        │  Mim’in alan adı
                        ▼
              /srv/mim  (ayrı compose, ayrı ağ)
              ├─ mim-api   .NET 10, tek süreç: istekler + bildirim kuyruğu   en çok 384 MB
              └─ mim-db    PostgreSQL 17, dışarı kapalı                      en çok 384 MB
                        │
                        └──► Firebase ──► Redmi / iPhone
```

- **Kod** Mim deposunda, `sunucu/` klasöründe. Omvila’nın kodu, veritabanı, kullanıcıları ve anahtarları kullanılmaz.
- **Tek ortak nokta Caddy’dir**, çünkü 80 ve 443 onda. Omvila dağıtımı kendi ayar dosyasını her seferinde yeniden yazdığı için Mim’in satırları oraya elle eklenemez, silinir. Çözüm Omvila’da bir kerelik küçük bir PR: Caddy sunucudaki bir ek klasörü de okur ve ortak bir ağa bağlanır. Mim’in kendi dosyası `/srv/mim` içinde kalır.
- **Omvila deposu herkese açık.** O PR’da Mim’in adı ve adresi geçmez.
- **Alan adı:** başlangıçta `omvila.com.tr`’nin bir alt adı yeter. Mim ayrı marka olduğundan mağazadan önce kendi alan adı alınır; uygulama ikisini de tanıyacak biçimde yazılır.

## Kimlik

Giriş Google veya Apple iledir; Mim parola tutmaz, e-posta göndermez. Nasıl göründüğü [birlikte.md](urun/birlikte.md#giriş) içindedir.

1. Telefon sunucudan tek kullanımlık bir sayı alır, Google veya Apple’ın kendi penceresini açar.
2. Dönen kimlik belgesini sunucuya verir. Sunucu imzayı, belgenin Mim için verildiğini, süresini ve sayıyı denetler.
3. Kişiyi belgedeki değişmeyen numaradan ([`sub`](https://developers.google.com/identity/openid-connect/openid-connect)) bulur, yoksa açar ve cihaza kendi jetonunu verir. Bundan sonra Google ve Apple’a gerek kalmaz.

- **Kişi:** rastgele bir kimlik ve bir veya iki giriş yolu. Giriş yolunun yalnız anahtarlı özeti saklanır; belgede e-posta gelse de kaydedilmez. Kişinin adı şifreli durur, sunucu bilmez.
- **Cihaz:** kişinin bir telefonu. Girişte sunucudan aldığı 256 bitlik jetonla konuşur; sunucuda jetonun yalnız özeti durur, telefonda Keychain veya Keystore’da. Başka telefondan **Hesap** içinde iptal edilebilir. Her cihaz bir de açık anahtar bırakır; ortak listenin anahtarı ona bununla sarılıp verilir.
- **Alan:** aynı anahtarla şifrelenen veri kümesi. İki türü vardır: **kişisel** (tek üye, bütün telefonları) ve **ortak** (iki üye). Eşitleme ikisinde de aynı koddur; sunucu yalnız üye sayısını denetler.

Görev kişisel listeden ortak listeye taşınınca bir alandan silinip öbürüne aynı kimlikle yazılır. Ortak işe konan etiket kişisel alanda durur.

## Anahtarlar

Her alanın AES-256 anahtarını onu açan telefon üretir. Kişisel alanınki girişte, ortak alanınki ilk davette oluşur.

**Davet:**

1. Sefa’nın telefonu ortak alanın anahtarını üretir. Anahtarı ikinci bir gizle sarar, sarılı hâlini davetle sunucuya koyar.
2. Gizli, davet bağlantısının `#` işaretinden sonraki kısmındadır. Telefonlar o kısmı sunucuya göndermez.
3. Ayşe’nin telefonu gizlinin özetiyle katılır, sarılı anahtarı alır ve kendisi açar.
4. Davet bir kez kullanılır, 24 saatte biter; kullanılınca sarılı anahtar silinir. Sonradan sızan bağlantı işe yaramaz.

**Yeni telefon:** giriş, cihazı kişiye bağlar ama anahtarı vermez. Alanın anahtarını taşıyan bir telefon onaylayınca anahtarı yeni cihazın açık anahtarıyla sarar, sunucu yalnız taşır. Ortak alan için bu ikinizden birinin telefonu, kişisel alan için yalnız kendi telefonundur. Onaysız cihaz şifreli veriyi bile alamaz. İki ekranda aynı altı rakam görünür; rakamlar açık anahtardan hesaplanır, araya giren sahte bir cihazı ele verir.

Ortak alanların anahtarı kişisel alanda da durur; kişisel anahtarı açılan telefon ortak listeleri de açar.

**Kurtarma:** kendi telefonun kalmadıysa kişisel anahtar iki yoldan açılır. İkisinde de anahtar rastgele bir gizle sarılır ve sarılı hâli sunucuda durur:

- **Kurtarma kodu:** gizli, telefonda bir kez gösterilen koddur; sunucuya gitmez. 128 bitlik rastgele sayıdır, kişi seçmez, bu yüzden denenerek bulunamaz. Yeni kod alınca eskisi geçersiz olur.
- **Ayşe’nin onayı:** gizli Ayşe’nin telefonunda durur, sarılı anahtar sunucudadır ve yalnız Sefa’nın girilmiş cihazına verilir. Ayşe onaylayınca gizli yeni cihaza sarılıp gider. Tek başına ne Ayşe ne sunucu açabilir; ikisi birleşirse açabilir. İzin kapatılınca veya ayrılınca sarılı anahtar silinir.

Biri ayrılınca ortak alan kapanır. Yeniden bağlanmak yeni alan ve yeni anahtardır; eski anahtarla yeni veri okunamaz.

## Veritabanı

| Tablo | İçinde ne var |
| --- | --- |
| `kisi` | kimlik, oluşma anı |
| `giris` | kişi, sağlayıcı (Google, Apple), numaranın anahtarlı özeti |
| `cihaz` | kimlik, kişi, jeton özeti, açık anahtar, platform, uygulama sürümü, bildirim adresi, son görülme günü |
| `alan` | kimlik, tür (kişisel, ortak), oluşma anı, son sıra numarası |
| `uyelik` | alan, kişi |
| `erisim` | alan, cihaz, sarılı anahtar, onay anı, cihazın aldığı son sıra |
| `kurtarma` | kişi, yol (kod, eş), sarılı anahtar |
| `davet` | numara, alan, gizlinin özeti, sarılı anahtar, bitiş anı |
| `deger` | alan, kayıt kimliği, alan etiketi, değişiklik zamanı, **şifreli değer**, sıra |
| `bildirim` | hedef cihaz, şifreli içerik, denenme sayısı, sıradaki deneme anı |

- `deger` her görevin her alanı için yalnız son değeri tutar. Böylece sen saati, Ayşe adı değiştirince ikisi de kalır ve tablo büyümez.
- Alan etiketi (“ad”, “saat”) de anahtarla karıştırılmıştır; sunucu neyin değiştiğini göremez.
- Kalıcı silinen görevin silindi bilgisi 90 gün durur, sonra kalkar. Daha uzun süre bağlanmamış telefon önce kendi yazdıklarını gönderir, sonra listeyi baştan alır.
- 1.000 görev kabaca 10.000 satır eder; iki kişi için küçük bir veritabanıdır.

## İstekler

| İstek | Ne yapar |
| --- | --- |
| `POST /v1/giris/basla`, `POST /v1/giris` | Tek kullanımlık sayıyı verir; belgeyi denetler, jeton verir |
| `POST /v1/ben/giris` | İkinci giriş yolunu ekler |
| `GET /v1/ben/cihaz`, `DELETE /v1/ben/cihaz/{c}` | Telefonlarını listeler; çıkış yapar veya birini iptal eder |
| `PUT /v1/cihaz/bildirim` | Bildirim adresini yeniler |
| `POST /v1/alan`, `POST /v1/alan/{a}/davet` | Alan ve davet açar |
| `POST /v1/davet/{no}/katil` | Üye yapar, sarılı anahtarı verir |
| `POST /v1/alan/{a}/onay/{c}` | Yeni telefona sarılı anahtarı bırakır |
| `PUT`, `GET`, `DELETE /v1/ben/kurtarma/{yol}` | Kurtarma için sarılı anahtarı koyar, verir, siler |
| `GET /v1/alan/{a}/degisiklik?sonra=N` | N’den sonraki değerler |
| `POST /v1/alan/{a}/degisiklik` | Değerleri yazar; istenirse karşı cihaza bildirim kuyruğa girer |
| `PUT /v1/alan/{a}/ulasti` | “N’ye kadar aldım”; “henüz ulaşmadı” yazısı buradan kalkar |
| `DELETE /v1/alan/{a}` | Ayrılma: alan ve bütün değerleri silinir |
| `DELETE /v1/ben` | Hesabı ve sunucudaki her şeyi siler |
| `GET /hesap-silme` | Mim’i kaldırmış kişinin girip hesabını sildiği tek sayfa; Play bunu ister |
| `GET /davet/{no}`, `/.well-known/…` | Bağlantıyı Mim’de açar; Mim yoksa ne yapılacağını söyler |
| `GET /saglik` | Çalışıyor mu |

- **Aynı istek iki kez gelirse** sonuç değişmez; bağlantı yarıda kopunca telefon güvenle yineler.
- **Büyük eşitleme parçalanır:** bir istekte en çok 500 değer. Telefon hangi sırada kaldığını bilir, baştan başlamaz.
- **Sıra numarasını sunucu verir,** kimin değerinin geçerli olacağını değişiklik zamanı belirler. Zaman, sunucunun saatinden 5 dakikadan fazla ilerideyse sunucununkine çekilir; saati yanlış telefon hep kazanmasın.
- **Sözleşme sürümlüdür** (`/v1`). Sunucu eski uygulamayı bozmaz, yalnız ekler; çok eski sürüme “Mim’i güncelle” der.

## Bildirim

İki telefona da Firebase üzerinden gider; Omvila’da çalışan yol budur, kodu örnek alınır ama projesi ayrı açılır. Kişinin kendi öbür telefonuna giden sessizdir, ekranda görünmez. Bildirimin içi şifrelidir (en çok 4 KB; uzun not girmez), telefonda çözülür. Gitmezse artan aralıklarla 24 saat denenir. Firebase “bu adres artık yok” derse adres silinir ve karşı tarafta “henüz ulaşmadı” yazar.

Kapalı Mim’in bu bildirimle hatırlatma kurabilmesi denenmeden bilinmiyor; [ilk iş o denemedir](urun/birlikte.md#teknik-kararlar).

## Güvenlik

- Her istek jetonun kişisini bulur ve alanın üyesi ve cihaz onaylı mı diye bakar; değilse alan yokmuş gibi yanıtlar.
- IP ve cihaz başına hız sınırı, istek başına en çok 256 KB, alan başına en çok 50 MB.
- **Yeni kayıt kapatılabilir.** İkiniz bağlandıktan sonra kapatılır; adresi bulan biri sunucuyu kullanamaz.
- Günlüğe istek gövdesi, jeton, bildirim adresi ve IP yazılmaz; yalnız hangi istek, kaç milisaniye, sonuç kodu.
- Gizli değerler sunucuda `/srv/mim/mim.env` içindedir (izin 600), depoya girmez.
- Bütün paketler ve taban imajlar sürümle sabittir.

Sunucuyu yöneten (sen) teknik olarak ne zaman, ne büyüklükte değişiklik gittiğini görebilir; içeriği göremez.

## Dağıtım, yedek, izleme

- **Dağıtım:** GitHub Actions imajı derler, sen onaylayınca sunucuya çıkar. Sunucudaki anahtar yalnız Mim’in dağıtım komutunu çalıştırabilir, Omvila’ya dokunamaz. Veritabanı geçişleri geriye uyumludur; geri dönüş önceki imajdır.
- **Yedek:** gecelik `pg_dump`, 14 gün. Kaybolsa da telefonlarda tam kopya vardır: sunucu boş açılırsa telefonlar ellerindekini yeniden yükler. Bu yüzden Omvila’daki anlık arşiv burada kurulmaz.
- **İzleme:** `/saglik` adresini Omvila’nın izlemesi yoklar, düşerse e-posta gelir (adres sunucudaki ortam dosyasında durur, Omvila’nın açık deposuna girmez). Telefon bir günden uzun ulaşamazsa ortak listede “Değişiklikler gitmiyor” yazar.

## Testler

- **Sunucu:** gerçek PostgreSQL’e karşı (Testcontainers); sahte, süresi geçmiş veya başka uygulamaya verilmiş giriş belgesi; üye olmayanın ve onaysız cihazın erişememesi, davetin iki kez kullanılamaması, aynı isteğin yinelenmesi, silmenin gerçekten silmesi.
- **Telefonlar:** aynı test içinde üç Mim veritabanı (Sefa’nın iki telefonu, Ayşe’ninki) ve gerçek sunucu. Rastgele sırayla yazılan, kopan ve yinelenen değişikliklerden sonra Sefa’nın ikisi aynı olmalı, Ayşe’ninki yalnız ortak listelerde aynı olmalı.
- **Kayıpsızlık:** eşitlemeden önceki ve sonraki görevler tek tek karşılaştırılır; bir tane bile eksilirse test düşer.
- **Okunamazlık:** bilinen bir görev adı yazılır, veritabanının tam dökümünde aranır ve bulunmamalıdır.

## Mağaza kuralları

- **Apple:** hesap gerektirmeyen kısım [girişsiz kullanılabilmeli](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/), hesap uygulama içinden silinebilmeli. Taslak ikisini de karşılar: giriş istemeden bütün Mim çalışır. iPhone’da Google’ın yanına Apple ile giriş konur (4.8 maddesi; güncel metni mağaza başvurusunda yeniden okunur).
- **Google Play:** hesap [hem uygulamadan hem bir web bağlantısından](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) silinebilmeli. O tek sayfa web sürümü değildir.

## Değerlendirilen yollar

| Yol | Neden seçilmedi |
| --- | --- |
| Omvila’nın API’sine modül olarak eklemek | Mim’in hatası salonları durdurur; Omvila’nın herkese açık deposuna Mim girer; kiracı yapısı Mim’e uymaz |
| Omvila’nın veritabanı sunucusunda ayrı veritabanı | Yedekler karışır: canlıdaki yedek kilitlidir, “sil” denen Mim verisi orada yaklaşık 16 gün daha kalır |
| Görevleri okuyabilen klasik arka uç | Yeni telefonda onay gerekmez, giriş yeter; karşılığında görevler sunucuda açık durur, KVKK yükü büyür. Bütün görevler eşitleneceği için açık duracak şey de artar. Asıl kazancı web sürümüydü, o da olmayacak |
| E-posta ve kod veya parola ile giriş | E-posta gönderimi, parola yenileme ve kötüye kullanım işi çıkar; tek dokunuştan yavaştır |
| Telefon numarası ve SMS | Her giriş para; numara toplamak gizlilik yükü |
| Girişsiz, yalnız davetle | Daha yalındı; ürün sahibi 27 Aralık 2026’da girişi istedi. Yeni telefon ve hesap silme girişle daha anlaşılır |
| Cloudflare’de küçük taşıyıcı | Bakımı daha az, ama yeni hesap ve yeni bir dil; elde sunucu ve .NET bilgisi varken gerek yok |

## Yapım adımları

1. Sunucuya salt okunur bakış: boş bellek, disk, çalışanlar. Bağlanmadan önce sana sorulur.
2. `sunucu/`: veritabanı, istekler, testler. Yalnız bilgisayarda çalışır.
3. Omvila’da Caddy PR’ı ve onun dağıtımı.
4. İlk kurulum: alan adı, gizli değerler, yedek ve geri yükleme denemesi.
5. Telefon tarafı: önce Dilim 9a, sonra 9b: [yapım sırası](urun/birlikte.md#yapım-sırası).

Sunucuda bir şey değiştiren her adım ayrıca onayını ister.
