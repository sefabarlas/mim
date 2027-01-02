# Mim sunucusu

27 Ara 2026 · Durum: **onaylandı** (27 Aralık 2026), 1 Ocak 2027’de Omvila’nın test sunucusuna kuruldu. Davranış [birlikte.md](urun/birlikte.md) içindedir; bu belge arkasındaki sunucuyu anlatır.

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

**Seçilen: test sunucusu** (ürün sahibi, 27 Aralık 2026). Canlıya koymanın kazancı küçük, riski ise yeni açılan işin kendisi. Test sunucusunun eksikleri Mim için dayanılır: dağıtımda birkaç saniyelik kesinti telefonda görünmez, içerik şifreli olduğu için yurt dışında durması da içeriği açmaz.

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
- **Cihaz:** kişinin bir telefonu. Girişte sunucudan aldığı 256 bitlik jetonla konuşur; sunucuda jetonun yalnız özeti durur, telefonda Keychain veya Keystore’da. Başka telefondan **Hesap** içinde iptal edilebilir.
- **Alan:** aynı anahtarla şifrelenen veri kümesi. İki türü vardır: **kişisel** (tek üye, bütün telefonları) ve **ortak** (iki üye). Eşitleme ikisinde de aynı koddur; sunucu yalnız üye sayısını denetler.

