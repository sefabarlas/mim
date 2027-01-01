# Yapım planı: Dilim 9a, sunucu

27 Ara 2026 · @Sefa Barlas · **kodu bitti, 28 Aralık 2026’da ana dala girdi, 1 Ocak 2027’de [kuruldu](dilim-09a-kurulum.md)**

> **Kodu yazan ajan için:** görevler sırayla, `superpowers:executing-plans` ile yapılır; biten adımın kutusu işaretlenir.

Bu planın sonunda Mim’in sunucusu bu bilgisayarda çalışır: iki telefon aynı hesapla girer, değişikliklerini gönderir, birbirininkini alır; sunucu ne yazdıklarını okuyamaz. Hiçbir yere kurulmaz, telefondaki uygulama değişmez.

**Dayanak:** [Birlikte](../urun/birlikte.md), [Mim sunucusu](../sunucu.md). Çelişirse bu ikisi geçerlidir.

**Mimari:** Tek süreçli .NET uygulaması ve PostgreSQL. Sunucu şifreli değerleri saklar, sıraya koyar ve hangisinin geçerli olduğuna yalnız zamanına bakarak karar verir. Görev kuralı bilmez.

**Teknolojiler:** .NET 10 (SDK 10.0.402), ASP.NET Core minimal API, Npgsql 10.0.4, Microsoft.IdentityModel.JsonWebTokens ve .Protocols.OpenIdConnect 8.19.2, PostgreSQL 17. Test: xunit.v3 4.0.4, Testcontainers.PostgreSql 4.17.0, Microsoft.AspNetCore.Mvc.Testing 10.0.16, Microsoft.Extensions.TimeProvider.Testing 10.11.1. ORM yoktur; SQL elle yazılır.

**Bu planda yok:** davet ve ortak alan (9b); bildirim, `ulasti` ve bildirim adresi (Dilim 10); Omvila’daki Caddy PR’ı, sunucuya kurulum, gecelik yedek (ayrı plan, her adımı onay ister); telefon tarafı ([ayrı plan](dilim-09a-telefon.md)). Hepsi `/v1`’e ekleme olarak gelir, burada yazılan bozulmaz.

## Her görevde geçerli kurallar

- Önce test yazılır ve düştüğü görülür. Testler gerçek PostgreSQL’e karşı çalışır; veritabanı taklit edilmez.
- Şu anki zaman yalnız `TimeProvider`’dan okunur.
- Günlüğe istek gövdesi, jeton, kimlik belgesi, kimlikler ve IP yazılmaz.
- Gizli değer depoya girmez. Örnek ortam dosyasında değerler boştur.
- Paketler ve taban imajlar sürümle, imajlar ayrıca özetle (`@sha256:…`) sabittir. Uyarı hata sayılır (`TreatWarningsAsErrors`).
- Kod adları depodaki gibi Türkçedir, ASCII harflerle yazılır.
- Komutlar `sunucu/` içinden çalışır. Docker açık olmalıdır.

## Sözleşme

Telefon tarafı bu bölüme göre yazılır. Bütün gövdeler JSON’dur; ikili veriler base64url, dolgusuz.

**Başlıklar:** `Authorization: Bearer <jeton>`, `X-Mim-Surum: <tam sayı>` (sözleşme sürümü, şimdi 1).

**Değer:** `{"kayit","etiket","zaman","veri"}`

| Alan | Ne |
| --- | --- |
| `kayit` | 16 bayt. Kaydın kimliği; türü sunucu bilmez |
| `etiket` | 16 bayt. Alan adının anahtarla karıştırılmış hâli |
| `zaman` | Değişiklik anı, UTC milisaniye |
| `veri` | Şifreli değer, 1 bayt–64 KB; bir kayıtta en çok 64 alan |

**Kalıcı silme:** `{"kayit","zaman","silindi":true}`; `etiket` ve `veri` yoktur.

**Canlandı** (yalnız sunucudan gelir): `{"kayit","zaman","canlandi":true}`. Telefon o kaydın elindeki bütün alanlarını bırakır, arkasından gelenleri yazar; yoksa geri gelen işte silinmeden önceki bir alan kalabilir.

