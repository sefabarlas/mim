# Yapım planı: Dilim 9a, telefon tarafı

28 Ara 2026 · @Sefa Barlas · **28 Aralık 2026’da onaylandı, yapılıyor**

> **Kodu yazan ajan için:** görevler sırayla, `superpowers:executing-plans` ile yapılır; biten adımın kutusu işaretlenir.

Bu planın sonunda Google veya Apple ile girersin, görevlerin şifreli olarak hesabına gider ve yeni telefonunda eksiksiz gelir. Girmeyen için Mim bugünkü gibidir ve hiçbir yere bağlanmaz.

**Dayanak:** [Birlikte](../urun/birlikte.md), [Mim sunucusu](../sunucu.md), [sunucuyla sözleşme](dilim-09a-sunucu.md#sözleşme), [ekranlar](../../design/ekranlar/README.md#hesap-ve-eşitleme). Çelişirse bunlar geçerlidir.

**Mimari:** Depolar bugünkü gibi yazar; her yazma, değişen alanı aynı işlemde “bekliyor” diye işaretler. Eşitleyici önce okur ve birleştirir, sonra bekleyenleri şifreleyip gönderir. Ekranlar ve hatırlatmalar yalnız telefondaki veritabanına bakar.

```
depo → veritabanı + degisiklik (bekliyor) → Esitleyici → şifrele → sunucu
sunucu → çöz → birleştir (tek işlem) → veritabanı → ekran, hatırlatma, widget
```

**Teknolojiler:** `webcrypto` 0.6.4, `google_sign_in_platform_interface` 3.1.0 ve iki platform paketi (`google_sign_in_android` 7.2.20, `google_sign_in_ios` 6.4.1). Ağ `dart:io` ile. Kasa, Apple girişi ve iCloud küçük Kotlin ve Swift kanallarıdır.

**Bu planda yok:** ortak liste ve davet (9b); bildirimle eşitleme, “henüz ulaşmadı” (Dilim 10); sunucunun kurulması (ayrı plan, her adımı onay ister).

## Onayınla kesinleşecek kararlar

Tasarımda yazmayan veya tasarımı değiştiren seçimler. İstemediğini söylemen yeter; onaylananlar Görev 1’de [birlikte.md](../urun/birlikte.md)’ye işlenir.

| Soru | Seçilen | Neden |
| --- | --- | --- |
| Değişiklik ne zaman gider? | Yazdıktan 2 saniye sonra; Mim’den çıkarken beklemeden. Mim açıkken dakikada bir, açılınca hemen alır | “Birkaç saniyede yazıp çıkmak” en sık kullanım |
| Mim kapalıyken bildirimden Tamamla dersen? | Mim’i açınca gider. O arada öbür telefonun hatırlatabilir | Kapalıyken göndermek Dilim 10’un işi |
| İki telefonda aynı işin tarihini ve tekrarını ayrı ayrı değiştirirsen? | Son değiştiren geçerli olur, ikisi karışmaz. Tarih, saat ve tekrar tek alan sayılır | Ayrı birleşirse “tarihi yok ama her pazartesi” gibi bozuk iş çıkar |
| Tekrarlayan iş iki telefonda birden biterse? | Tek sonraki sefer oluşur; kimliği biten seferden hesaplanır | Tasarımdaki “seri ve gün” kuralı, ayrı günlerde bitirilince iki sefer açardı |
| Yine de iki açık sefer kalırsa? | Günü ileride olan seride kalır, öbürü tek seferlik iş olur | Hiçbir iş kaybolmaz; bitmiş işi yeniden açınca da kural budur |
| Çıkıp yeniden girersen, arada öbür telefonda kalıcı sildiğin iş? | Bu telefonda duruyorsa geri gelir | Onaylı ekran “Hiçbiri silinmez” diyor; şüphede iş durur |
| Yeni telefona hangi ayarlar gelir? | O telefonda hiç dokunmadıkların | Orada seçtiğinin üstüne yazılmasın |
| Şifreleme nereden? | Tasarımdaki “platformların kendi kitaplıkları” yerine, iki telefonda da Google’ın BoringSSL’i (`webcrypto`). Yöntem aynı: AES-256-GCM | Denenen kod, telefonda çalışan kodun aynısı olur. Ölçüldü: 10.000 değer bu bilgisayarda 0,25 saniye |
| Notun boyu | En çok 20.000 harf | Sunucu tek değerde 64 KB alır |
| Yedek dosyası | Biçimi değişmez; yeni biçim 9b’de gelir | 9a dosyaya yeni bilgi eklemiyor |

**Ekranı çizilmemiş hâller.** Yeni görünüm yok; onaylı ekranlardaki aynı satır ve kart başka yazıyla çıkar.

| Yer | Durum | Yazı |
| --- | --- | --- |
| Ayarlar, Hesap satırı | Girilmemiş · eşitleniyor · anahtar yok · çıkarılmış · sürüm eski · yer doldu | “Giriş yap” · “Eşitleniyor” · “Açılamadı” · “Çıkış yapıldı” · “Güncelle” · “Doldu” |
| Giriş, uyarı kartı | Bağlanamadı | “Eşitleme başlamadı” · “Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.” |
| | Yeni kayıt kapalı | “Eşitleme başlamadı” · “Mim şu an yeni hesap açmıyor.” |
| | iCloud kapalı | “Eşitleme başlamadı” · “iCloud kapalı. Görevlerini açan anahtar orada durur. Telefonun ayarlarından açıp yeniden dene.” |
| | Bu telefon öbüründen çıkarılmış | “Çıkış yapıldı” · “Bu telefon hesaptan çıkarıldı. Görevlerin burada duruyor, eşitlenmiyor.” |
| Hesap, durum satırı | Sunucu yanıt vermiyor | “3 değişiklik bekliyor” · “Sunucuya ulaşılınca gönderilir” |
| | Sürüm çok eski | “Mim’i güncelle” · “Bu sürüm artık eşitlenmiyor. Görevlerin bu telefonda duruyor.” |
| | 50 MB doldu | “Hesabın doldu” · “Yeni değişiklikler gitmiyor. Çöpü boşaltırsan yer açılır.” |
| Hesap, Google’ı da ekle | O Google başka Mim hesabında | “Bu Google hesabı başka bir Mim hesabında.” |

Google veya Apple penceresini kapatmak hata sayılmaz, yazı çıkmaz.

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- **Girilmeden tek ağ isteği gitmez;** testler `HttpOverrides` ile bunu denetler.
- Jeton, anahtar, kimlik belgesi, e-posta, görev metni ve sunucu adresi günlüğe, hata raporuna ve depoya yazılmaz.
- Adres `https` değilse istek gitmez; tek istisna, denemede `localhost`.
- Anahtar yalnız hesapta veri yokken üretilir. Veri varken anahtar bulunamazsa Mim bekler.
- Eşitleme hatası yazmayı, bitirmeyi ve hatırlatmayı durdurmaz.
- Gerçek görevlerin olduğu telefona, Görev 13’teki sıra bitmeden kurulmaz.

## Özellikle denenecek durumlar

1. **“Bu telefondan sil” diyerek çıkmak:** görevler hesapta kalır. Silme bilgisi sunucuya giderse bütün telefonlar boşalır (Görev 9).
2. **Google’ın telefon yedeğinden dönen Mim:** veritabanı geri gelir, kasa gelmez. Eski eşitleme bilgisiyle devam etmez, girilmemiş sayılır (Görev 9). Mim’i silip yeniden kuran iPhone’da tersi: kasa durur, veritabanı boştur.
3. **Gönderirken aynı işi yeniden değiştirmek:** yanıt gelince yeni değişiklik “gitti” sayılmaz (Görev 6).
4. **Eşitlerken bildirim düğmesine basmak:** iki bağlantı aynı anda yazar, ikisi de kaybolmaz (Görev 6).
5. **Yeni telefonda gelen saatli işler:** bildirim izni verilmemişse Bugün’deki uyarı görünür, sessiz kalınmaz (Görev 11).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/gorev/data/veritabani.dart`, `depo.dart` | Şema 5, değişiklik işareti |
| `lib/features/esitleme/domain/alanlar.dart` | Eşitlenen alanların tek listesi; sütun ile alan eşleşmesi |
| `…/domain/deger.dart`, `sifreleme.dart` | Değerin biçimi; anahtar türetme, şifreleme |
| `…/domain/birlestirme.dart` | Birleştirme kuralları; veritabanı bilmez |
| `…/domain/esitleme_hali.dart` | Ekranların gördüğü hâl |
| `…/data/sunucu.dart` | Sözleşmenin istekleri ve hataları |
| `…/data/birlestirici.dart` | Geleni veritabanına işler, bekleyenleri toplar |
| `…/data/esitleyici.dart` | Okuma, gönderme, hata ve yineleme |
| `lib/features/hesap/data/kasa.dart`, `kimlik.dart`, `anahtar_yeri.dart` | Güvenli saklama; Google ve Apple; Drive ve iCloud |
| `lib/features/hesap/data/hesap.dart` | Giriş, çıkış, silme, ikinci giriş, sıfırlama |
| `lib/features/hesap/presentation/` | Giriş, Hesap ve alt sayfaları |
| `lib/app/esitleme_bekcisi.dart` | Ne zaman eşitleneceği |
| `android/…/mim/HesapKanali.kt`, `ios/Runner/HesapKanali.swift` | `mim/hesap` kanalı |
| `sunucu/test/…/TelefonDenemesi.cs` | Gerçek sunucuyu açıp Dart denemesini çalıştırır |
| `test_sunucu/` | Gerçek sunucuya karşı Dart testleri |

## Veri kuralları

### Tablolar (şema 5)

```
degisiklik (tur, kayit, alan, zaman ms, bekliyor, silindi null, hazir blob null)  anahtar: kayit + alan
esitlenen  (kayit)                      sunucuya ulaştığı bilinen kayıtlar
cihaz      (kimlik, ad)                 hesaptaki telefonların adları
yabanci    (kayit, etiket, zaman, veri) bu sürümün tanımadığı alanlar
hesap      (tek satır: cihaz, alan, nesil, iz, sira, durum, son_esitleme, girisler)
```

- `degisiklik` artık günlük değil, alan başına tek satırdır. `alan` boşsa satır kaydın işaretidir: `silindi` 1 ise kalıcı silindi, 0 ise canlandı.
- `hazir`, gönderilmiş ama yanıtı gelmemiş şifreli değerdir; yineleyince aynı baytlar gider. Alan yeniden değişince veya zamanı düzeltilince boşalır.
- Yeni tablolar yedek dosyasına girmez. `hesap` ayrı tablodur; `ayar`’a yazılsaydı her eşitleme hatırlatmaları yeniden kurdururdu.

### Alanlar

| Tür | Alanlar |
| --- | --- |
| `liste` | ad, renk, sira |
| `etiket` | ad, renk |
| `gorev` | ad, not, sira, oncelik, liste, etiketler (kimlikler, sırasıyla), tamamlanma, silinme (çöp), **zaman** (tarih, saat, tekrar, seri, seri_tarih, seri_saat birlikte) |
| `alt_gorev` | gorev, ad, sira, tamamlanma |
| `cihaz` | ad (“Redmi Note 15”) |
| `ayar` | tercihler (yedeğe giren ayarlar, tek değer) |

Gönderme sırası tablodaki sıradır; bağlanılan kayıt her zaman önce gider.

### Şifreleme

- Alan anahtarı 32 rastgele bayt. HKDF-SHA256 ile üç değer türetilir: `mim/1/veri` (AES-256-GCM), `mim/1/etiket` (HMAC-SHA256), `mim/1/iz` (32 bayt; sözleşmedeki `iz`).
- `etiket` = HMAC(`gorev/ad`), ilk 16 bayt. `kayit` = UUID’nin 16 baytı; `ayar` kaydınınki HMAC(`kayit/ayar`), ilk 16 bayt.
- `veri` = `0x01` · 12 bayt rastgele IV · şifreli JSON · 16 bayt doğrulama.
- Ek doğrulanan veri: alan kimliği · `kayit` · `etiket` · `zaman` (8 bayt, büyük uçlu). Sunucu bir değeri başka işe veya başka zamana taşıyamaz; taşırsa açılmaz.
- Açılamayan tek değer atlanır ve `yabanci`’da saklanır; öbür işler durmaz.

### Birleştirme

Gelenler tek işlemde, şu sırayla işlenir:

1. Sözleşmenin 4–9. kuralları. Aynı alanda bekleyen değişiklik varsa zamanı büyük olan kalır; eşitse gönderince sunucu kazananı söyler. Sunucuya hiç ulaşmamış bir kaydın başka telefonda silindiği öğrenilirse kayıt durur ve geri döner.
2. Zorunlu alanı (ad; alt görevde ana görev) eksik kayıt tabloya yazılmaz, `yabanci`’da bekler.
3. **Aynı adlı** iki liste veya etiket (bugünkü Türkçe karşılaştırma) birleşir: kimliği küçük olan kalır, görevler ona geçer, öbürü silinir.
4. Listesi silinmiş görev listesiz kalır; silinmiş etiket görevden düşer; ana görevi silinmiş alt görev silinir.
5. Bir seride birden çok açık iş varsa `seri_tarih`’i büyük olan (eşitse kimliği büyük olan) seride kalır, öbürleri tek seferlik olur.

3, 4 ve 5’in yazdığı değişikliğin zamanı bilinen zaman + 1’dir. Her telefon aynı sonucu aynı zamanla yazar; telefonlar birbirini sonsuza kadar düzeltmez.

## Görev 1: Şema 5 ve değişiklik işareti

**Sonuç:** Eski veri kayıpsız geçer; her yazma, neyin gönderileceğini söyler.

**Verdiği:** `Depo.kaydet(String tur, String kayit, List<String> sutunlar)` (sütunu alana çevirir), `Depo.kaldirildi(String tur, String kayit)`; `alanlar.dart` içinde `alanAdi(tur, sutun)`.

- [x] `birlikte.md`: onaylanan kararlar; “sonraki seferin kimliği”, “şifreleme” ve “yedek biçimi” satırları
- [x] Test yaz: 1–4. sürümden geçiş; `degisiklik` satırları alan başına en yeni zamana iner; satırı kalmamış kaydın `silinme`’si silindi işareti olur; görev, liste, etiket ve alt görevler birebir aynı
- [x] Test yaz: aynı alana iki yazma tek satır; ikincinin zamanı, saat geri alınsa bile en az birincininki + 1
- [x] Test yaz: `gorevKaldir`, `listeSil`, `etiketSil` ve alt görev silme yalnız silindi işareti bırakır; geri alınca işaret canlandı olur ve bütün dolu alanlar bekler
- [x] Test yaz: şemadaki her sütun ya `alanlar.dart` içindedir ya da eşitlenmeyenler listesindedir; yeni sütun unutulursa test düşer
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/gorev test/features/cop test/features/yedek`. `degisiklik` satırlarını sayan eski testler yeni anlama uydurulur, silinmez
- [x] `fvm dart run drift_dev schema dump`, geçiş test şemaları
- [x] Commit: `feat(veri): şema 5, alan başına değişiklik işareti`

## Görev 2: İki telefonda aynı çıkan kimlik ve sıra

**Verdiği:** `sonrakiKimlik(String seri, String bitenKimlik)` = UUID v5(`seri/bitenKimlik`). Alt görevde de aynı seri, biten alt görevin kimliğiyle.

`seri` sunucuya yalnız şifreli gider; sunucu iki seferin aynı işin devamı olduğunu hesaplayamaz.

- [x] Test yaz: aynı veriyle başlayan iki veritabanında, ayrı günlerde bitirilen işin sonraki seferi ve alt görevleri aynı kimliği alır
- [x] Test yaz: bitir, geri al, yeniden bitir: tek sonraki sefer, işareti canlandı
- [x] Test yaz: `sira`’sı eşit iki görev ve iki alt görev her listede kimlik sırasında durur
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/gorev`
- [x] Commit: `feat(gorev): sonraki seferin kimliği biten seferden gelir`

## Görev 3: Şifreleme

**Verdiği:** `Sifreleme.kur(Uint8List anahtar)`; `Uint8List iz`; `Uint8List etiket(String tur, String alan)`; `Future<Uint8List> sifrele(DegerYeri yer, Object? deger)`; `Future<Object?> coz(DegerYeri yer, Uint8List veri)`, açılamazsa `AcilamadiHatasi`; `typedef DegerYeri = ({Uint8List alan, Uint8List kayit, Uint8List etiket, int zaman})`.

- [x] Test yaz: sabit anahtarla sabit çıktılar `test/features/esitleme/ornekler/sifreleme.json` içinde; Dilim 10’daki Kotlin ve Swift aynı dosyayla denetlenecek
- [x] Test yaz: aynı değer iki kez şifrelenince baytlar ayrı; `alan`, `kayit`, `etiket`, `zaman` veya tek bayt değişince açılmaz
- [x] Test yaz: hata nesnesinde anahtar ve metin yok
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme/sifreleme_test.dart`
- [ ] İki platformda yayın derlemesi: `fvm flutter build apk --release` (deneme imzası), `fvm flutter build ios --release --no-codesign`. Paket boyunun farkını buraya yaz. 28 Aralık 2026: ikisi de derlendi, ama kitaplık yalnız kullanılan işlevleriyle pakete giriyor ve uygulama şifrelemeyi henüz hiçbir yerden çağırmıyor. Görev 10 ile yeniden derlenip kitaplığın girdiği ve telefonda çalıştığı görülecek
- [x] Commit: `feat(esitleme): şifreleme`

## Görev 4: Birleştirme

**Yapılırken değişen:** Görev 5’ten sonra yapıldı, çünkü testleri sahte sunucudan geçiyor. Kurallar veritabanı bilmeyen `domain/birlestirme.dart` içindedir; `Birlestirici` bütün veriyi bir işlemde okur, yalnız farkı yazar.

**Verdiği:** `Birlestirici(Veritabani, Sifreleme, {cihaz, simdi})`: `Future<bool> isle(List<GelenDeger>, {required bool tamKopya, required int sira})`, `Future<Paket> bekleyenler({int enCok = 500, int enCokBayt = 200000})`, `Future<void> gonderildi(Paket, List<GelenDeger> gecersiz)`, `Future<void> hepsiBeklesin()`, `Future<void> saatiDuzelt(int simdi)`, `Stream<int> bekleyenSayisi()` (kayıt sayısı).

- [x] Test yaz: her türün her alanı bir telefondan öbürüne aynen geçer; boşaltılan alan boş gelir
- [x] Test yaz: birleştirme kurallarının 1–5’i için ayrı ayrı testler; her birinin sonunda iki telefon aynı ve gönderecek bir şey kalmamış
- [x] Test yaz: tanınmayan etiket `yabanci`’da durur; onu tanıyan sürüm açılınca işlenir
- [x] Test yaz: `tamKopya` ile gelmeyen eşitlenmiş kayıt gider, hiç eşitlenmemiş olan durur
- [x] Test yaz: bir kaydın değerleri iki pakete bölünmez; tek kayıt sınırı aşarsa canlandırma ilk pakettedir
- [x] Test yaz: `gonderildi`, gönderildikten sonra yeniden değişmiş alanı bekler bırakır
- [x] Test yaz: `hepsiBeklesin` işareti olmayan eski alana, kaydın kimliğindeki oluşma anını verir; şimdiki zamanı verseydi eski iş hesaptaki yenisini ezerdi
- [x] Test yaz: `ayar` yalnız o telefonda hiç yazılmamışsa alınır
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme/birlestirici_test.dart`
- [x] Commit: `feat(esitleme): birleştirme kuralları`

## Görev 5: Sunucu istemcisi

**Verdiği:** `Sunucu(Uri adres, HttpClient, {String? jeton})`: `girisBasla`, `gir`, `ben`, `girisEkle`, `cihazSil`, `hesapSil`, `oku`, `yaz`, `sifirla`. Hatalar `sealed class SunucuHatasi`: sözleşmedeki her `kod` için bir tür ve `Ulasilamadi({required bool internetYok})`. Testler için `SahteSunucu`: sözleşmenin 1–8. kurallarını bellekte uygular; yanıt kaybettirebilir, saatini kaydırabilir.

- [x] Test yaz: sözleşme tablosundaki her hata doğru türe çevrilir; tanınmayan `kod` ve bozuk gövde `Ulasilamadi` olur
- [x] Test yaz: `Retry-After` okunur; istek 20 saniyede düşer; yönlendirme izlenmez; `http` adresi `localhost` değilse istek gitmez
- [x] Test yaz: `SunucuHatasi` metninde adres, jeton ve gövde yok
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme/sunucu_test.dart`
- [x] Commit: `feat(esitleme): sunucu istemcisi`

## Görev 6: Eşitleyici

**Verdiği:** `Esitleyici`: `Future<void> esitle()` (süren varsa bitince bir kez daha çalışır), `ValueListenable<Etkinlik> etkinlik`; ekranın hâli `esitlemeHali(...)` ile hesap satırından, bekleyen sayısından ve etkinlikten çıkar. `EsitlemeHali`: `Cikarildi`, `Geliyor`, `Gidiyor(int giden, int toplam)`, `Esitlendi(DateTime an)`, `Bekliyor(int sayi, {bool internetYok})`, `Acilamadi`, `SurumEski`, `Doldu`.

Sıra: oku (bitene kadar biriktir), işle, gönder (bekleyen bitene kadar), `onceki` tutmadıysa yeniden oku. Şifreleme işlemin dışında, veritabanı yazması tek işlemde yapılır.

- [x] Test yaz: 1.000 görevlik ilk gönderim; ortada bağlantı kopunca, yeni bir `Esitleyici` kaldığı paketten sürer
- [x] Test yaz: yanıtı kaybolan istek yinelenmez; önce okunduğu için ulaştığı görülür. Ulaşmadıysa birebir aynı baytlarla yinelenir
- [x] Test yaz: `bastan`, `geride`, `saat_ileri`, `anahtar_farkli`, `cok_buyuk`, `alan_dolu`, `giris_gerekli`, `guncelle`, `yavasla` sözleşmedeki gibi davranır; hiçbirinde görev eksilmez
- [x] Test yaz: `alan_dolu` iken bekleyen silmeler tek başına gider
- [x] Test yaz: okuma ile işleme arasında ve gönderme sırasında başka bağlantı yazar; değişikliği sonraki turda gider
- [x] Test yaz: `RastgeleSirayla`: üç telefon, tur başına 150 adım: ekle, düzenle, bitir, yeniden aç, sil, çöpü boşalt, geri al, liste ve etiket birleştir, yedek yükle, yanıtı kaybet, saati kaydır, 100 gün kapalı kal, sıfırla. Sonda üçünün yedek verisi birebir aynı, sıfırlanmayan turda kaybolan iş yok, gönderecek bir şey kalmamış. Süre 60 saniyenin altında; düşen turun tohumu yazılır
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme`. Rastgele deneme ilk seferde geçerse birleştirmenin 5. kuralını kapatıp düştüğünü gör, geri al
- [x] Commit: `feat(esitleme): eşitleyici`

**Rastgele denemenin bulduğu ve düzeltilen dört hata** (28 Aralık 2026, 1.250 tur):

1. Bir telefonda “Tamamla, geri al” yapılıp eşitlenmezse, eski silme öbür telefonda sonradan açılan aynı seferi siliyor, seri sessizce bitiyordu. Bekleyen silmeden yeni açılmış hesaplanan kimlikli kayıt artık durur; eksik alanları için her şey bir kez sıfırdan okunur.
2. Gönderilmeden silinip yeniden açılan kaydın sunucudaki eski alanları (ör. “tamamlandı”) geri geliyordu. Canlanan kayıt boş alanlarını da gönderir.
3. Silinen alt görev, liste veya etiketi başka telefon geri getirdiyse “Geri al” hata veriyordu.
4. Kalkan seferi başka telefon geri getirdiyse yeniden açmanın geri alınması hata veriyordu.

## Görev 7: Gerçek sunucuyla deneme

**Sonuç:** Aynı rastgele deneme `SahteSunucu` yerine gerçek sunucuya karşı da geçer; sahtenin doğruluğu böyle kanıtlanır.

**Yapılırken değişen:** ayrı bir deneme sunucusu projesi yok. Sunucunun test projesindeki `TelefonDenemesi`, gerçek PostgreSQL ile bir bağlantı noktası açar ve Dart denemesini kendisi çalıştırır. `/deneme` yolları yalnız o testin içindedir, imaja giremez.

- [x] `test_sunucu/`: Görev 6’daki rastgele deneme, gerçek `HttpSunucu` ile. Sahte sunucuyla aynı sonucu verdi: 72 tur, ilk seferde
- [x] Bilinen görev adı, notu, alt görevi ve etiketi öbür telefonda okunur; `pg_dump` çıktısında düz veya onaltılık hâliyle yoktur
- [x] `tool/esitleme-denemesi.sh`: 12 turla yarım dakika; `MIM_TOHUM` ve `MIM_TUR` ile uzatılır
- [x] `ci.yml`: `sunucu` işine eklendi; normal `flutter test` ve `dotnet test` bunu çalıştırmaz
- [x] Commit: `test(esitleme): gerçek sunucuyla rastgele deneme`

## Bağımsız inceleme (28 Aralık 2026)

Görev 1–7 yeni bir gözle incelendi. Hepsi önce düşen bir testle gösterildi, sonra düzeltildi:

- **Şema geçişi yarıda kesilirse Mim bir daha açılmıyordu**; güncellemeden sonra arka plan ile uygulama aynı anda açınca da çakışıyordu. Geçiş artık tek işlemdir ve sürümü yazma sırası alındıktan sonra okur.
- **Uzun kapalı kalan telefonun çöp temizliği, başka telefonda geri getirilmiş işi siliyordu.** Süre dolunca yapılan silmenin anı artık çöpe atıldığı andır; geri getirme ondan yenidir ve kazanır. Çöpü elle boşaltmak eskisi gibi her düzenlemeyi yener.
- “Tamamla, geri al” sonrasında öbür telefonda açılan seferin alt görevleri siliniyordu.
- Silinip geri getirilen işe veya listeye eklenenler, silmesi bekleyen telefon yüzünden kayboluyordu.
- Saat düzeltmesi, görülmüş bir değişikliğin üstüne yazılanı ondan eskiye çekebiliyordu; sözleşmenin `saat_ileri` satırı da düzeltildi.
- Aynı etiketi iki kez taşıyan veya aralığı 999’u aşan tekrar içeren değer artık kabul edilmez, saklanır.
- İlerlemeyen okuma durur; küçük pakette sığmayan not arkasındakileri durdurmaz; tanınmayan hesap durumu eşitlemeyi düşürmez.

Rastgele deneme artık çöp temizliğini de yapıyor, alt görevlerin ve geri getirilen işlerin kalmasını da denetliyor: 760 tur, gerçek sunucuyla 50 tur.

Ertelenenler; hiçbiri şimdiki sunucuyla ve doğru anahtarla olağan kullanımda görülmez:

- [x] Görev 10’da: `Retry-After` ve saat geri alınınca bekleme süresine üst sınır; `gecersiz_istek` her tetikte yinelenmesin
- [x] Görev 10’da: hesap doluyken silmeler de `cok_buyuk` alırsa paket küçülsün
- [ ] Görev 13’te: çok yavaş bağlantıda ilk indirme 20 saniyelik sınıra takılıp baştan başlıyor mu; 5.000 kayıtla birleştirme telefonda ne kadar sürüyor
- [x] Adı açılamayan işin alt görevleri: siliniyordu, saklanmalı. 1 Ocak 2027: her şey baştan okunurken telefon bildiği adı bırakıyordu; işin kendisi de, gönderilmemiş notu ve listesi de gidiyordu. Artık bilinen adla durur, açılan yeni ad gelince değişir

## Görev 8: Kasa, kimlik ve anahtar yeri

**Verdiği:** `Kasa` (`oku`, `yaz`, `sil`; içeriği `{cihaz, jeton, anahtar, googleHesabi}`), `Kimlik` (`google(String sayi)`, `apple(String sayi)` → `Belge?`; vazgeçilirse `null`), `AnahtarYeri` (`bul(iz)`, `koy(anahtar)`, `sil()`; Drive ve iCloud için iki tane). Hepsinin sahtesi `test/yardimci/sahte_hesap.dart` içinde.

- **Kasa:** Android’de Keystore anahtarıyla şifreli dosya, iPhone’da Keychain (`AfterFirstUnlockThisDeviceOnly`). İkisi de telefon yedeğine girmez.
- **Google:** paketin üst katmanı tek kullanımlık sayıyı uygulama ömründe bir kez alıyor; sunucu her girişte yenisini ister. Bu yüzden platform arayüzü doğrudan kullanılır, `init` her girişten önce yeni sayıyla çağrılır. Sürümler sabittir.
- **Drive:** gizli uygulama alanında anahtar başına bir dosya; adı `iz`’in başını taşır. Yazınca geri okunup karşılaştırılır. Hesapta veri yokken birden çok anahtar varsa en eskisi alınır.
- **iCloud:** kişiye özel CloudKit veritabanında, `encryptedValues` içinde. Yükleme ayarında (`ios/ExportOptions.plist`) ortam Production’dır: geliştirme ortamına konan anahtar mağaza sürümünde bulunamazdı.
- **iPhone’da Google:** paket Drive’ı hesaba göre seçmez, telefonda açık olan oturumu kullanır; ağ yokken de izin yokmuş gibi yanıt verir. Mim önce açık oturuma bakar: başka hesabınsa kullanmaz, bakamıyorsa “ulaşılamadı” der.
- **Keychain uygulama silinince boşalmaz.** Yeniden kurulan Mim’de kasa dolu, `hesap` satırı boş olur; Görev 9’daki “ikisi tutmuyorsa temizlenir” kuralı bunu da kapsar.
- E-posta yalnız kasada durur; Drive’ı doğru hesapla sessizce açmak için gerekir, hiçbir yere gönderilmez.

- [x] Test yaz: iki dosyadan `iz`’e uyanı bulunur; hiçbiri uymuyorsa `null`; bozuk dosya atlanır; aynı anda koyan iki telefon tek anahtarda anlaşır
- [x] Test yaz: Drive izni verilmezse sonuç “izin yok”, ağ koparsa “ulaşılamadı”; ikisi karışmaz
- [x] Kotlin ve Swift testleri: kasa yazıp okur, bozuk kasa boş sayılır
- [x] Emülatör ve simülatör: kasa, uygulama yeniden açılınca durur (28 Aralık 2026). Google ve iCloud gerçek hesap ister, Görev 13’tedir
- [x] Commit: `feat(hesap): kasa, Google ve Apple girişi, anahtar yeri`

**Bağımsız inceleme (28 Aralık 2026):** yedi bulgu, hepsi düşen testle gösterilip düzeltildi; ikisi yalnız yerel kodda, gerçek hesapla Görev 13’te denenir (iCloud’un 20 saniye sınırı, Android’de Drive penceresini kapatmak). Öne çıkanlar:

- Google paketi aynı anda tek istek kaldırıyor; üst üste gelince giriş hiç bitmiyordu. İstekler artık sıraya girer.
- iPhone, geri alınmış izinden sonra da bir saate kadar eski jetonu veriyordu. Drive jetonu geri çevirince oturum kapanır, izin yeniden sorulur.
- Android’de kasanın anahtarı yenilenirken yazma yarıda kalırsa eldeki oturum açılamaz oluyordu. Anahtarın artık iki yeri var; eskisi, yeni dosya durana kadar silinmez.

## Görev 9: Hesap işlemleri

**Verdiği:** `Hesap`: `Future<GirisSonucu> gir(Saglayici)`, `birlestir()`, `vazgec()`, `googleEkle()`, `cik({required bool sil})`, `telefonCikar(String cihaz)`, `hesapSil()`, `sifirla()`, `anahtariYenidenAra()`, `Stream<HesapBilgisi> izle()`.

Giriş sırası: sayı → Google veya Apple penceresi → Drive izni → `POST /v1/giris` → anahtarı bul → gerekiyorsa “Görevlerin birleşecek” → eşitle. İzin, sunucuda hesap açılmadan alınır; vazgeçen veya izin vermeyen kişiden geriye hiçbir şey kalmaz.

- [x] Test yaz: izin yok, vazgeç, ağ koptu, kayıt kapalı: her birinde kasa ve `hesap` boş; sunucuda telefon kaydı yok
- [x] Test yaz: birleşme sorusu yalnız telefonda açık görev ve hesapta veri varken çıkar; sayı, yedek özetindeki açık görev sayımıdır
- [x] Test yaz: girişten sonraki ilk okumada hesapta kalıcı silinmiş görünen, ama bu telefonda duran iş canlandırılır ve öbür telefona da döner
- [x] Test yaz: hesapta veri var, anahtar yok: `Acilamadi`; yeni anahtar üretilmez, hiçbir şey gönderilmez
- [x] Test yaz: `cik(sil: true)`: telefonda görev, hatırlatma ve değişiklik işareti kalmaz, **sunucuya hiçbir silme gitmez**, öbür telefonda görevler durur, yeniden girince hepsi gelir
- [x] Test yaz: `cik(sil: false)` sonra düzenle, sil, yeniden gir: değişiklikler ve silme gider, kaybolan yok; internetsizken de çıkılır
- [x] Test yaz: kasa ile `hesap` satırındaki `cihaz` tutmuyorsa ikisi de temizlenir, görevler durur, durum `Girilmedi` olur. `hesap` satırı hiç yokken dolu kasa da böyledir (iPhone’da silinip yeniden kurulan Mim). Telefon kasayı o an açamıyorsa (`KasaHatasi`) hiçbir şey temizlenmez
- [x] Test yaz: `hesapSil` sunucuda başarılı olmadan telefonda bir şey değişmez; sonra anahtar Drive ve iCloud’dan da silinir
- [x] Test yaz: `googleEkle`: önce bağlanır, sonra anahtar konur; bağlanamazsa Drive’a yazılmaz. Anahtar konamazsa sonraki açılışta konur
- [x] Test yaz: `sifirla` sonrası telefondaki görevler yeni anahtarla gider; öbür telefon `bastan` alıp yeni anahtarı bulur
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/hesap`
- [x] Commit: `feat(hesap): giriş, çıkış, silme ve sıfırlama`

**Planda yazmayan, yaparken seçilenler:**

- Drive’a ve iCloud’a girişten önce bir kez bakılır; kapalı veya ulaşılamıyorsa sunucuda hesap hiç açılmaz. Sunucudan sonra bir şey ters giderse yalnız bu telefonun kaydı silinir, hesap silinmez: o arada başka telefon girmiş olabilir.
- Anahtar bulunamasa da “Görevlerin birleşecek” önce sorulur; anahtar sonra gelince ayrıca sorulmaz.
- Birleşme sorusu açıkken Mim kapanırsa girilmemiş sayılır.
- Bulunamayan anahtar Mim açılınca ve değiştiği eşitlerken öğrenilince bir kez, pencere açmadan aranır (`esitle`); o an ulaşılamadıysa sonraki eşitlemede yeniden.
- Eklenen üç işlem: `esitle()`, `tazele()` (telefonları ve girişleri yeniler, çıkmış telefonların adını kaldırır), `anahtariKoru()` (anahtar yerinde yoksa sessizce koyar; Görev 10 günde bir çağırır).
- Telefonun adı Android’de ayarlardaki cihaz adı, iPhone’da “iPhone”dur.
- `Girilmis.bekleyen`, hâl ne olursa olsun gönderilmemiş kayıt sayısıdır; anahtar yokken her şey gönderilmemiş sayılır. Çıkış uyarısı (Görev 11) buna bakar.
- İnternetsiz çıkan telefonun kaydı sunucuda kalır; öbür telefondan çıkarılabilir.
- Apple ile giren telefon, hesaba başka telefonda eklenen Google’ın adresini bilmez. Hesap oradan silinirse Drive’daki anahtar durur; açtığı bir şey kalmamıştır.

**Bağımsız inceleme (28 Aralık 2026):** yedi bulgu, hepsi düşen testle gösterilip düzeltildi. Öne çıkanlar:

- **Sıfırdan başla**, anahtar o arada Drive’a dönmüşse açılabilecek kopyayı silerdi. Artık önce anahtar yeniden aranır; bulunursa hiçbir şey silinmez.
- iPhone’da Google ile girilince, hesapta Apple da varsa anahtar o telefonun iCloud’una da konurdu; telefon başkasınınsa onun iCloud’una. Artık yalnız Apple ile girilen telefonda iCloud’a bakılır ve yalnız hesabın kendi anahtarı silinir.
- **Google’ı da ekle** derken yanıt kaybolursa hesap bağlanır ama anahtar Drive’a hiç konmazdı.

## Görev 10: Bekçi ve yedek

**Kullandığı:** `Esitleyici.esitle`. **Verdiği:** `esitlemeBekcisiSaglayici`.

- [x] Test yaz: girilmemişken hiçbir tetikte ağ isteği yok (`HttpOverrides` istek görünce testi düşürür); uygulama baştan sona dolaşılır
- [x] Test yaz: yazınca 2 saniye sonra bir kez; arka plana geçince hemen; öne gelince hemen; açıkken dakikada bir; hata sonrası 5, 15, 60 ve 300 saniye; `yavasla` süresine uyar
- [x] Test yaz: gelen iş hatırlatmayı ve widget’ı kurar; öbür telefonda biten işin hatırlatması kalkar
- [x] Test yaz: günde bir kez anahtarın yerinde olduğuna sessizce bakılır; yoksa konur; Drive izni düşmüşse pencere açılmaz, hata gösterilmez
- [x] Test yaz: girilmişken yedek yüklemek önce eşitler (olmazsa sürer), sonra öbür telefonu dosyadaki hâle getirir; dosyada olmayan iş orada da gider, silinmiş olan geri gelir
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/app test/features/yedek`
- [x] Commit: `feat(esitleme): kendiliğinden eşitleme ve yedek`

**Planda yazmayan, yaparken seçilenler:**

- Çıkarken yalnız gönderilecek bir şey varsa eşitlenir. Bildirim perdesini indirmek veya izin penceresi çıkmak “çıkmak” sayılmaz.
- Mim arkadayken kendiliğinden eşitlemez; öne gelince hemen eşitler.
- Yazmak, öne gelmek ve girmek 5, 15, 60, 300 saniyelik beklemeyi baştan başlatır. Sunucunun “yavaşla” dediği süre yine beklenir, ama en çok 15 dakika; telefonun saati geri alınırsa bekleme biter.
- Ayar değişikliği de yazma gibi 2 saniye sonra gider.
- Anahtara, Mim açılınca ve gün dönünce, internete ulaşılan ilk eşitlemeden sonra bakılır. Konamazsa Mim’in sonraki öne gelişinde yeniden denenir.
- Yedek yüklerken eşitleme en çok 15 saniye beklenir. Bitmezse yükleme sürer ve dosyadaki her şey yeni değişiklik sayılır: öbür telefonda yapılmış, burada bilinmeyen silme ve düzenleme yüklenenin üstüne yazmaz. Öbür telefonun yazdığı, bu telefonun bilmediği yeni işler sonradan gelir, silinmez.
- Derlemede verilecek adlar: `MIM_SUNUCU`, `MIM_GOOGLE_SUNUCU`, `MIM_GOOGLE_IPHONE` (Görev 12). Biri eksikse veya adres `https` değilse Mim hesapsız çalışır.
- Düzeltilen eski eksik: yazılan işin “gönderilecek” işareti, bekleyen sayısını izleyen ekrana haber vermiyordu.
- iPhone, çıkılan uygulamayı birkaç saniyede durdurur. Son değişikliğin yetişip yetişmediğine Görev 13’te telefonda bakılır.
- Hesap doluysa, Mim eskiyse veya kişinin bir şey yapması bekleniyorsa beş dakikada bir denenir. Dolu hesapta yer açılıp açılmadığına bütün paketle değil tek kayıtla bakılır.
- Sunucunun geçersiz bulduğu paket 15 dakika yeniden gönderilmez; o sürede okuma sürer.

**Bağımsız inceleme (28 Aralık 2026):** Beş önemli, altı küçük bulgu çıktı; biri dışında hepsi düzeltildi. Her düzeltme geri alındığında testinin düştüğü görüldü. Önemliler:

- İnternetsiz yüklenen yedekteki iş, öbür telefonda önceden yapılmış bir silme sonradan öğrenilince kayboluyordu.
- Hesap başka telefonda sıfırlanınca veya Google eklenince anahtar yerine konamazsa yeniden denenmiyordu.
- Anahtar aranırken sunucunun “yavaşla” dediği süre beklenmiyordu.
- Dolu hesaba her dakika bütün paket yeniden gidiyordu.
- Beklemenin üst sınırı yoktu; geçersiz paket her tetikte yineleniyordu; dolu hesapta büyük bulunan silme paketi küçülmüyordu.

Düzeltilmeyen: Mim arkadayken donan bir istek, öne gelince yapılacak eşitlemeyi 20 saniyelik süresi dolana kadar bekletebilir. Görev 13’te telefonda bakılır.

## Görev 11: Ekranlar

**Sonuç:** Tuvaldeki 16 hesap ekranı ve BugunIlk’teki giriş cümlesi, yukarıdaki yazılarla.

- [x] Test yaz: Ayarlar’daki Hesap satırının sekiz değeri (onaylı “Eşitlendi” ve “3 bekliyor” ile); sunucu adresi olmayan derlemede satır ve giriş cümlesi görünmez
- [x] Test yaz: “340 görevden 120’si gönderildi”: ek her sayıda doğru (1’i, 3’ü, 6’sı, 9’u, 10’u, 40’ı, 100’ü, 1.000’i)
- [x] Test yaz: Android’de yalnız Google, iPhone’da önce Apple; düğmeye iki kez basınca tek giriş başlar; pencere kapanınca ekran eski hâline döner
- [x] Test yaz: BugunGeliyor yalnız görevsiz telefonda; gelirken görev yazılabilir; bitince saatli iş varsa ve izin yoksa hatırlatma uyarısı görünür
- [x] Test yaz: “Yine de sil” ve “Bu telefondan sil” ayrı alt sayfalardadır; bekleyen varken doğru olan açılır
- [x] Test yaz: YedekYukleHesap yalnız girilmişken; not alanı 20.000 harfte durur, daha uzun eski not kısaltılmaz
- [x] Test yaz: 2 kat yazı, ekran okuyucu etiketleri, en az 48 dokunma alanı
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/hesap test/features/ayarlar test/features/bugun`
- [x] Golden: hepsi açık ve koyu; tuvalle karşılaştır, farkları `dilim-09a-tasarim-karsilastirma.md` içine yaz
- [x] Commit: `feat(hesap): giriş ve hesap ekranları`

Yaparken seçilenler (sorulmadı, sen değiştirebilirsin):

- **Onaylı listede olmayan yazılar.** Yer dolu: “Google hesabında (iPhone’da iCloud’da) yer kalmadı. Görevlerini açan anahtar orada durur; biraz yer açıp yeniden dene.” Eski sürüm: “Bu sürümle artık girilmiyor. Mim’i güncelleyip yeniden dene.” Kasa açılamadı: “Telefonun giriş bilgisine ulaşılamadı. Yeniden dene.” Anahtar yine yok: “Anahtar yine bulunamadı. Eski telefonunda Mim’i açıp yeniden dene.” Bir de “Son eşitleme bilinmiyor” ve adı gelmemiş telefon için “Android telefon”.
- Hiç eşitlenememiş telefon Ayarlar’da “Bekliyor”, Hesap’ta “Görevlerin bekleniyor” yazar. Görevler ilk kez gelirken Hesap da “Görevlerin geliyor” der; çubuk gerçek oranı gösterir.
- Giriş sürerken basılan düğmede halka döner ve “Giriş yapılıyor” yazar, öbürü solar (1 Ocak 2027’de değişti; önce altta yazıyordu). Ekrandan çıkılırsa giriş sürer, ikincisi başlamaz; olmazsa nedeni altta söylenir. Birleşme sorusu gelecekken ekran kapalıysa giriş bırakılır.
- Çıkış sorusu açıkken gönderilmemiş iş doğarsa ikinci uyarı çıkar. Görevleri silerek çıkmadan önce hesabın durduğu sunucuya sorulur; hesap silinmişse telefondaki kopya silinmez. İnternet yoksa en son bilinene güvenilir.
- Çıkarılmış telefon hesapta sayılmaz: yedek yüklemek yalnız onu değiştirir.
- Not sınırı yazılanı değil, sığmayanı keser: araya yapıştırınca notun sonu silinmez. Açıldığında daha uzun olan not o boya kadar düzenlenebilir.
- `/hesap` hesapsız derlemede Ayarlar’a götürür.

Bağımsız inceleme on bulgu getirdi; dokuzu önce düşen testle düzeltildi. Beşi önemliydi: yedek sorusunun hesabı bilmeden sorulabilmesi, ekrandan çıkınca hatanın yutulması, çıkıp dönünce ikinci işin sıraya girmesi, araya yapıştırınca notun sonunun silinmesi, silinmiş hesaptan silerek çıkınca son kopyanın gitmesi. Düzeltilmeyen, küçük: iPhone Apple ile girmiş ve Google başka telefonda eklenmişse, iCloud dolduğunda yazı Google’ı suçlayabilir.

## Görev 12: Derleme ayarları ve belgeler

- [x] Sunucu adresi ve Google istemci kimlikleri derlemede verilir: `--dart-define-from-file`, iPhone’un geri dönüş adresi için depoya girmeyen `ios/Flutter/Hesap.xcconfig`. İkisini de `tool/hesap-ayari.sh`, `~/Mim-imza/uygulama.json` dosyasından üretir. Dosya yoksa Mim hesapsız derlenir
- [x] `apk.yml` ve `ios.yml`: aynı dosya GitHub gizli değerinden gelir; eklemeden önce sorulur. Ayar eksikse yayın derlemesi düşer, sessizce hesapsız çıkmaz
- [x] Android’e `INTERNET` izni, düz `http` kapalı; Google paketinin getirdiği `USE_BIOMETRIC` ve `USE_FINGERPRINT` izinleri kaldırılır, giriş onlarsız denenir; iPhone’a Apple ile giriş ve iCloud yetkisi. Test yaz: `kurulum_test.dart` ikisini de denetler
- [x] `AGENTS.md`, `README.md`, `docs/kurulum.md`, `docs/hesaplar.md`, `docs/urun/birlikte.md`; “internet yoktur” kuralı “girilmeden internete bağlanmaz” olur. Sürüm 0.9.0
- [x] Commit: `chore(hesap): derleme ayarları ve belgeler`

Durum (29 Aralık 2026): kod tarafı tamam. İki şey sende bekliyor:

- `~/Mim-imza/uygulama.json` ve GitHub gizli değeri `MIM_HESAP_AYARI` 1 Ocak 2027’de yazıldı. Değer yoksa `apk.yml` ve `ios.yml` bilerek düşer. `ios.yml` iki ayda bir kendiliğinden de çalışır; sıradaki 1 Mart 2027, ondan önce iPhone’daki görevlerin yedeği alınmış olmalı.
- Google girişi parmak izi izinleri olmadan gerçek telefonda denenir (Görev 13).

Yaparken seçilenler:

- Betik eksik veya hatalı ayarda yerelde de düşer; yalnız dosya hiç yoksa hesapsız derlenir. Değerler ekrana yazılmaz, GitHub günlüğünde maskelenir (xcodebuild’in yazdığı biçim de).
- `apk.yml` artık yalnız interneti değil, paketin bütün izinlerini tam liste olarak denetler.
- iPhone’da iCloud’un geliştirme ve yayın ortamı ayrıdır; [kurulum.md](../kurulum.md#hesap-ayarı) içinde anlatılır.

Denetlendi: yayın APK’sında `INTERNET` var, parmak izi izinleri yok, düz http kapalı; şifreleme kitaplığı iki pakette de var. iPhone yayın derlemesi imzasız geçti. Betiğin yazdığı dönüş adresi Xcode’un ayarlarında görüldü.

## Görev 13: Deneme ve kapanış

Bilgisayarda:

- [x] `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test`, `tool/esitleme-denemesi.sh`, Kotlin, Swift ve `dotnet test` (29 Aralık 2026: Dart 1.520, sunucu 136, Swift 9 test; Kotlin ve gerçek sunucuyla rastgele deneme de geçti)
- [x] Emülatör ve simülatör, deneme sunucusuyla: iki yönde eşitleme, uçak modu, 0.8 verisinin üstüne kurulum. 1.000 görevlik ilk eşitlemenin süresini ve ekranın takılıp takılmadığını buraya yaz

  Denendi (29 Aralık 2026). Android 15 emülatöründe yayın derlemesi, iOS 27 simülatöründe hata ayıklama derlemesi; gerçek sunucu kodu ve PostgreSQL bu bilgisayarda. Google penceresi ve Drive sahteydi, gerisi Mim’in kendisi (`tool/deneme-sunucusu.sh`, `test_sunucu/deneme_uygulamasi.dart`).

  | Deneme | Sonuç |
  | --- | --- |
  | 1.000 işin ilk gönderimi (emülatör) | 0,46 saniye |
  | 1.002 işin ilk inişi, telefondaki 5 işle birleşerek (emülatör) | 0,23 saniye; 16 kare, en uzunu 7 ms, takılma yok |
  | İki telefondaki sayı | İkisinde de 1.007 |
  | Android’de yazılan iş iPhone’a | Yazınca 2 saniyede gider; açık duran iPhone en geç 1 dakikada alır |
  | iPhone’da tamamlanan iş Android’e | 45 saniyede kalktı, alarmı da iptal oldu |
  | Uçak modu | İş telefonda durur, “1 değişiklik bekliyor” yazar; bağlantı dönünce 1 dakika içinde gitti |
  | 0.8.0 üstüne kurulum | 5 iş, haftalık tekrar ve kurulu alarmlar yerinde |

  Süreler bu bilgisayarın içinde ölçüldü; gerçek telefonda ve internette daha uzun olur. Denenmeyenler: gerçek Google ve Apple girişi, Drive, iCloud, bildirimle hemen gelme (9b).

  Denemede bulunup düzeltilenler: Ayarlar’da “Sürüm 0.8.0” yazıyordu. Hesap ekranı internetsiz açılırsa telefonların listesi bağlantı dönünce de yenilenmiyordu.
- [x] Bütün dal bağımsız bir gözle incelenir, bulgular düzeltilir

  29 Aralık 2026: kritik bulgu yok; iki önemli, beş küçük. Beşi önce düşen testle düzeltildi:

  - **Önemli.** Silerek çıkarken hesaptaki kopyanın bu arada başka telefonda sıfırlandığına bakılmıyordu; son kopya sorulmadan gidebilirdi. Artık hepsi gönderilmemiş sayılır ve yeniden sorulur.
  - **Önemli.** Yavaş internette, silme onaylandıktan sonra yazılan iş sorulmadan siliniyordu. Artık silinirken yeniden sayılır; çoğalmışsa hiçbir şey silinmez ve yeniden sorulur.
  - “Eski telefonunda Mim’i bir kez aç” o gün bakılmışsa işe yaramıyordu. Son bakıştan 10 dakika sonra öne gelince yine bakılır.
  - Google’a veya Apple’a ulaşılamayınca Mim’in sunucusu suçlanıyordu.
  - İki telefon aynı anda ilk kez girip ayrı anahtar üretirse ikincisine hesabın ayarları gelmiyordu.

  Kalan iki küçük bulgu ekrana yeni yazı ister, [sabah kararlarında](../sabah-kararlari.md#senden-cevap-bekleyen) bekliyor.

Telefonlarda, sırayla; her kurulumdan önce sorulur. Ürün sahibi 1 Ocak 2027’den beri iPhone kullanıyor: gerçek görevler iPhone’dadır, Redmi yalnız deneme telefonudur.

- [x] Önkoşul: [sunucu kurulu ve uygulama ona bağlı](dilim-09a-kurulum.md); Apple’da [giriş ve iCloud kaydı](../hesaplar.md#4-apple-giriş-ve-icloud) yapılmış; CloudKit şeması (`Anahtar` türü, şifreli bayt alanı `icerik`; `Mim` bölgesini uygulama kurar) geliştirme ortamında bir kez oluşturulup konsoldan Production’a çıkarılmış ([Apple](https://developer.apple.com/documentation/cloudkit/deploying-an-icloud-container-s-schema)); `MIM_YENI_KAYIT` `acik`

  1 Ocak 2027: hepsi tamam, yeni kayıt deneme için açıldı
- [x] **Yedek, 0.9.0 yüklenmeden önce:** iPhone’daki Mim’de **Şimdi yedekle**, dosya Mim klasörünün dışına (iCloud Drive) kopyalanır, görev sayısı yazılır. TestFlight yeni sürümü kendiliğinden kurabildiği için **ios** iş akışı bundan önce çalıştırılmaz. Ayşe’nin iPhone’u aynı TestFlight grubundaysa onda da yedek alınır; girmeyen için hiçbir şey değişmez

  1 Ocak 2027: iki iPhone’da da alındı
- [x] **Redmi’yi boşalt:** içinde eski görevler varsa iPhone’dakilerle birleşirdi. Önce yedeği alınır, sonra **yalnız onayınla** Mim silinip 0.9.0 kurulur. Android eski görevleri kendi yedeğinden geri getirebilir: girişten önce Mim’de hiç görev olmadığına bakılır. Girerken birleşecek görev sayısı sorulursa **dur**

  1 Ocak 2027: Android eski görevleri gerçekten geri getirdi. Kurulumdan sonra `adb shell pm clear com.sefabarlas.mim` ile temizlendi, Mim boş açıldı. Xiaomi kurulum penceresini onaylanmazsa kendisi iptal ediyor
- [x] **Redmi, Google ile:** giriş, bir deneme işi, Drive izninin ayrı pencere açıp açmadığı. Sonra **Hesabı sil**: sunucuda bir şey kalmaz, iş telefonda durur, silinir. Silinmezse aynı Google hesabı aşağıda ikinci giriş olarak eklenemez

  1 Ocak 2027: giriş ilk denemede oldu, Hesap ekranı “Eşitlendi” yazdı. Deneme işi birkaç saniyede sunucuya gitti; veritabanında görev adı ve e-posta okunur hâlde yok. **Hesabı sil** yeniden giriş istemeden çalıştı: sunucudaki altı tabloda satır kalmadı, iş telefonda durdu, sonra silindi. Drive’daki anahtarın silindiği görülemedi; Mim silemezse haber vermez
- [x] **iPhone, Apple ile:** 0.9.0 TestFlight’tan, görevler yerinde mi bakılır, sonra giriş. Apple’ın belgeye koyduğu sayı sunucudan geçer, bütün işler gider

  1 Ocak 2027: 0.7.0’dan 0.9.0’a geçişte görevler yerinde kaldı. İki iPhone aynı dakikada Apple ile girdi: ayrı iki hesap açıldı, kayıtlar tek seferde gitti, veritabanında ve günlükte okunur e-posta yok
- [x] **Anahtar denemesi:** iPhone’da **Başka giriş ekle** ile Google eklenir, Redmi aynı Google ile girer. Görev sayısı ve rastgele 10 iş karşılaştırılır. Google’ın belgesi iki platformun aynı gizli yeri gördüğünü açıkça söylemiyor. **Gelmezse dur ve sor;** iPhone’daki görevler bundan etkilenmez

  1 Ocak 2027: **çalıştı.** Google iPhone’daki hesaba eklendi, boş Redmi aynı Google ile girdi: yeni hesap açılmadı, anahtar Drive’dan geldi, açık görev sayısı iki telefonda aynı. İki platform aynı gizli yeri görüyor. Ürün sahibi görevleri iki telefonda karşılaştırdı, aynılar
- [ ] **Yeni iPhone’a geçiş:** Redmi’de bütün işler göründükten ve yedek Mim’in dışında durduktan sonra, **yalnız onayınla**, iPhone’daki Mim silinip yeniden kurulur ve Apple ile girilir. Görevler ve anahtar iCloud’dan gelir
- [ ] Bir gün iPhone ve Redmi’de kullanım: internetsiz yazma, iki telefonda aynı işi bitirme, çıkış ve yeniden giriş
- [x] Ayşe isterse kendi iPhone’unda Apple ile girer (ortak liste 9b’de gelir). Sonra `MIM_YENI_KAYIT` `kapali` olur. 1 Ocak 2027: girdi, yeni kayıt kapatıldı
- [ ] Sana göster; onayınla dilim kapanır

## Senden gerekecekler

Hiçbiri Görev 1–7’yi bekletmez.

1. Bu planın onayı.
2. Görev 8’den önce Apple’da Mim’in kaydına “Sign in with Apple”, iCloud ve Push yetkisi, `iCloud.com.sefabarlas.mim` kabı. 28 Aralık 2026’da yapıldı.
3. Görev 13’ten önce sunucu: alan adı, Omvila’daki Caddy PR’ı ve kurulum; ayrı planla.
4. İki telefon ve denemede girişler.

Google giriş ekranı “Testing” durumundayken Drive izni yedi günde düşer. Anahtar telefonda durduğu için eşitleme sürer; yalnız yeni telefonda izin yeniden sorulur. Mim’in alan adı açılınca yayımlanır.