Görev ortak listeye taşınınca önce ortak alana aynı kimlikle yazılır, sonra kişiselden silinir. Ortaktan kişisele dönünce yeni kimlik alır; yoksa yarıda kesilen taşımada iki kopya da silinebilirdi. [Bütün kurallar](dilimler/dilim-09b-ortak-liste.md#iki-alanın-kuralları). Ortak işe konan etiket kişisel alanda durur.

## Anahtarlar

Her alanın AES-256 anahtarını onu açan telefon üretir. Kişisel alanınki girişte, ortak alanınki ilk davette oluşur.

**Davet:**

1. Sefa’nın telefonu ortak alanın anahtarını üretir. Anahtarı ikinci bir gizle sarar, sarılı hâlini davetle sunucuya koyar. Davet edenin ve listenin adı da aynı gizle sarılıdır.
2. Gizli, davet bağlantısının `#` işaretinden sonraki kısmındadır. Telefonlar o kısmı sunucuya göndermez.
3. Ayşe’nin telefonu gizliden türeyen bir kanıtla daveti okur, sarılı anahtarı kendisi açar ve Katıl deyince üye olur. Okumak daveti harcamaz.
4. Davet bir kez kullanılır, 24 saatte biter; kullanılınca sarılı anahtar silinir. Sonradan sızan bağlantı işe yaramaz.

**Yeni telefon:** kişisel anahtar kişinin kendi hesabında durur, sunucudan hiç geçmez:

| Giriş | Yeri | Neden |
| --- | --- | --- |
| Google (Android ve iPhone) | Drive’ın [gizli uygulama alanı](https://developers.google.com/workspace/drive/api/guides/appdata) | Yalnız Mim görür, kullanıcının dosyalarına erişim vermez, Google hassas izin saymaz |
| Apple (iPhone) | iCloud’da Mim’in kişiye özel veritabanı (CloudKit) | iPhone’dan iPhone’a kendiliğinden gelir |

- Ortak alanların anahtarı kişisel alanın içinde şifreli durur. Kişisel anahtarı alan telefon ortak listeleri de açar. Kişisel anahtar tamamen kaybolursa ortak liste o hesapta açılamaz; bırakıp yeniden davet edilir.
- Hesapta veri var ama anahtar bulunamıyorsa yeni anahtar **üretilmez**; üretilirse eski görevler bir daha açılamaz. Mim bekler ve durumu söyler.
- Her telefon açılışta anahtarın yerinde olduğuna bakar, yoksa kendindekini koyar. İkinci giriş eklenince anahtar oraya da yazılır.
- Hesap silinince anahtar da o yerlerden silinir.
- Drive izninin ilk girişte ayrı bir pencere açıp açmadığı telefonda denenecek.

Biri ayrılınca ortak alan kapanır. Yeniden bağlanmak yeni alan ve yeni anahtardır; eski anahtarla yeni veri okunamaz.

## Veritabanı

| Tablo | İçinde ne var |
| --- | --- |
| `kisi` | kimlik, oluşma anı |
| `giris` | kişi, sağlayıcı (Google, Apple), numaranın anahtarlı özeti |
| `cihaz` | kimlik, kişi, jeton özeti, platform, bildirim adresi, haberleri istiyor mu, son eşitleme ve son uyandırma anı. Telefonun adı (“Redmi Note 15”) kişisel alanda şifreli durur |
| `giris_sayisi` | giriş için verilen tek kullanımlık sayının özeti, bitiş anı |
| `alan` | kimlik, tür (kişisel, ortak), oluşma anı, son sıra numarası, anahtarın parmak izi, nesil |
| `uyelik` | alan, kişi |
| `ulasti` | alan, cihaz, cihazın hepsini aldığı son sıra |
| `ulasti_kayit` | alan, cihaz, kayıt, sıra: bildirimle tek başına gelen iş. Telefon o sıraya kadar her şeyi alınca silinir; cihaz başına en çok 500 |
| `davet` | numara, alan, kanıtın özeti, sarılı anahtar ve önizleme, bitiş anı, katılan |
| `deger` | alan, kayıt kimliği, alan etiketi, değişiklik zamanı, **şifreli değer**, sıra |
| `bildirim` | hedef cihaz, alan, tür, kayıt, sıra, şifreli içerik, denenme sayısı, sıradaki deneme ve oluşma anı. Gidince silinir |

- `deger` her görevin her alanı için yalnız son değeri tutar. Böylece sen saati, Ayşe adı değiştirince ikisi de kalır ve tablo büyümez.
- Alan etiketi (“ad”, “saat”) de anahtarla karıştırılmıştır; sunucu neyin değiştiğini göremez.
- Kalıcı silinen görevin silindi bilgisi 90 gün durur, sonra kalkar. Daha uzun süre bağlanmamış telefon önce listeyi baştan alır, sonra yeni işlerini ve duran işlerdeki değişikliklerini gönderir; silinmiş iş geri gelmez.
- **İki telefon aynı anda ilk kez girerse** ayrı anahtar üretebilir. İlk yazanın anahtarının parmak izi alana konur; öbürü yazamaz, doğru anahtarı arar. Karışık veri oluşmaz.
- **Nesil**, alanın baştan başladığını telefonlara söyler: sıfırlanınca ve sunucu yedekten dönünce yenilenir. Yenilenmezse eski sıra numaraları yeniden kullanılır ve bir telefon değişiklik atlar.
- Silinen iş, sonradan gelen bir düzenlemeyle yarım geri gelmez. Yedek yükleme veya işi geri taşıma onu bilerek canlandırır.
- 1.000 görev kabaca 10.000 satır eder; iki kişi için küçük bir veritabanıdır.

## İstekler

| İstek | Ne yapar |
| --- | --- |
| `POST /v1/giris/basla`, `POST /v1/giris` | Tek kullanımlık sayıyı verir; belgeyi denetler, jeton verir |
| `POST /v1/ben/giris` | İkinci giriş yolunu ekler; başka bir Mim hesabında kullanılan giriş eklenemez |
| `GET /v1/ben`, `DELETE /v1/ben/cihaz/{c}` | Girişlerini ve telefonlarını listeler; çıkış yapar veya birini iptal eder |
| `PUT /v1/cihaz/bildirim` | `{adres, haber}`: bildirim adresini ve “aldı”, “bitirdi” haberlerinin görünüp görünmeyeceğini yazar. Adres boşsa bildirim gitmez |
| `POST /v1/alan` | Ortak alanı ve ilk daveti birlikte açar; kişi başına en çok bir ortak alan |
| `POST` ve `DELETE /v1/alan/{a}/davet` | Daveti yeniler; kimse katılmadıysa iptal eder |
| `POST /v1/davet/{no}/bak` | Sarılı anahtarı ve önizlemeyi verir, daveti harcamaz |
| `POST /v1/davet/{no}/katil` | Üye yapar, sarılı anahtarı siler |
| `GET /v1/alan/{a}/degisiklik?sonra=N` | N’den sonraki değerler; ortak alanda karşı tarafa neyin ulaştığı (`ulasti`) |
| `POST /v1/alan/{a}/degisiklik` | Değerleri yazar; ortak alanda en çok 50 `bildirimler` ile karşı tarafa bildirim ister |
| `PUT /v1/alan/{a}/ulasti` | `{nesil, sira, kayit?}`: “N’ye kadar hepsini aldım”, kayıt varsa “yalnız bunu aldım”; “henüz ulaşmadı” yazısı buradan kalkar |
| `POST /v1/alan/{a}/sifirla` | Sıfırdan başla: açılamayan kopyayı siler |
| `DELETE /v1/alan/{a}` | Ayrılma: alan ve bütün değerleri silinir |
| `DELETE /v1/ben` | Hesabı ve sunucudaki her şeyi siler |
| `GET /hesap-silme` | Mim’i kaldırmış kişinin girip hesabını sildiği tek sayfa; Play bunu ister |
| `GET /davet/{no}`, `/.well-known/…` | Bağlantıyı Mim’de açar; Mim yoksa ne yapılacağını söyler |
| `GET /saglik` | Çalışıyor mu |

- **Aynı istek iki kez gelirse** sonuç değişmez; bağlantı yarıda kopunca telefon güvenle yineler.
- **Büyük eşitleme parçalanır:** bir istekte en çok 500 değer. Telefon hangi sırada kaldığını bilir, baştan başlamaz.
- **Sıra numarasını sunucu verir,** kimin değerinin geçerli olacağını değişiklik zamanı belirler. Zaman, sunucunun saatinden en çok 5 dakika ileri olabilir; fazlasını sunucu geri çevirir, telefon zamanı düzeltip yeniden gönderir. Saati yanlış telefon hep kazanmasın.
- **Sözleşme sürümlüdür** (`/v1`). Sunucu eski uygulamayı bozmaz, yalnız ekler; çok eski sürüme “Mim’i güncelle” der.

## Bildirim

İki telefona da Firebase üzerinden gider; Mim’in kendi Firebase projesi vardır. Bildirimin içi şifrelidir (en çok 2.400 bayt; uzun not girmez), telefonda çözülür.

| Tür | Kime | Telefonda |
| --- | --- | --- |
| `is` | Karşı üyenin telefonlarına | Görünür, öncelikli |
| `haber` | Karşı üyenin telefonlarına; haberi kapalı olana `sessiz` gider | Görünür, sessiz |
| `sessiz` | Karşı üyenin telefonlarına | Görünmez, öncelikli uyandırır |
| `uyan` | Alanı gören, aynı istekte bildirim almayan bütün telefonlara; kişinin kendi öbür telefonları da | Görünmez, uyandırır |

- **İlk üçünü yazan telefon ister, `uyan` kendiliğinden gider.** Yazan telefona hiçbir şey gitmez. Yinelenen istek veya kaybeden değer bildirim göndermez; kayda yeni bir değer yazılmış olmalıdır.
- **Uyandırma birleşir:** telefon başına en çok bir tane bekler, arası en az 30 saniyedir. İletideki `alan` bekleyenlerden yalnız biridir; uyanan telefon bütün alanlarını eşitler.
- **Kuyruk değerlerle aynı işlemde yazılır,** biri kaydedilip öbürü kaybolmaz. Gönderirken işlem açık tutulmaz. Sunucu o sırada kapanırsa aynı ileti en kötü iki kez gider.
- **Gitmezse** 5 saniyeden 1 saate artan aralıklarla 24 saat denenir, sonra bırakılır. Firebase “bu adres artık yok” derse adres ve bekleyenleri silinir, karşı tarafta “henüz ulaşmadı” yazar.
- **Ulaştı:** telefon aldıkça söyler, sunucu karşı tarafa en ileri telefonunkini gösterir. Eksiği olmayan telefon yazınca onayı kendi yazdığına da ilerler. Nesil değişince bütün onaylar silinir.
- **Anahtar:** `MIM_FIREBASE_ANAHTARI`, hizmet hesabının JSON’unun base64’ü. Boşsa adresler ve onaylar çalışır, kuyruğa bir şey girmez. Bozuksa sunucu açılmaz; hata yalnız değişkenin adını söyler.

Kapalı Mim’in bu bildirimle hatırlatma kurabilmesi denenmeden bilinmiyor; [ilk iş o denemedir](urun/birlikte.md#teknik-kararlar).

## Güvenlik

- Her istek jetonun kişisini bulur ve alanın üyesi mi diye bakar; değilse alan yokmuş gibi yanıtlar.
- IP ve cihaz başına hız sınırı, istek başına en çok 256 KB, alan başına en çok 50 MB.
- **Yeni kayıt kapatılabilir.** İkiniz bağlandıktan sonra kapatılır; adresi bulan biri sunucuyu kullanamaz.
- Günlüğe istek gövdesi, jeton, bildirim adresi ve IP yazılmaz; yalnız hangi istek veya bildirim türü, kaç milisaniye, sonuç kodu.
- Gizli değerler sunucuda `/srv/mim/mim.env` içindedir (izin 600), depoya girmez.
- Bütün paketler ve taban imajlar sürümle sabittir.

Sunucuyu yöneten (sen) teknik olarak ne zaman, ne büyüklükte değişiklik gittiğini görebilir; içeriği göremez.

## Dağıtım, yedek, izleme

- **Dağıtım:** GitHub Actions imajı derler, sen onaylayınca sunucuya çıkar. Sunucudaki anahtar yalnız Mim’in dağıtım komutunu çalıştırabilir, Omvila’ya dokunamaz. Veritabanı geçişleri geriye uyumludur; geri dönüş önceki imajdır.
- **Yedek:** gecelik `pg_dump`, 14 gün. Kaybolsa da telefonlarda tam kopya vardır: sunucu boş açılırsa telefonlar ellerindekini yeniden yükler. Bu yüzden Omvila’daki anlık arşiv burada kurulmaz.
- **İzleme:** `/saglik` adresini Omvila’nın izlemesi yoklar, düşerse e-posta gelir (adres sunucudaki ortam dosyasında durur, Omvila’nın açık deposuna girmez). Telefon bir günden uzun ulaşamazsa ortak listede “Değişiklikler gitmiyor” yazar.

## Testler

- **Sunucu:** gerçek PostgreSQL’e karşı (Testcontainers); sahte, süresi geçmiş veya başka uygulamaya verilmiş giriş belgesi; üye olmayanın erişememesi, davetin iki kez kullanılamaması, aynı isteğin yinelenmesi, silmenin gerçekten silmesi.
- **Telefonlar:** aynı test içinde üç Mim veritabanı (Sefa’nın iki telefonu, Ayşe’ninki) ve gerçek sunucu. Rastgele sırayla yazılan, kopan ve yinelenen değişikliklerden sonra Sefa’nın ikisi aynı olmalı, Ayşe’ninki yalnız ortak listelerde aynı olmalı.
- **Kayıpsızlık:** eşitlemeden önceki ve sonraki görevler tek tek karşılaştırılır; bir tane bile eksilirse test düşer.
- **Ulaştı:** aynı rastgele denemede telefonlar aldıklarını onaylar; hiçbirinin almadığı değer ulaşmış görünmez.
- **Bildirim:** sahte Firebase ve sahte saatle; kopan ağ, geçersiz adres, gönderirken kapanan sunucu, aynı anda silinen alan ve hesap. Gerçek Firebase’e istek gitmez.
- **Okunamazlık:** bilinen bir görev adı yazılır, veritabanının tam dökümünde aranır ve bulunmamalıdır.

## Mağaza kuralları

- **Apple:** hesap gerektirmeyen kısım [girişsiz kullanılabilmeli](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/), hesap uygulama içinden silinebilmeli. Taslak ikisini de karşılar: giriş istemeden bütün Mim çalışır. Hesap silinince Apple girişinin izni de Apple’da kaldırılır; bu, mağaza başvurusundan önce eklenir. iPhone’da Google’ın yanına Apple ile giriş konur (4.8 maddesi; güncel metni mağaza başvurusunda yeniden okunur).
- **Google Play:** hesap [hem uygulamadan hem bir web bağlantısından](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) silinebilmeli. O tek sayfa web sürümü değildir; yalnız Google ile silinir, çünkü Apple ile giren kişi iPhone’dadır ve Mim içinden siler.

## Değerlendirilen yollar

| Yol | Neden seçilmedi |
| --- | --- |
| Omvila’nın API’sine modül olarak eklemek | Mim’in hatası salonları durdurur; Omvila’nın herkese açık deposuna Mim girer; kiracı yapısı Mim’e uymaz |
| Omvila’nın veritabanı sunucusunda ayrı veritabanı | Yedekler karışır: canlıdaki yedek kilitlidir, “sil” denen Mim verisi orada yaklaşık 16 gün daha kalır |
| Yeni telefonda eski telefondan onay, eşin onayı veya kurtarma kodu | Hesabı ele geçiren birini de durdurur, ama kişiye iş çıkarır; kodu kaybeden görevlerini kaybeder. Ürün sahibi 27 Aralık 2026’da istemedi |
| Görevleri veya anahtarını sunucuda tutan klasik arka uç | Yapması en kolayı, Apple’dan Android’e geçiş de sorunsuz olur; karşılığında görevler sunucuda açık durur, KVKK yükü büyür. Bütün görevler eşitleneceği için açık duracak şey de artar. Asıl kazancı web sürümüydü, o da olmayacak |
| E-posta ve kod veya parola ile giriş | E-posta gönderimi, parola yenileme ve kötüye kullanım işi çıkar; tek dokunuştan yavaştır |
| Telefon numarası ve SMS | Her giriş para; numara toplamak gizlilik yükü |
| Girişsiz, yalnız davetle | Daha yalındı; ürün sahibi 27 Aralık 2026’da girişi istedi. Yeni telefon ve hesap silme girişle daha anlaşılır |
| Cloudflare’de küçük taşıyıcı | Bakımı daha az, ama yeni hesap ve yeni bir dil; elde sunucu ve .NET bilgisi varken gerek yok |

## Yapım adımları

1. Sunucuya salt okunur bakış: boş bellek, disk, çalışanlar. Bağlanmadan önce sana sorulur.
2. `sunucu/`: veritabanı, istekler, testler. Yalnız bilgisayarda çalışır. Planı: [Dilim 9a, sunucu](dilimler/dilim-09a-sunucu.md).
3. Omvila’da Caddy PR’ı ve onun dağıtımı.
4. İlk kurulum: alan adı, gizli değerler, yedek ve geri yükleme denemesi. 1, 3 ve 4. adımın planı: [Dilim 9a, kurulum](dilimler/dilim-09a-kurulum.md).
5. Telefon tarafı: önce Dilim 9a, sonra 9b: [yapım sırası](urun/birlikte.md#yapım-sırası).

Sunucuda bir şey değiştiren her adım ayrıca onayını ister.