| İstek | Gövde → yanıt |
| --- | --- |
| `POST /v1/giris/basla` | → `{"sayi"}`; 10 dakika geçerli, bir kez kullanılır |
| `POST /v1/giris` | `{"saglayici":"google"\|"apple","belge","sayi","platform":"android"\|"ios"}` → `{"jeton","cihaz","yeni","alan"}` |
| `GET /v1/ben` | → `{"girisler":["google"],"cihazlar":[{"cihaz","platform","sonEsitleme","bu"}],"alan"}`; `sonEsitleme` UTC milisaniye veya boş |
| `POST /v1/ben/giris` | `{"saglayici","belge","sayi"}` → 204 |
| `DELETE /v1/ben/cihaz/{c}` | → 204; kendi cihazıysa çıkıştır |
| `DELETE /v1/ben` | → 204 |
| `GET /v1/alan/{a}/degisiklik?nesil=…&sonra=N&tam=T` | → `{"degerler":[değer + "sira"],"son","kalan","tam"}`; en çok 500 satır ve 1 MB, sıraya göre. `tam` yalnız sıfırdan okurken gerekir (kural 8), yoksa 0 |
| `POST /v1/alan/{a}/degisiklik` | `{"nesil","iz","sonra","canlandir":[{"kayit","zaman"}],"degerler":[…]}` → `{"onceki","son","gecersiz":[…]}`; `canlandir` ve `degerler` birlikte en çok 500 |
| `POST /v1/alan/{a}/sifirla` | `{"nesil"}` → `alan` |
| `GET /saglik` | → 200 veya 503 |
| `GET /hesap-silme`, `POST /hesap-silme` | Sayfa; `{"belge","sayi"}` → 204, o Google hesabıyla açılmış Mim hesabı yoksa 404 |

`alan` her yerde `{"id","nesil","iz","son"}` biçimindedir; veri yoksa `iz` boştur (`null`).

**Hatalar** `{"kod"}` döner:

| Durum | `kod` | Telefon ne yapar |
| --- | --- | --- |
| 400 | `gecersiz_istek` | Hata sayar, yinelemez |
| 401 | `giris_gerekli` | Jeton yok veya iptal; görevler telefonda kalır |
| 401 | `belge_gecersiz` | Girişi yeniden başlatır |
| 403 | `kayit_kapali` | “Mim şu an yeni hesap açmıyor” |
| 404 | `yok` | Alan yok veya üyesi değil; ikisi ayırt edilmez |
| 409 | `giris_kullaniliyor` | Bu Google hesabı başka bir Mim hesabında |
| 409 | `bastan` | Sunucudaki kopya yenilenmiş veya eksik: yanıttaki `alan`’ı alır, sırasını sıfırlar, **bütün “eşitlendi” işaretlerini kaldırır**, önce sıfırdan okur, sonra elindeki her şeyi gönderir |
| 409 | `saat_ileri` | Telefonun saati 5 dakikadan çok ileri, hiçbir şey yazılmadı: bekleyenlerden yanıttaki `simdi`’den 5 dakikadan çok ileri olanları tam o sınıra çeker, **saklar** ve yeniden gönderir. `simdi`’ye çekilseydi, saati biraz ileri bir telefonun görülmüş değişikliğinden geriye düşebilirdi |
| 409 | `geride` | Uzun süre kapalı kalmış: sıfırdan okur; yeni kayıtlarını ve duranlardaki değişikliklerini sonra gönderir |
| 409 | `anahtar_farkli` | Yanıttaki `iz`’e uyan anahtarı Drive veya iCloud’da arar |
| 503 | `ulasilamadi` | Google, Apple veya veritabanı yanıt vermiyor ya da gövde yarıda kaldı; biraz sonra yeniden dener |
| 500 | `hata` | Beklenmeyen hata; biraz sonra yeniden dener |
| 404, 405, 415 | `yok`, `gecersiz_istek` | Yol veya yöntem yok |
| 413 | `cok_buyuk`, `alan_dolu` | İsteği böler; `canlandir` ilk parçada gider. Alan dolduysa söyler ve bekleyen silmeleri tek başına gönderir: yer açan istek her zaman geçer |
| 426 | `guncelle` | “Mim’i güncelle” |
| 429 | `yavasla` | `Retry-After` kadar bekler |

### Değerin geçerliliği

1. `zaman`, sunucunun saatinden en çok 5 dakika ileri olabilir; fazlası varsa bütün istek `saat_ileri` ile geri döner. Sunucu zamanı kendisi değiştirmez: yinelenen istek her seferinde daha yeni bir zaman alır, arada yapılan değişikliği ezerdi.
2. Aynı `kayit` ve `etiket` için büyük `zaman` kazanır. Eşitse `veri` baytlarının sırası büyük olan kazanır; böylece istek hangi sırayla ve kaç kez gelirse gelsin sonuç aynıdır.
3. Kazanan yeni bir sıra numarası alır. Aynı `veri` yeniden gelirse hiçbir şey değişmez, `zaman` da: ilerleseydi öbür telefonlar bunu öğrenemezdi.
4. **Silme her düzenlemeye üstün gelir:** kaydın bütün değerleri silinir, yerine silindi bilgisi kalır. Sonradan gelen düzenleme, zamanı daha yeni olsa bile yazılmaz.
5. **Canlandırma** silinmiş kaydı bilerek geri getirir (yedek yükleme, işi alanlar arasında geri taşıma). Zamanı silmeden yeniyse silindi bilgisinin yerini “canlandı” bilgisi alır; ondan eski bir silme artık geçmez. Böylece yanıtı kaybolup yinelenen silme, geri getirilen işi yeniden silmez. Kaydın bütün değerleri aynı istekte gelir; istek bölünürse `canlandir` ilk parçadadır. Sunucuda hiç olmayan kayda da “canlandı” yazılır: silindi bilgisi 90 günden sonra kalkmış olabilir, başka telefonda bekleyen eski bir silme geri getirileni silmemeli. Sunucuda duran kayıtta canlandırma bir şey değiştirmez; henüz gönderilmemiş silmesini geri alan telefon yalnız kendi silmesini geri almış olur.
6. Sunucuda kalan, gönderilenden farklıysa (kaybetti veya silinmiş) `gecersiz` içinde döner, telefon onu yazar. Geçmeyen silmede kaydın bütün değerleri döner.
7. Telefon yeni değişikliğe en az, o alan için bildiği `zaman` + 1 verir. Canlandırırken o kaydın gönderilmemiş silmesini bırakır.
8. **Sıfırdan okumak (`sonra=0`) tam kopyadır:** daha önce eşitlenmiş olup orada bulunmayan kayıt silinmiştir, telefon onu bırakır. Hiç eşitlenmemiş kayıt durur; yanıtı kaybolduğu için eşitlendiği bilinmeyen de öyle, şüphede iş silinmez. Daha önce eşitlenmiş telefon, sıfırdan okuması bitmeden yazmaz.
9. **Okuma parça parça gelir, bitince tek seferde işlenir:** telefon parçaları biriktirir, `kalan` 0 olunca hepsini ve sırasını birlikte yazar. Parça sınırı bir işin alanlarını bölebilir; erken işlense yarım iş görünürdü. Yanıttaki `tam`, sonraki parçanın isteğine aynen konur. Yarıda kalan okuma atılır, eski sıradan yeniden başlar.
10. Yazarken bir kaydın bekleyen değerleri aynı istekte gider.
11. Yanıttaki `onceki`, telefonun elindeki sıraya eşitse telefon `son`’a atlar; kendi yazdığını geri indirmez.

### Nesil ve iz

- **`iz`** kişisel anahtarın parmak izidir (32 bayt, telefon hesaplar; anahtar bulunamaz). İlk yazan telefon koyar. İki telefon aynı anda ilk kez girip ayrı anahtar üretirse ikincisi `anahtar_farkli` alır; iki anahtarla karışık veri hiç oluşmaz.
- **`nesil`** alanın kaçıncı kez baştan başladığını ayırt eden rastgele kimliktir. Okurken de yazarken de nesil tutmuyorsa veya `sonra` alanın son sırasından büyükse telefon `bastan` alır. `sonra` sıfırdan büyük ama temizlenen silindi bilgilerinden eskiyse `geride` alır (sıfırdan okurken `sonra` yerine, büyükse `tam` sayılır) ve hiçbir şey yazılmaz: yoksa 90 günden önce silinmiş bir işe yaptığı değişiklik onu yarım geri getirir. Yazarken `sonra=0` da buna girer: silindi bilgisi temizlenmiş alana, önce okumamış telefon yazamaz.
- **Yedekten dönen sunucuda bütün nesiller yenilenir** (`mim nesil-yenile`). Yapılmazsa, eski yedekteki sıra numaraları yeniden kullanılır ve bir telefon değişiklik atlar. Yedekten sonra silinmiş işler geri gelir; yedekten sonra eklenenler telefonlardan yeniden toplanır.

## Özellikle denenecek durumlar

1. **İki telefon aynı anda yazar, üçüncüsü o sırada okur:** okuyan hiçbir sırayı atlamaz (Görev 4).
2. **Yanıt yolda kaybolur, telefon aynı isteği yineler:** sonuç ve sıralar değişmez (Görev 4).
3. **Aylarca kapalı telefon:** silinmiş işi geri getirmez, yeni yazdığı iş kaybolmaz (Görev 5).
4. **Google’ın anahtar adresine ulaşılamaz:** giriş “belge geçersiz” demez, 503 döner; girilmiş telefonlar etkilenmez (Görev 2).
5. **Hesap silinirken öbür telefon yazar:** yarım veri kalmaz; yazan o an 404 alabilir, sonraki isteğinde 401 alır (Görev 3).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `sunucu/global.json`, `Directory.Build.props`, `Directory.Packages.props`, `Mim.Sunucu.slnx` | SDK, derleme kuralları, paket sürümleri |
| `sunucu/src/Mim.Sunucu/Program.cs` | Kurulum ve yollar; `nesil-yenile` komutu |
| `…/Ayarlar.cs` | Ortam değişkenleri; eksikse açılışta düşer |
| `…/Veri/Goc.cs`, `…/Veri/goc/0001_ilk.sql` | Numaralı SQL geçişleri; uygulama açılırken, kilit altında |
| `…/Giris/BelgeDenetimi.cs` | Google ve Apple belgesini denetler |
| `…/Giris/GirisUclari.cs`, `…/Giris/Jeton.cs` | Sayı, giriş, cihaz jetonu |
| `…/Ben/BenUclari.cs` | Hesap, cihazlar, silme |
| `…/Esitleme/Yazma.cs`, `Okuma.cs`, `EsitlemeUclari.cs` | Değişiklik gönderme, alma, sıfırlama |
| `…/Bakim.cs` | Eski silindi bilgisi ve kullanılmamış sayılar |
| `…/Ortak/Hata.cs`, `Gunluk.cs`, `Sinirlar.cs` | Hata gövdesi, istek günlüğü, hız ve boyut |
| `…/HesapSilme/` | Play’in istediği sayfa |
| `sunucu/test/Mim.Sunucu.Testleri/` | Testler; `SunucuOrtami.cs` kapsayıcıyı ve sahte sağlayıcıyı kurar |
| `sunucu/Dockerfile`, `sunucu/compose.yml`, `sunucu/README.md` | İmaj, bu bilgisayarda çalıştırma |
| `.github/workflows/ci.yml` | `sunucu` işi |

**Ortam değişkenleri:** `MIM_DB` (bağlantı), `MIM_OZET_ANAHTARI` (32 bayt, base64), `MIM_GOOGLE_ISTEMCILERI`, `MIM_APPLE_ISTEMCILERI` (virgülle), `MIM_GOOGLE_WEB_ISTEMCISI` (silme sayfası), `MIM_YENI_KAYIT` (`acik` veya `kapali`; yoksa `kapali`), `MIM_VEKIL_AGI` (Caddy’nin ağı, CIDR), `MIM_EN_AZ_SURUM` (yoksa 1).

`MIM_OZET_ANAHTARI` kaybolursa kimse eski hesabına giremez. Yedeği veritabanından ayrı yerde durur; kurulum planı bunu adım olarak yazar.

## Görev 1: İskelet, veritabanı ve sağlık

**Sonuç:** `dotnet test` gerçek bir PostgreSQL açar, şemayı kurar ve `/saglik` 200 döner.

**Verdiği:** `SunucuOrtami` (test başına şablondan kopyalanan ayrı veritabanı, `FakeTimeProvider Saat`, `HttpClient Istemci()`), `Hata.Yanit(int durum, string kod, object? ek = null)`, `Goc.UygulaAsync(NpgsqlDataSource, CancellationToken)`.

Şema, `0001_ilk.sql`:

```sql
create table kisi (id uuid primary key, olusma timestamptz not null);
create table giris (
  saglayici text not null check (saglayici in ('google','apple')),
  ozet bytea not null, kisi uuid not null references kisi on delete cascade,
  primary key (saglayici, ozet), unique (kisi, saglayici));
create table giris_sayisi (ozet bytea primary key, bitis timestamptz not null);
create table cihaz (
  id uuid primary key, kisi uuid not null references kisi on delete cascade,
  jeton_ozeti bytea not null unique, platform text not null check (platform in ('android','ios')),
  olusma timestamptz not null, son_esitleme timestamptz);
create index on cihaz (kisi);
create table alan (
  id uuid primary key, tur text not null check (tur in ('kisisel','ortak')),
  olusma timestamptz not null, nesil uuid not null, iz bytea,
  son_sira bigint not null default 0, temizlenen_sira bigint not null default 0,
  bayt bigint not null default 0);
create table uyelik (
  alan uuid not null references alan on delete cascade,
  kisi uuid not null references kisi on delete cascade, primary key (alan, kisi));
create index on uyelik (kisi);
create table deger (
  alan uuid not null references alan on delete cascade,
  kayit bytea not null check (octet_length(kayit) = 16),
  etiket bytea not null, zaman bigint not null, veri bytea,
  silindi_ani timestamptz, sira bigint not null,
  primary key (alan, kayit, etiket), unique (alan, sira),
  check ((octet_length(etiket) = 16 and veri is not null and silindi_ani is null)
      or (octet_length(etiket) = 0 and veri is null)));
```

Etiketi boş satır kaydın işaretidir: `silindi_ani` doluysa silindi, boşsa canlandı. `alan.bayt`, verilerin toplamı ve satır başına 100 bayttır.

- [x] Test yaz: `SaglikIyiyken200`, `VeritabaniKapaliyken503`; gövdede hata ayrıntısı yok
- [x] Test yaz: `GocIkiKezCalisincaDegismez`, `IkiSurecAyniAndaAcilinca_GocBirKezUygulanir` (`pg_advisory_lock`; uygulananlar `goc` tablosunda)
- [x] Test yaz: `EksikAyarlaAcilmaz`: `MIM_OZET_ANAHTARI` yoksa veya 32 bayt değilse süreç değişkenin adını söyleyip düşer, değerini yazmaz
- [x] Düştüğünü gör: `dotnet test`
- [x] İskeleti, geçişi ve `/saglik`’ı yaz
- [x] Geçtiğini gör; `dotnet list package --vulnerable --include-transitive` temiz
- [x] Commit: `feat(sunucu): iskelet, şema ve sağlık`

## Görev 2: Giriş

**Sonuç:** Geçerli Google veya Apple belgesi hesap açar ve cihaz jetonu verir; geçersizi veremez.

**Verdiği:** `Task<BelgeSonucu> BelgeDenetimi.DenetleAsync(string saglayici, string belge, string sayi, CancellationToken)`; `BelgeSonucu` = `Gecerli(byte[] ozet)`, `Gecersiz`, `Ulasilamadi`. `Task<Oturum?> Jeton.BulAsync(HttpContext)`; `record Oturum(Guid Kisi, Guid Cihaz)`. Testte `SunucuOrtami.GirAsync(string kim, string platform = "android")` → `HttpClient` ve `alan`.

Sahte sağlayıcı kendi RSA anahtarıyla belge imzalar; adresleri `BelgeDenetimi`’ne testte verilir, üretimde sabittir: `https://accounts.google.com` ve `https://appleid.apple.com` altındaki `/.well-known/openid-configuration`.

- [x] Test yaz: `IlkGiris_KisiCihazVeBosAlanAcar`: `yeni` doğru, `iz` boş, `son` 0; veritabanında jetonun kendisi, `sub` ve e-posta yok
- [x] Test yaz: `AyniHesapIkinciTelefon_AyniAlaniAlir`, `yeni` yanlış
- [x] Test yaz, hepsi 401 `belge_gecersiz`: başka anahtarla imzalı; `alg` `none` veya `HS256`; `aud` listede yok; `iss` yanlış; Google belgesi `apple` diye gönderilmiş; süresi 5 dakikadan fazla geçmiş; `sayi` belgedekinden farklı; `sayi` ikinci kez kullanılmış; `sayi` 10 dakikayı geçmiş
- [x] Test yaz: `AnahtarAdresineUlasilamazsa503`; sayı harcanmaz, aynı istek sonra geçer
- [x] Test yaz: `KayitKapaliyken_YeniKisi403_EskiKisiGirer`; kapalıyken hiçbir satır yazılmaz
- [x] Test yaz: `AyniKisiIkiTelefondanAyniAndaIlkKezGirer`: tek kişi, tek alan, iki cihaz
- [x] Düştüğünü gör: `dotnet test --filter-class "*GirisTestleri"`
- [x] Yaz. Belge imzası yalnız `RS256`; sayı karşılaştırması belgedeki `nonce` ile birebir; `sub` özeti `HMAC-SHA256(MIM_OZET_ANAHTARI, saglayici + ":" + sub)`; jeton 32 rastgele bayt, saklanan `SHA-256`’sı
- [x] Geçtiğini gör
- [x] Commit: `feat(sunucu): Google ve Apple ile giriş`

## Görev 3: Hesap

**Sonuç:** Kişi telefonlarını görür, birini çıkarır, ikinci giriş ekler, hesabını siler.

**Kullandığı:** `Jeton.BulAsync`, `BelgeDenetimi`. **Verdiği:** `Hesap.KisiselAsync(NpgsqlConnection, Guid kisi, CancellationToken)` → `alan` gövdesi.

- [x] Test yaz: `BenYalnizKendiCihazlariniGosterir`; `bu` yalnız istekteki cihazda doğru
- [x] Test yaz: `CikarilanTelefon401Alir`; başkasının cihazını silmek 404 ve cihaz durur
- [x] Test yaz: `IkinciGiris_AyniHesabaGoturur`: Apple ile açılan hesaba Google eklenir, yeni telefonda Google ile girince aynı alan gelir
- [x] Test yaz: başka hesapta kullanılan giriş 409 `giris_kullaniliyor`; zaten kendisindeki 204; aynı sağlayıcıdan ikinci hesap 409 `giris_kullaniliyor`
- [x] Test yaz: `HesapSilinince_HicbirTablodaIzKalmaz`: kişinin bütün satırları gider, öbür kişininki durur; aynı hesapla girince boş alanla başlar
- [x] Test yaz: `SilinirkenYazan_YarimVeriBirakmaz`: silme ile yazma aynı anda 50 kez; yazan 200, 401 veya 404 alır, hiç 500 almaz; sonraki isteği 401; sonda sahipsiz `alan` ve `deger` yok. Yazma Görev 4’te geleceği için bu test o görevde yazılır
- [x] Düştüğünü gör, yaz, geçtiğini gör: `dotnet test --filter-class "*BenTestleri"`. Kişisel alan, üyelikle değil silme işleminin içinde açıkça silinir
- [x] Commit: `feat(sunucu): telefonlarım, ikinci giriş, hesap silme`

## Görev 4: Değişiklik gönderme

**Sonuç:** [Değerin geçerliliği](#değerin-geçerliliği) kuralları testten geçer.

**Verdiği:** `Task<YazmaSonucu> Yazma.YazAsync(Guid alan, YazmaIstegi istek, CancellationToken)`.

Yazma tek işlemdedir ve önce `select … from alan where id = $1 for update` ile alanı kilitler. Sıra bu kilit altında verilir; bu yüzden küçük numaralı bir sıra büyüğünden sonra görünür olamaz.

- [x] Test yaz: `BuyukZamanKazanir`, `KucukZamanGecersizdeKazananiDoner`, `AyriEtiketlerIkisiDeKalir`
- [x] Test yaz: `EsitZamanda_GelisSirasiSonucuDegistirmez`: iki değer iki sırayla da gönderilir, sonuç aynı
- [x] Test yaz: `AyniIstekIkiKez_SiraDegismez`
- [x] Test yaz: `IleriSaatReddedilir_HicbirSeyYazilmaz`: 5 dakikadan çok ileri `zaman` 409 `saat_ileri`; tam 5 dakika yazılır (inceleme sonrası değişti, eskiden çekiliyordu)
- [x] Test yaz: `SilmeDahaYeniDuzenlemeyiYener`, `SilinenKaydinVerisiVeritabanindaKalmaz`
- [x] Test yaz: `YinelenenEskiSilme_CanlananiSilmez`, `GecmeyenSilmedeKaydinDegerleriDoner`
- [x] Test yaz: `CanlandirmaGeriGetirir`; silmeden eski canlandırma getirmez; silinmemiş kayıtta bir şey değiştirmez
- [x] Test yaz: `IlkYazanIziKoyar`, `BaskaIz409_IziSoyler_HicbirSeyYazmaz`
- [x] Test yaz: `YanlisNesil409Bastan`, `UyeOlmayan404`, `OlmayanAlan404` (iki 404 birebir aynı gövde)
- [x] Test yaz: `YazarkenOkuyanSiraAtlamaz`: 4 telefon 50’şer istek yazarken biri sürekli okur; sonda okuyanın elindeki, alanın tam hâline eşit
- [x] Test yaz: `AlanDolunca413`: 50 MB sınırı `alan.bayt`’tan; üstüne yazma ve silme baytı doğru azaltır
- [x] Test yaz, 400: 501 değer; 15 baytlık `kayit`; boş `veri`; 64 KB’tan büyük `veri`; aynı istekte aynı `kayit` ve `etiket` iki kez; eksi `zaman`
- [x] Düştüğünü gör, yaz, geçtiğini gör: `dotnet test --filter-class "*YazmaTestleri"`
- [x] Commit: `feat(sunucu): değişiklik gönderme`

## Görev 5: Değişiklik alma, sıfırlama ve bakım

**Sonuç:** Telefon kaldığı yerden sürer; sürdüremeyeceği üç durumda bunu öğrenir.

**Verdiği:** `Task<OkumaSonucu> Okuma.OkuAsync(Guid alan, Guid nesil, long sonra, CancellationToken)`; `Bakim.CalistirAsync(CancellationToken)` (açılışta ve günde bir).

- [x] Test yaz: `BinKayitParcaParcaGelir`: 10.000 değer, `kalan` her parçada azalır ve 0’da biter; eksik ve yinelenen yok
- [x] Test yaz: `BuyukVerilerdeYanit1MByiGecmez`; tek değer sığmasa bile en az bir satır gelir
- [x] Test yaz: `SilindiBilgisiDeGelir`: `silindi` doğru, `veri` yok
- [x] Test yaz: `BastanVeGeride`: nesil tutmuyor ve `sonra` son sıradan büyük `bastan`; `sonra` temizlenenden eski `geride`. Yazarken de aynı, hiçbir şey yazılmaz. `sonra=0` ve doğru nesille okumak hep geçer
- [x] Test yaz: `Sifirla_DegerleriVeIziSiler_NesliYeniler`; eski nesille ikinci sıfırlama 409, yeni yazılanları silmez
- [x] Test yaz: `DoksanGunSonraSilindiBilgisiTemizlenir`; 89. günde durur; `temizlenen_sira` ilerler
- [x] Test yaz: `AylarcaKapaliTelefon`: 100 gün sonra silinmiş işe yaptığı değişiklik `geride` alır, sıfırdan okur, yeni işini gönderir; yeni iş orada, silinmiş kayıt yok
- [x] Test yaz: `NesilYenileKomutu`: yedekten dönen alanda eski sırayla okuyan `bastan` alır
- [x] Test yaz: okuma ve yazma `son_esitleme`’yi en çok dakikada bir günceller
- [x] Düştüğünü gör, yaz, geçtiğini gör: `dotnet test --filter-class "*OkumaTestleri" --filter-class "*BakimTestleri"`
- [x] Commit: `feat(sunucu): değişiklik alma, sıfırlama ve bakım`

## Görev 6: Sınırlar ve günlük

**Sonuç:** Adresi bulan biri sunucuyu yoramaz, günlüğü okuyan kimseyi tanıyamaz.

- [x] Test yaz: 256 KB’tan büyük gövde 413 `cok_buyuk`, uzunluk başlığı olmadan da
- [x] Test yaz: giriş yolları IP başına dakikada 10, kalan girişsiz istekler 60, jetonlu istekler cihaz başına 240; aşınca 429 `yavasla` ve `Retry-After`. `/saglik` sınırsız
- [x] Test yaz: `X-Forwarded-For` yalnız `MIM_VEKIL_AGI` içinden gelince geçerli; dışarıdan uydurulan IP sınırı aşırtmaz
- [x] Test yaz: `/v1` altında `X-Mim-Surum` `MIM_EN_AZ_SURUM`’dan küçükse 426 `guncelle`; yoksa veya sayı değilse 400
- [x] Test yaz: `GunlukteKisiselSeyYok`: her yol bir kez başarılı, bir kez hatalı çağrılır; günlükte jeton, belge, `sub`, `veri`, IP, alan ve cihaz kimliği aranır, bulunmaz. Satır biçimi: `POST /v1/alan/{a}/degisiklik 200 12ms`
- [x] Test yaz: beklenmeyen hata 500 `{"kod":"hata"}`; günlükte yalnız istisnanın türü ve yığını, iletisi değil (PostgreSQL iletisi değer taşıyabilir)
- [x] Düştüğünü gör, yaz, geçtiğini gör: `dotnet test --filter-class "*SinirTestleri" --filter-class "*GunlukTestleri"`
- [x] Commit: `feat(sunucu): sınırlar ve kimliksiz günlük`

## Görev 7: Hesap silme sayfası

**Sonuç:** Mim’i kaldırmış kişi Google ile girip hesabını siler. Apple ile giren kişi iPhone’dadır; Play’in kuralı onu kapsamaz, sayfa ona Mim içindeki yolu söyler.

Metin: “Mim hesabını sil” · “Google ile girince sunucudaki kopyan silinir. Telefonundaki görevler kalır.” · “Apple ile girdiysen: Mim’de Ayarlar, Hesap, Hesabı sil.” · girişten sonra “Google ile girdin. Silinen hesap geri gelmez.” ve “Hesabı sil” düğmesi, tek dokunuşla silinmesin diye · sonunda “Hesabın silindi.”

- [x] Test yaz: `SayfaAcilir`: Türkçe, `Content-Security-Policy` yalnız kendisi ve `https://accounts.google.com/gsi/`; sayı sayfaya gömülü, `Cache-Control: no-store`
- [x] Test yaz: `GecerliBelgeHesabiSiler`; hesabı olmayan kişi 404 alır ve hesap **açılmaz** (inceleme sonrası değişti, eskiden 204’tü)
- [x] Test yaz: `MIM_GOOGLE_WEB_ISTEMCISI` yokken düğme yerine Mim içindeki yol yazar
- [x] Düştüğünü gör, yaz, geçtiğini gör: `dotnet test --filter-class "*SilmeSayfasiTestleri"`
- [x] Commit: `feat(sunucu): hesap silme sayfası`

## Görev 8: Rastgele deneme ve okunamazlık

**Sonuç:** Kuralların birlikte de doğru çalıştığı, elle düşünülmemiş sıralarla gösterilir.

- [x] Test yaz: `RastgeleSiralardaTelefonlarAyniHaleGelir`. Testteki küçük telefon modeli değeri, sırayı ve gönderilmemişleri tutar. Üç telefon, tur başına 200 adım: yaz, sil, canlandır, gönder, al, yanıtı kaybet, saati ±10 dakika kaydır, 100 gün kapalı kal, sıfırla. Sonda herkes gönderip alınca üç telefon ve sunucu birebir aynı; sıfırlanmayan turda, silinmemiş hiçbir kayıt eksik değil. 100 tur, toplam 60 saniyenin altında; düşen turun tohumu yazılır
- [x] Test yaz: `BilinenAdDokumdeYok`: “Eczaneden ilacı al” AES-256-GCM ile şifrelenip gönderilir; `pg_dump` çıktısında düz, base64 ve onaltılık hâli aranır, bulunmaz
- [x] Geçtiğini gör. Bu testler ilk seferde geçerse kuralı bir an bozup (eşit zamanda son gelen kazansın) düştüğünü gör, geri al
- [x] Commit: `test(sunucu): rastgele eşitleme ve okunamazlık`

## Görev 9: İmaj ve kapanış

- [x] `Dockerfile`: iki aşama, kök olmayan kullanıcı, `/saglik` denetimi; taban imajlar özetle sabit
- [x] `compose.yml`: yalnız bu bilgisayar için; `mim-api` ve `mim-db` 384 MB, veritabanı dışarı kapalı, örnek ortam dosyasında değerler boş
- [x] 384 MB sınırıyla çalışırken 10.000 değer gönder ve al; süreç ayakta kalır. En yüksek bellek ve süreyi bu belgeye yaz: yazma 0,3 saniye, okuma 0,1 saniye; dört telefon birden 41 MB’lık alanı okurken sunucu en çok 100 MB, veritabanı 194 MB (27 Aralık 2026, bu bilgisayarda)
- [x] `ci.yml`: `sunucu` işi; `dotnet format --verify-no-changes`, `dotnet test`, imaj derlemesi. 28 Aralık 2026’da GitHub’da geçti
- [x] `sunucu/README.md`: çalıştırma, ortam değişkenleri, `nesil-yenile`
- [x] `AGENTS.md` ve `README.md`: `sunucu/` klasörü, komutları ve kuralları
- [x] Bütün dal bağımsız bir gözle incelenir, bulgular düzeltilir. Kalan iki küçük bulgu 29 Aralık 2026’da kapandı: bir kayıt en çok 64 alan taşır, böylece reddedilen tek bir silmenin yanıtı sınırsız büyüyemez; bir adresin bütün istekleri (`/saglik` de) veritabanına sorulmadan önce sayılır, dakikada 1.200
- [x] Bütün testler: `dotnet test` ve `fvm flutter test`
- [x] Commit: `chore(sunucu): imaj, denetim ve belgeler`
- [x] Sana göster. Sunucuya kurulum ayrı plandır ve ayrıca onay ister
