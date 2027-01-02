# Yapım planı: Dilim 9b, ortak liste

1 Oca 2027 · @Sefa Barlas · **1 Ocak 2027’de onaylandı**; kodu 2 Ocak 2027’de bitti, sunucusu aynı gün dağıtıldı; telefon denemesi bekliyor

> **Kodu yazan ajan için:** görevler sırayla, `superpowers:executing-plans` ile yapılır; biten adımın kutusu işaretlenir. **Onay** yazan adımdan önce durulur ve sorulur; bir onay yalnız o adım içindir.

Bu planın sonunda bir listeyi bağlantı göndererek bir kişiyle birlikte kullanırsın. Ortak listedeki iş iki telefonda da görünür, hatırlatır ve biri bitirince öbüründe de biter. Kişisel görevlerin karşıya hiç gitmez. Birlikte kullanmayan için hiçbir şey değişmez.

**Dayanak:** [Birlikte](../urun/birlikte.md), [Mim sunucusu](../sunucu.md), [9a sözleşmesi](dilim-09a-sunucu.md#sözleşme), [onaylı 20 ekran](../../design/ekranlar/README.md). Çelişirse bunlar geçerlidir; aşağıdaki karar tablosu onlara işlendi.

**Mimari:** Sunucuda kişisel alanın yanına iki üyeli **ortak alan** gelir; ikisi aynı istekleri kullanır. Telefonda her kayıt ya kişisel ya ortaktır. Eşitleyici iki alanı birlikte okur, tek işlemde birleştirir, sonra gönderir. Bir iş alan değiştirince önce yeni yerine yazılır, sonra eskisinden silinir; yarıda kalan taşıma işi iki yerde gösterebilir ama kaybetmez.

```
kişisel alan (yalnız senin telefonların)   ortak alan (ikiniz)
  listeler, işler, etiketler                 ortak listeler ve açık işleri
  ortak işe koyduğun etiket, liste sırası    iki kişinin yazdığı ad
  ortak alanın anahtarı
```

**Teknolojiler:** yeni paket yok. Davet gizlisi `webcrypto` ile, paylaşma penceresi ve bağlantıyı açma küçük Kotlin ve Swift kanallarıyla.

**Bu planda yok:** kim yapacak, Aldım, haber bildirimleri, “henüz ulaşmadı”, Mim kapalıyken eşitleme (hepsi Dilim 10); ikiden çok kişi.

**Kodlamadan önce:** 9a’nın [bir günlük kullanım denemesi](dilim-09a-telefon.md#görev-13-deneme-ve-kapanış) sunucudan doğrulanır. iPhone’un yazdığı iş hesaba gitmiyorsa önce o düzeltilir; ortak liste aynı yolun üstüne kurulur.

> 1 Ocak 2027, 23.57: iPhone 23.51’de açıldı ve hesabı okudu; yazdığı bir iş sunucuya daha hiç gelmedi. Okuma doğrulandı, yazma doğrulanmadı.
>
> 23.59: ürün sahibi iPhone’da bir iş yazdı, üç saniye sonra sunucuya ulaştı. Yazma da doğrulandı, kodlama başladı.

## Onaylanan kararlar

Tasarımda yazmayan veya onu netleştiren seçimler. Ürün sahibi 1 Ocak 2027’de onayladı.

| Soru | Seçilen | Neden |
| --- | --- | --- |
| Liste ne zaman ortak alana geçer? | Davet bağlantısı hazırlanınca, şifreli olarak. Katılana kadar yalnız sen açabilirsin; iptal edersen kişisel listene döner | Ayşe katıldığında senin telefonun kapalı olsa da liste hemen gelir |
| Ortak listede eskiden tamamladığın kişisel işi yeniden açarsan? | Açık iş olduğu için ortak olur | Ortak listede duran açık işi yalnız birinizin görmesi yanıltır |
| Ayşe bıraktığında sende ne kalır? | Telefonuna en son ne geldiyse o. Bırakan taraf önce kendi değişikliklerini gönderir | Sunucudaki kopya hemen silinir; izin veya bekleme istenmez |
| Tek liste ortaklıktan çıkınca sunucudaki kopyası? | Karşı taraf Mim’i açıp listeyi kişisel olarak alınca silinir. O zamana kadar şifreli durur | Hemen silinseydi kapalı duran telefonda liste kaybolurdu |
| Ortak listeyi sildikten veya ortaklıktan çıkardıktan sonra “Geri al”? | Yok; önce sayfa sorar. Tek bir ortak işi silmede ve bitirmede “Geri al” eskisi gibi | Karşı telefon o arada listeyi almış olabilir |
| Bırakmak, iptal etmek ve katılmak için internet? | Gerekir. Ortak listeyi kullanmak için gerekmez | İki telefonun durumu ayrı düşmesin |
| Hesabındaki eski sürümlü telefonun? | Sen ortak liste kullanırken eşitlemesi durur, “Mim’i güncelle” yazar; görevleri yerindedir | 0.9, ortak listeye geçen işi silinmiş sanardı |
| Hesaptan çıkınca ortak listeler? | Telefonda kaldıysa sıradan liste gibi durur; aynı hesaba girince ortaklık sürer. Başka hesaba girilirse kişisel olur | Çıkış bırakmak değildir |
| Anahtarın tamamen kaybolursa (“Sıfırdan başla”)? | Ortak liste o hesapta açılamaz; bırakıp yeniden davet edilir. Ayşe’deki kopya durur | Ortak listenin anahtarı kişisel anahtarla korunuyor |
| Eski yedeği yüklemek ortak listeyi geri alır mı? | Hayır. Şu an ortak olan liste ve işlere dokunulmaz, yedekteki hâlleri atlanır. Yedekte ortak olup artık olmayan liste kişisel gelir; bağlı değilsen hepsi öyle | Onaylı kural: yedek, bağlı olduğun ortak listelere dokunmaz |
| Davetle giden mesaj | “Mim’de bir listeyi birlikte kullanalım. Bağlantı 24 saat geçerli:” ve bağlantı. Paylaşma penceresinde değiştirebilirsin | Çıplak bağlantı neyin nesi belli olmuyor |
| Adın boyu | 1–40 harf | Başlığa ve satırlara sığar |

**Ekranı çizilmemiş hâller.** Yeni görünüm yok; onaylı ekranlardaki aynı satır, kart ve boş ekran başka yazıyla çıkar.

| Yer | Durum | Yazı |
| --- | --- | --- |
| Liste adının altı | Bir günden uzun ulaşılamadı | “Değişiklikler gitmiyor” |
| | Davetin süresi doldu | “Davetin süresi doldu” |
| Davet gönderildi | Süresi doldu | “Davetin süresi doldu” · “Bu listeye kimse katılmadı. Yeni bir bağlantı gönderebilirsin.” · düğme “Yeni bağlantı gönder” |
| | İptal edilemedi | “Davet iptal edilemedi” · “İnternet yok. Bağlanınca yeniden dene.” |
| Davet et, Katıl, Bırak | Sunucu yanıt vermiyor | “Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.” |
| Katıl, Bırak | İnternet yok | “Katılma tamamlanamadı” veya “Bırakılamadı” · “İnternet yok. Bağlanınca yeniden dene.” |
| Davet bağlantısı | Kendi davetin | “Bu davet senin” · “Bağlantıyı birlikte kullanacağın kişi açmalı.” |
| | Açık davetin varken | “Açık bir davetin var” · “Bu davete katılmak için önce kendi davetini iptal et.” |
| | Hesap bilgisi okunamadı | “Davet açılamadı” · “Mim’i kapatıp aç, sonra bağlantıya yeniden dokun.” |
| | Zaten birlikte | “Zaten Ayşe ile birliktesin” · “Mim’de birlikte kullanım tek kişiyledir. Bu davete katılmak için önce onu bırakman gerekir.” |
| | Kendi açık davetin var | “Açık bir davetin var” · “Bu davete katılmak için önce kendi davetini iptal et.” |
| | İnternet yok | “Davet açılamadı” · “İnternet yok. Bağlanınca bağlantıya yeniden dokun.” |
| Kişi | Ortak liste kalmadı | “Ortak liste yok” |
| Ayarlar, Birlikte satırı | Davet bekliyor · açılamıyor | “Davet bekliyor” · “Açılamadı” |
| Kişi | Açılamıyor | “Ortak listeler açılamadı” · “Hesabın sıfırdan başladığı için eski anahtar yok. Bırakıp yeniden davet edebilirsin.” |
| Hesabı sil | Birlikte kullanılıyor | Ek cümle: “Birlikte kullanım da biter; ortak listeler iki telefonda kişisel olarak kalır.” |

Davet beklerken başka bir listedeki iki kişi simgesi de bekleyen daveti açar; ikinci liste katılmadan sonra paylaşılır.

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- **Girilmeden tek istek gitmez.** Davet bağlantısına dokunmak da bunu değiştirmez; testler `HttpOverrides` ile denetler.
- Davet gizlisi ve bağlantısı, anahtarlar, kişi adı, görev metni ve sunucu adresi günlüğe, hata raporuna ve depoya yazılmaz. Gizli yalnız bağlantının `#` sonrasında durur, hiçbir isteğe girmez.
- `/v1`’e yalnız ekleme yapılır. Sunucu uygulamadan önce dağıtılır ve 0.9 ile çalışmayı sürdürür.
- Kişisel hiçbir kaydın adı, kimliği veya etiketi ortak anahtarla şifrelenmez.
- Şüphede iş durur: iki kural çelişirse fazladan iş kalır, eksik kalmaz.
- Ada ek getirilmez (“Ayşe ile birlikte”); belgelerde örnek ad Ayşe’dir.

## Özellikle denenecek durumlar

Kullanan kişinin başına en olası beş durum ve olması gereken; her birinin testi yanında yazan görevdedir.

1. **Taşırken bağlantı kopar.** İş en az bir yerde durur, sonraki eşitlemede tek olur (Görev 7).
2. **Ortaklıktan çıkan liste yeniden paylaşılır.** Ayşe’deki eski kişisel kopya durur, yenisi ayrı gelir; ikisi karışmaz (Görev 6).
3. **Ayşe internetsizken listeye iş ekler, sen o sırada listeyi silersin.** İş onda listesiz kalır (Görev 6).
4. **WhatsApp bağlantının önizlemesini açar.** Davet harcanmaz (Görev 2).
5. **Katıl’a bastıktan sonra Mim kapanır.** Açılınca katılma tamamlanır; yeni davet gerekmez (Görev 8).

## Sözleşmeye eklenenler

Gövde, hata ve base64url kuralları 9a’daki gibidir. Yeni uygulama `X-Mim-Surum: 2` gönderir.

| İstek | Gövde → yanıt | Kural |
| --- | --- | --- |
| `POST /v1/alan` | `{alan, iz, davet}` → `{alan: AlanOzeti}` | Ortak alanı ve ilk daveti birlikte açar. Kimliği telefon verir; aynı istek yinelenirse aynı yanıt. Kişinin başka ortak alanı varsa 409 `zaten_birlikte` |
| `POST /v1/alan/{a}/davet` | `davet` → 204 | Öncekinin yerine yeni davet. İki üye varsa 409 `katildi` |
| `DELETE /v1/alan/{a}/davet` | 204 | İptal: alan tek üyeliyse alanla birlikte silinir. Biri katıldıysa 409 `katildi`, hiçbir şey silinmez |
| `POST /v1/davet/{no}/bak` | `{kanit}` → `{sarili, onizleme, bitis}` | Daveti harcamaz |
| `POST /v1/davet/{no}/katil` | `{kanit}` → `{alan: AlanOzeti}` | Üye yapar; `sarili` ve `onizleme` silinir. Aynı kişi yinelerse aynı yanıt |
| `DELETE /v1/alan/{a}` | 204 | Ortak alanı bütün değerleriyle siler; yoksa da 204. Kişisel alanda 400 `gecersiz_istek` |
| `GET /v1/ben` | yanıta `ortaklar: [{alan: AlanOzeti, uye}]` eklenir | 0.9 tanımadığı alanı okumaz |
| `GET /davet/{no}` | sayfa | Numaraya bakmaz, hep aynı sayfadır |
| `GET /.well-known/apple-app-site-association`, `/assetlinks.json` | JSON | Değerler ortam değişkeninden; yoksa 404 |

- `davet`: `{no, kanitOzeti, sarili, onizleme}`. `no` 16 bayt rastgele; bitiş anını sunucu koyar, 24 saat.
- Yanlış kanıt, süresi dolmuş, kullanılmış, iptal edilmiş ve hiç olmayan davet **aynı** yanıtı alır: 404 `davet_yok`. Kendi daveti 409 `kendi_davetin`, ortak alanı olan 409 `zaten_birlikte`.
- `sifirla` ortak alanda 400 `gecersiz_istek`: biri öbürünün kopyasını silemez.
- Ortak alanı olan kişinin `X-Mim-Surum: 1` gönderen telefonuna alan isteklerinde 426 `guncelle`.
- `DELETE /v1/ben` ve hesap silme sayfası, kişinin ortak alanını da siler.

**Davetin gizlisi** 32 bayt rastgeledir. HKDF-SHA256 ile iki değer türer: `mim/davet/1/sar` (ortak anahtarı ve önizlemeyi saran AES-256-GCM anahtarı) ve `mim/davet/1/kanit`. Sunucu yalnız kanıtın SHA-256 özetini tutar. Önizleme `{ad, liste, renk, sayi}` taşır.

```sql
-- 0002_davet.sql
create table davet (
  no uuid primary key,
  alan uuid not null unique references alan on delete cascade,
  kanit_ozeti bytea not null check (octet_length(kanit_ozeti) = 32),
  sarili bytea, onizleme bytea,
  bitis timestamptz not null,
  katilan uuid references kisi on delete cascade);
```

“Bir kişinin en çok bir ortak alanı” ve “bir alanın en çok iki üyesi” kuralları, kişiyi açıp silen işlerle aynı kilit altında denetlenir.

## Telefondaki veri

**Şema 6:**

| Tablo | Değişiklik |
| --- | --- |
| `liste`, `gorev` | `ortak` (evet/hayır, varsayılan hayır). Alt görev, görevininkine uyar |
| `degisiklik`, `esitlenen`, `yabanci` | `ortak`; anahtarın parçası olur. Aynı kimlik bir alanda “silindi”, öbüründe “bekliyor” olabilir |
| `kapanan_liste` (yeni) | ortaklıktan çıkarılan listenin kimliği ve `son`u; karşı taraf ortak alandan silene kadar durur, ekranlar göstermez |
| `ortaklik` (yeni, tek satır) | kişisel alanın kimliği (hesaptan çıkınca da durur, 5. kuraldaki kimlikler ondan türer); ortak alanın kimliği, nesli, sırası, ilk okuması; kişisel anahtarla sarılı ortak anahtar; `durum` (`katiliyor`, `birakiyor`, boş); davetin numarası, gizlisi ve bitişi; iki kişinin üye kimliği; karşıdakinin adı |

Ortak anahtarın ve davet gizlisinin açık hâli veritabanına yazılmaz.

**Kişisel alana eklenen türler:**

| Tür | Alanlar | Kimliği |
| --- | --- | --- |
| `ek` | `kayit`, `etiketler`, `sira` | v5(görev veya liste). Ortak işteki etiketlerin ve ortak listedeki sıran |
| `ortaklik` | `alan`, `anahtar`, `uye`, `davet`, `durum`, `haber` | v5(ortak alan). Telefonlarının ortak listeyi açması buna bağlıdır |
| `tasindi` | `an` | v5(liste veya ortak alan). “Bunu kişisele aldım” işareti |

**Ortak alandaki türler:** `liste` (`ad`, `renk`, `son`), `gorev` (etiket dışında her alan), `alt_gorev`, `uye` (`ad`). `liste.son` boştur, `kisisel` veya `listesiz` olur.

**Yedek biçimi 2:** `liste.ortak` ve `gorev.ortak` eklenir. `ortaklik` tablosu ve anahtar dosyaya girmez. Biçim 1 yüklenmeye devam eder.

## İki alanın kuralları

Alan içindeki birleştirme 9a’daki gibidir ve iki alanda ayrı ayrı çalışır; aynı adlı liste yalnız kendi alanında birleşir. Üstüne şunlar gelir:

1. **Okuma sırası:** kişisel, ortak; ortakta yeni bir şey varsa kişisel bir kez daha, orada da varsa ortak; yeni bir şey gelmeyince biter. Hepsi tek işlemde işlenir. Böylece taşınan işin silindiği görülüp yeni yeri görülmemiş olmaz. Ortak alan o sırada okunamıyorsa kişiselde silinen liste ve işler durur, değişiklikleri gönderilmez; ortak okununca karar verilir.
2. **Gönderme sırası:** iki alanın değerleri; kişiselde `tasindi`, ardından ortakta `son`; sonra iki alanın silmeleri. `tasindi` önce gittiği için `son`u görüp işareti görmeyen kişi karşı taraftır: ortak alanı o boşaltır. Değerleri öbür alana ulaşmamış kaydın silmesi gönderilmez.
3. **Açık iş listesine uyar:** listesi ortak olan açık iş ortaktır. Tamamlanmış ve çöpteki iş olduğu yerde kalır; yeniden açılınca 3. kurala girer.
4. **Taşınan işin bekleyen değişiklikleri** yeni yerine geçer, zamanları korunur.
5. **Kimlik yalnız kişiselden ortağa geçerken korunur.** Ortaktan kişisele geçen her kayıt ve serisi yeni kimlik alır: v5(kişisel alan, eski kimlik). İki telefonun aynı kimliği bulur; karşı taraftaki kopyayla çakışmaz. Bu yüzden aynı kimlik iki alanda canlıysa bu hep yarım kalmış paylaşmadır: ortaktaki kalır, kişiseldeki silinir. Kimlik iki yönde de korunsaydı, yarıda kesilen geri taşımada işin iki kopyası da silinebilirdi. Ortakta silinmiş kayıt kişiselde de kalkar; yalnız bütün alanları o silmeden yeni olan, yani yedekten geri gelen durur.
6. **Kişisele alma:** tek iş listeden çıkarılınca o iş; liste `son` alınca, ortak alan bitince veya kişi bırakınca telefondaki ortak kayıtlar (tamamlananlar ve çöptekiler de) 5. kuraldaki gibi kişisel olur. Alanların değişiklik zamanları korunur. `listesiz` ise iş listesiz kalır.
7. **Bir kez alınır:** `tasindi` işareti varsa yeniden alınmaz. İşareti daha göndermemiş telefon ile arada hiçbir şey kaçırmadan o an öğrenen telefon bunun dışındadır: ellerinde kalan iş hiç alınmamış iştir. Öbürlerinde yalnız bu telefonun gönderilmemiş işleri ve değişiklikleri yeni kimliğe geçer; yeni kimlikteki iş kalıcı silindiyse düzenleme bırakılır. Sildiğin iş böyle geri gelmez.
8. **Kapanan listenin kopyası:** `son`u koyan taraf kişisel kopyasını zaten almıştır. Karşı taraf da alınca, kişisel kopyaları gönderdikten sonra listeyi ve işlerini ortak alandan siler. Alanda tek kişi varsa `son` yazılmaz, hemen silinir.
9. **Listesi kalkmış ortak iş** telefonunda zaten duran kişide kişisel olur ve ortak alandan silinir; yeni gelen telefona gösterilmez.
10. **Aynı seriden iki açık iş** iki alana düşerse ortaktaki seride kalır, kişiseldeki tek seferlik olur.
11. **Sonraki seferin etiketi:** karşı tarafın açtığı sefer gelince, biten seferdeki kendi etiketlerin ona geçer.
12. **Ortak alan bitti mi:** alan isteği 404 `yok` dönerse `GET /v1/ben`’e de bakılır; ikisi de “yok” diyorsa bitmiştir. Başka hiçbir hata ortaklığı bitirmez.
13. **Bitmiş alan sunucuda yeniden görünürse** (yedekten dönmüştür) telefon onu yeniden siler.
14. **Ortak alan sürekli hata veriyorsa** kişisel eşitleme durmaz.

## Dosyalar

| Dosya | İşi |
| --- | --- |
| `sunucu/src/Mim.Sunucu/Birlikte/Davet.cs`, `BirlikteUclari.cs` | Ortak alan, davet, katılma, bırakma |
| `…/Birlikte/DavetSayfasi.cs`, `davet.html` | Davet sayfası ve `.well-known` |
| `…/Veri/goc/0002_davet.sql` | Tablo |
| `lib/features/esitleme/domain/alanlar.dart` | `enum Yer { kisisel, ortak }` ve her yerin türleri |
| `lib/features/esitleme/domain/tasima.dart` | 3–11. kurallar; veritabanı bilmez |
| `lib/features/esitleme/domain/davet.dart` | Gizli, sarma, kanıt, bağlantıyı yazma ve okuma |
| `lib/features/esitleme/data/birlestirici.dart`, `esitleyici.dart`, `sunucu.dart` | İki alan |
| `lib/features/birlikte/data/birlikte.dart` | Davet, katılma, paylaşma, çıkarma, bırakma |
| `lib/features/birlikte/presentation/` | Ekranlar |
| `lib/features/birlikte/data/paylasim.dart`, `PaylasimKanali.kt`, `PaylasimKanali.swift` | Telefonun paylaşma penceresi |
| `lib/app/disaridan_ac.dart`, `MainActivity.kt`, `SceneDelegate.swift` | Davet bağlantısını açma |
| `test/yardimci/` (üç telefonlu rastgele deneme, sahte sunucunun davetleri), `test_sunucu/` | Denemeler |

## Görev 1: Sunucuda ortak alan ve davet

**Sonuç:** İki kişi aynı alana yazar; üçüncü kişi için alan yoktur.

**Verdiği:** “Sözleşmeye eklenenler”deki `/v1` istekleri. `internal sealed class Davet(NpgsqlDataSource, TimeProvider)`: `AcAsync`, `YenileAsync`, `IptalAsync`, `BakAsync`, `KatilAsync`, `BirakAsync`.

- [x] Onaylanan kararlar `birlikte.md` ve `sunucu.md`’ye işlenir; `sunucu.md`’deki istek tablosu bu sözleşmeye uydurulur, “aynı kimlikle yazılır” cümlesi 5. kurala göre düzeltilir
- [x] Test yaz: aç, bak, katıl; iki kişi de yazar ve birbirinin yazdığını okur, üçüncü kişi aynı istekte 404 `yok` alır
- [x] Test yaz: `bak` iki kez çağrılınca davet harcanmaz; ikinci kişi katılınca üçüncüye `davet_yok`
- [x] Test yaz: yanlış kanıt, 24 saati dolan, yenilenen, iptal edilen ve olmayan davetin yanıtları birebir aynı
- [x] Test yaz: `POST /v1/alan` ve `katil` yinelenince aynı yanıt, tek alan, tek üyelik
- [x] Test yaz: iki kişi aynı anda katılır, biri girer; iptal ile katılma aynı anda gelir, ya alan yoktur ya iki üye vardır
- [x] Test yaz: kendi daveti `kendi_davetin`; ortak alanı veya açık daveti olan `zaten_birlikte`
- [x] Test yaz: katılınca `sarili` ve `onizleme` veritabanında boştur
- [x] Test yaz: bırakma, hesabı silme ve hesap silme sayfası ortak alanı değerleriyle siler, öbür kişinin kişisel alanına dokunmaz
- [x] Test yaz: ortak alanı olan kişiye sürüm 1 ile 426, sürüm 2 ile 200; ortak alanı olmayana sürüm 1 ile 200. `sifirla` ve `DELETE` yanlış türde 400
- [x] Test yaz: `Bakim` süresi dolan davetin `sarili` ve `onizleme`sini siler, alanı bırakır
- [x] Düştüğünü gör, yaz, geçtiğini gör: `cd sunucu && dotnet test`
- [x] Commit: `feat(sunucu): ortak alan ve davet`

## Görev 2: Davet sayfası

**Sonuç:** Bağlantı Mim’de açılır; Mim yoksa onaylı DavetSayfasi görünür.

- [x] Test yaz: `GET /davet/{no}` var olan ve olmayan numarada aynı baytları döner, veritabanına sormaz, daveti harcamaz
- [x] Test yaz: sayfada dış kaynak yok; CSP `default-src 'none'`, `Referrer-Policy: no-referrer`, `no-store`
- [x] Test yaz: iki `.well-known` dosyası `application/json`; yalnız `/davet/*` yolu Mim’e bağlı; ayar yoksa 404
- [x] Test yaz: istek günlüğünde davet numarası yok
- [x] Düştüğünü gör, yaz, geçtiğini gör. “Mim’de aç” gizliyi adres satırındaki `#`ten alır: Android’de `intent://` (yalnız `com.sefabarlas.mim` paketine), iPhone’da `com.sefabarlas.mim://`. İkisinde de yol `davet/<no>/<gizli>`’dir: `intent://` adresinde `#` başka iş görür, bu şema da ağa çıkmaz. Bağlantı eksikse yalnız `davet` gider, Mim “davet geçmiyor” der. Yeni ortam değişkenleri `MIM_APPLE_UYGULAMASI` ve `MIM_ANDROID_IMZASI`, `ornek.env` ve `compose.yml`’de açıklamasıyla, boş
- [x] Sayfa tuvaldeki DavetSayfasi ile açık ve koyu karşılaştırılır
- [x] Commit: `feat(sunucu): davet sayfası`

## Görev 3: Şema 6 ve yedek biçimi 2

**Verdiği:** yukarıdaki tablolar; `schemaVersion = 6`, `yedekBicimi = 2`.

- [x] Test yaz: şema 1–5’ten 6’ya geçişte her satır durur, hepsi kişiseldir, bekleyen değişiklikler bekler; yarıda kesilen geçiş yeniden açılınca tamamlanır
- [x] Test yaz: `bicim-1.json` yüklenir ve hepsi kişisel olur; `bicim-2.json` yazılıp geri okununca aynıdır; `ortaklik` tablosu ve anahtar dosyada yoktur
- [x] Düştüğünü gör, yaz, geçtiğini gör: `build_runner build`, `drift_dev schema dump`, `fvm flutter test test/features/gorev test/features/yedek`
- [x] Commit: `feat(gorev): şema 6 ve yedek biçimi 2`

## Görev 4: Davet gizlisi ve sunucu istemcisi

**Verdiği:** `DavetGizlisi.yeni()`, `.sar(no, anahtar, onizleme)`, `.coz(no, sarili, onizleme)`, `.kanit`, `.kanitOzeti`; `DavetBaglantisi(no, gizli).yaz(Uri sunucu)` ve `DavetBaglantisi? oku(Uri, sunucu)`. Sarılı değer davetin numarasına bağlıdır, başka davette açılmaz. `Sunucu`ya `alanAc`, `davetYenile`, `davetIptal`, `davetBak`, `davetKatil`, `alanSil`; `Ben.ortaklar`. Hatalar: `DavetYok`, `KendiDavetin`, `ZatenBirlikte`, `Katildi`. `SahteSunucu` aynı kuralları uygular.

- [x] Test yaz: sabit gizliyle sabit çıktılar `ornekler/davet.json` içinde; bir baytı değişen sarılı değer açılmaz
- [x] Test yaz: `oku` yalnız Mim’in kendi sunucu adresini ve kendi şemasını kabul eder; eksik, uzun veya bozuk gizli `null`
- [x] Test yaz: gizli hiçbir isteğin yolunda, başlığında ve gövdesinde, hiçbir hatanın metninde geçmez
- [x] Test yaz: yeni hata kodları doğru türe çevrilir; istekler `X-Mim-Surum: 2` taşır
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme`
- [x] Commit: `feat(esitleme): davet gizlisi ve istekleri`

## Görev 5: Depolar ortak kaydı tanır

**Verdiği:** `Batch.degisti` ve `kaldirildi` `Yer` alır. `Depo.kaydet` yeri kayıttan bulur ve ortak işin etiketini `ek` olarak işaretler. `ListeDeposu`: `ortakYap(liste)`, `ortakliktanCikar(liste)`, `ortakListeSil(liste)`. `GorevDeposu.guncelKimlik(kimlik)`: kişisele alınmış işin yeni kimliği. Taşımanın kendisi `tasima.dart` içindedir.

Sonraki görevlere kalanlar: `Birlestirici` iki alanı henüz ayırmaz; ortak listedeki kişisel (bitmiş) işin listesi kişisel alanda “silindi” görünür, listesini kaybetmemelidir (Görev 6). Listeyi çıkarmadan veya silmeden önce bekleyen değişiklikler gönderilir; yoksa karşı taraf onları göremez (Görev 8).

- [x] Test yaz: ortak listeye yazılan, taşınan ve orada yeniden açılan iş ortaktır; çıkarılan kişiseldir; alt görevleri onunla gider
- [x] Test yaz: taşıma tek işlemdir; eski alanda “silindi”, yenisinde bütün alanlar “bekliyor”. Ortağa geçerken kimlik aynı, kişisele geçerken yeni; alt görevleri, etiketleri ve serisi yeni kimliğe bağlı
- [x] Test yaz: kimliği yenilenen iş eski kimliğiyle sorulunca bulunur; açık görev ekranı, widget ve eski bildirim aynı işi açar
- [x] Test yaz: `ortakYap` tamamlanan ve çöpteki işleri kişisel bırakır; serinin yalnız açık seferi ortak olur
- [x] Test yaz: ortak işin etiketi ve ortak listenin sırası yalnız kişisel alanda işaretlenir
- [x] Test yaz: ortak listenin işi silinince çöpte durur, süresi dolunca veya çöp boşalınca `ek`i de kalkar
- [x] Test yaz: `listeSil` ortak listede çağrılamaz
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/gorev test/features/cop`
- [x] Commit: `feat(gorev): ortak liste ve görevler`

## Görev 6: İki alanın birleştirilmesi

**Verdiği:** `Birlestirici.ortakSifreleme`, `isle({required Okunan kisisel, Okunan? ortak, bool ortakBitti})`, `bekleyenler(Yer, {Asama? asama, …})`, `gonderildi(Yer, …)`, `saatiDuzelt(Yer, …)`, `bastan(Yer, nesil)`. `Tasima(kisisel, ortak, {kisiselAlan, simdi, bitti})`: `uygula()`, bağlar düzeldikten sonra `bitir()`.

Görev 7’ye kalanlar: `Esitleyici` şimdilik yalnız kişiseli eşitler. Sıra `Asama` × `Yer`dir; yazmanın yanıtında silinmiş kayıt varsa gönderme durur, yeniden okunur. Ortak alan okunamıyorsa `isle`ye boş verilir ve yalnız kişiselin değerleri gider. Hesaba girince `ben.ortaklar` ilk birleştirmeden önce öğrenilir. Rastgele denemede bakılacak iki sınır: işareti ortak alan okunamazken öğrenen telefonda, öbür telefonun hiç görmediği iş; iki kişinin aynı listeyi aynı anda çıkarması. Görev 9’a: yedekten gelen işin bütün alanları yükleme anıyla işaretlenir, yoksa 5. kural onu kaldırır.

- [x] Test yaz: “İki alanın kuralları” 3–11’in her biri için ayrı test; sonunda aynı kişinin iki telefonu aynı ve gönderecek bir şey kalmamış
- [x] Test yaz: ikimizde de “Ev” adlı liste varken ikisi ayrı durur; ortak “Ev” kişisel “Ev” ile birleşmez
- [x] Test yaz: ortaklıktan çıkan liste yeniden paylaşılınca karşı taraftaki kişisel kopya ve ortak liste yan yana durur, işleri karışmaz
- [x] Test yaz: internetsiz eklenen iş, liste o sırada silindiyse ekleyende listesiz kalır
- [x] Test yaz: kişisele alınıp kalıcı silinen iş, geç açılan ikinci telefon yüzünden geri gelmez
- [x] Test yaz: ikisi de aynı tekrarlayan işi bitirir, tek sonraki sefer açılır, herkesin etiketi kendindekidir
- [x] Test yaz: kişisel alanda duran, listesi ortak olan tamamlanmış iş “listesi yok” sayılmaz
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/esitleme`
- [x] Commit: `feat(esitleme): iki alanı birleştirme`

## Görev 7: Eşitleyici ve üç telefonlu deneme

**Kullandığı:** Görev 4 ve 6. **Verdiği:** `Esitleyici` iki alanı 1. ve 2. kuraldaki sırayla eşitler; `OrtaklikBitti` olayı.

Rastgele denemenin gösterdiği, kurallara eklenenler:

- Kapanan listeye başka telefonda yeni konmuş işi karşı taraf daha eski listesinde görüyorsa iş ortak alandan silinmez; yalnız bu telefonda kişisel olur ve ortak alan baştan okunur.
- Kapatıldıktan sonra yeniden paylaşılan liste için eski `tasindi` işareti geçmez; listenin yeniden açıldığı an işaretten yenidir.
- Kişiselde kalkan iş ortakta duruyorsa “silme” taşınmadır; kişisel tarafta o kayda yazılmış yeni bir değer onu geri getirmez.
- Listesini veya bütün alanlarını bilmediği ortak işi gören telefon ortak alanı baştan okur.

Bilinen sınırlar; hiçbirinde iş iki kişiden birden kaybolmaz:

- 90 günden uzun kapalı kalan telefon, arada silinenleri öğrenemez; elindeki eski iş geri gelebilir.
- İki kişi aynı listeyi aynı anda çıkarırsa ikisi de kopyasını alır, öbürünün son dakikadaki değişikliği karşıya geçmeyebilir.
- Liste silinirken bir telefonun daha paylaşıldığını bilmediği iş, elle çıkarılmış gibi olur: sahibinde listesiz kalır, karşı taraftan kalkar.
- Liste internetsizken çıkarılır veya silinirse o telefonda yeni yazılıp daha gitmemiş iş yalnız sahibinde kalır. İnternet varken önce eşitlenir.
- Ortaktan çıkarılan işe öbür telefonda o sırada eklenen alt görev gelmez.
- Paylaşıldığı öğrenilmiş ama ortak alanı daha okunamamış işi değiştiren, onu ortaktan kendine almış olur.
- Biten ortaklıkta aynı anda gelen kalıcı silme fazladan bir iş bırakabilir; birleşirken adı değişen listede iş iki kez görünebilir. Silinince biter.

Görev 8’e kalanlar: kişiselde `ortaklik` kaydı ilk kez aynı okumada gelirse işlemeden önce ortak alan da okunur. Girişte `ben.ortaklar` ilk birleştirmeden önce öğrenilir. Listeyi çıkarmadan veya silmeden önce eşitlenir; `karsiUye` eski kalırsa karşı taraf işleri kaybeder. `davetEt` `zaten_birlikte` alırsa bitmiş alan silinip yeniden denenir. Ortak anahtar tutmuyorsa ekran `Acilamiyor` gösterir.

- [x] Test yaz: taşımanın her adımından sonra bağlantı kopar (değer gitti, silme gitmedi; yanıt kayboldu) ve o arada kişinin ikinci telefonu eşitler, iki yönde de; iş hiçbir an eksilmez, sonunda tektir
- [x] Test yaz: 404 `yok` ve `ben`’de alan yoksa ortaklık biter; yalnız biri öyle diyorsa, 5xx’te ve internetsizken bitmez
- [x] Test yaz: ortak alan dolu, açılamıyor veya sürekli hatalıyken kişisel değişiklikler gider
- [x] Test yaz: sunucu yedekten dönünce (`bastan`) iki alan da eksiksiz yeniden dolar; bitmiş ortak alan yeniden silinir
- [x] Rastgele deneme: Sefa’nın iki telefonu ve Ayşe’ninki. 9a’daki adımlara davet, katılma, liste paylaşma, çıkarma, silme, iş taşıma, bırakma ve yeniden bağlanma eklenir. Her tur sonunda: Sefa’nın ikisi aynı; Ayşe’ninki yalnız ortak listelerde aynı; kalıcı silinmeyen hiçbir iş kaybolmamış; kişisel hiçbir ad öbür kişinin veritabanında ve ortak alanda yok
- [x] Rastgele deneme ilk seferde geçerse 1., 5. ve 7. kuralı sırayla kapatıp düştüğünü gör, geri al
- [x] Aynı deneme gerçek sunucuya karşı: `tool/esitleme-denemesi.sh`. `pg_dump` çıktısında görev, not, liste ve kişi adı yok; bırakınca ortak alandan satır kalmamış
- [x] Normal `flutter test` içindeki payı 60 saniyenin altında; uzun koşu `MIM_TUR` ile en az 1.000 tur
- [x] Commit: `feat(esitleme): ortak alanı eşitleme`

## Görev 8: Birlikte

**Verdiği:** `birlikteSaglayici`; `Stream<BirlikteBilgisi> izle()`, `davetEt(liste, ad)` → bağlantı, `yenidenGonder()`, `davetIptal()`, `davetBak(baglanti)` → önizleme, `katil(baglanti, ad)`, `paylas(liste)`, `ortakliktanCikar(liste)`, `listeSil(liste)`, `birak()`, `adDegistir(ad)`, `haberiKapat()`. `sealed BirlikteBilgisi`: `Yalniz`, `DavetBekliyor`, `Birlikte`, `Acilamiyor`.

- [x] Test yaz: davetten katılmaya iki telefon; ikisinde de “katıldı” haberi bir kez, kişinin öbür telefonunda kapatılınca burada da kapanır
- [x] Test yaz: davet gönderilemeden hata olursa liste kişisel kalır; yanıt kaybolursa yineleyince ikinci alan açılmaz
- [x] Test yaz: anahtar `katiliyor` durumuyla, katılma isteğinden önce kaydedilir; Mim o arada kapanırsa açılınca tamamlanır, davet geçmiyorsa iz kalmaz
- [x] Test yaz: bırakma kararı önce kişisel alana yazılır, sonra alan silinir; yarıda kalırsa kişinin herhangi bir telefonu sürdürür. “Ayşe bıraktı” haberi bırakanın kendi telefonlarında çıkmaz
- [x] Test yaz: iptal sırasında biri katıldıysa hiçbir şey silinmez, “katıldı” görünür
- [x] Test yaz: çıkıp aynı hesaba girince ortaklık sürer; başka hesaba girince ortak kayıtlar kişisel olur ve hiçbiri kaybolmaz; o arada bitmiş ortaklık girişten sonra kişisele döner
- [x] Test yaz: hesap silinince iki telefonda da listeler kişisel kalır
- [x] Test yaz: kişisel anahtar yenilenince ortak anahtarı bilen telefon onu yeniden sarar; bilen telefon yoksa `Acilamiyor`, bırakılabilir
- [x] Test yaz: karşı taraftan gelen iş hatırlatmayı ve widget’ı kurar, orada biten iş ikisini de kaldırır; yenilenen kimlikten sonra eski hatırlatma kalmaz
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/birlikte test/features/hesap test/app`
- [x] Commit: `feat(birlikte): davet, katılma ve bırakma`

## Görev 9: Yedek

- [x] Test yaz: bağlıyken yüklenen yedek ortak liste ve işlere dokunmaz; kişisel görevler o günkü hâle gelir, ortak işteki etiketler durur
- [x] Test yaz: yedekteki kişisel iş sonradan ortak olduysa ikinci kez gelmez
- [x] Test yaz: bağlı olmayan ve girilmemiş telefonda yedekteki ortak liste kişisel gelir
- [x] Düştüğünü gör, yaz, geçtiğini gör: `fvm flutter test test/features/yedek`
- [x] Commit: `feat(yedek): ortak listeler`

Yedek yükleme rastgele denemeye de girdi. Yedekteki silinmiş kişisel iş listesi artık ortaksa listesiz döner; yüklemek karşıya hiçbir şey göndermez.

## Görev 10: Bağlantı ve paylaşma penceresi

**Verdiği:** `Paylasim.ac(String metin)`; `DisaridanAcici.istek('davet/<no>#<gizli>')`; sayfadaki düğmeden gelen `davet/<no>/<gizli>` de aynı isteğe çevrilir.

- [x] Test yaz: bağlantı Mim kapalıyken, arkadayken ve açıkken aynı ekrana gider; yazılmakta olan görev taslağı durur
- [x] Test yaz: girilmemişken önce giriş, sonra Katıl; girişten vazgeçilirse davet unutulur, tek istek gitmez
- [x] Test yaz: bozuk ve başka adresli bağlantı Bugün’ü açar
- [x] Kotlin ve Swift testleri: bağlantı `#` sonrasıyla birlikte isteğe çevrilir; günlüğe yazılmaz
- [x] Android: `/davet/` için doğrulanmış bağlantı ve `com.sefabarlas.mim` şeması, Flutter’ın kendi bağlantı yakalaması kapalı. iPhone: `applinks` yetkisi ve aynı şema. Adres derleme ayarından gelir, depoda yoktur; `kurulum_test.dart` denetler
- [x] Hesapsız derleme iki platformda da bağlantısız derlenir ve açılır
- [x] Commit: `feat(birlikte): davet bağlantısı ve paylaşma`

## Görev 11: Ekranlar

**Sonuç:** Onaylı 20 ekranın Mim içindeki 19’u ve yukarıdaki çizilmemiş hâller.

- [x] Test yaz: iki kişi simgesi girilmemişken girişe, davet beklerken davete, yalnız listede paylaşmaya, ortak listede Kişi’ye gider; hesapsız derlemede görünmez
- [x] Test yaz: sayılar yalnız açık işlerdir; giriş kaldığı yerden sürer; ad boşken düğme kapalı, ad bir kez sorulur
- [x] Test yaz: ortak işaret Bugün’de, listelerde, görevde, aramada ve yazarken seçilen listenin çipinde; ekran okuyucu “Ayşe ile birlikte” der
- [x] Test yaz: görevi ortak listeye koyarken seçim sayfasındaki not görünür; ek onay istenmez
- [x] Test yaz: ortak listede “Sil” silme sayfasını açar; üç düğme doğru işi yapar; iki kez basınca tek istek gider
- [x] Test yaz: “Değişiklikler gitmiyor” bir günden sonra çıkar, eşitlenince kalkar
- [x] Test yaz: 2 kat yazı, 40 harflik ad, en az 48 dokunma alanı
- [x] Düştüğünü gör, yaz, geçtiğini gör (ekranlar testlerinden önce yazıldı; testler düşerken yalnız kendi buldukları hatalarda görüldü): `fvm flutter test test/features/birlikte test/features/listeler test/features/bugun test/features/ayarlar`
- [x] Golden: hepsi açık ve koyu; tuvalden farklar `dilim-09b-tasarim-karsilastirma.md` içine
- [x] Commit: `feat(birlikte): ekranlar`

## Görev 12: Bütün denetimler, inceleme ve belgeler

- [x] `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test`, `tool/esitleme-denemesi.sh`, `dotnet test`, Kotlin ve Swift testleri
- [x] Emülatör (Ayşe) ve simülatör (Sefa), yerel deneme sunucusuyla: davetten bırakmaya bütün akış, uçak modu, 0.9 verisinin üstüne kurulum, 0.9’un yeni sunucuyla eşitlenmesi. Süreler ve sonuçlar buraya yazılır
- [x] Bütün dal bağımsız bir gözle incelenir. Özellikle: kişisel veri sızması, iş kaybı, davetin kötüye kullanılması. Bulgular önce düşen testle düzeltilir
- [x] `AGENTS.md`, `README.md`, `docs/kurulum.md`, `docs/hesaplar.md`, `sunucu/README.md`; sürüm 0.10.0
- [x] Commit: `docs(birlikte): ortak liste ve kurulum`
- [x] **Onay:** dalı göndermek ve PR açmak; sonra birleştirmek (ürün sahibi 2 Ocak 2027: “dilim 9 ve 10’daki tüm işleri bitir, tamamlandığında sıra ile birleştir”)

**Sonuçlar (2 Ocak 2027):**

- Denetimler: 1.864 Dart testi, sunucunun 167 testi (2’si elle çalıştırılan deneme olduğu için atlanır), gerçek sunucuya karşı 24 rastgele tur, Kotlin ve Swift testleri geçti.
- Cihaz denemesi simülatörlerle yapıldı, gerçek telefonda değil. Android emülatörü davet etti, iPhone simülatörü katıldı: davet, giriş, katılma, ortak liste ve “katıldı” haberi; iPhone’un değişikliği iki saniyede sunucuda. Açık duran Mim sunucuya 60 saniyede bir sorar. Bağlantı kesikken biten iş bağlanınca gitti. Android bırakınca iPhone bir dakika içinde haberi gösterdi, liste ve işler kaldı.
- 0.9 yeni sunucuya girdi ve eşitlendi. Üstüne 0.10.0 kurulunca işler ve oturum yerinde kaldı.
- Hesapsız derleme iki platformda açıldı; hesap ve davet görünmüyor.
- Bağımsız inceleme bir ağır, dört önemli, beş küçük bulgu verdi. Dokuzu testle düzeltildi: karşıdaki bırakmışken çıkıp silmenin listeyi götürmesi, girilmemiş telefona yüklenen yedeğin ortak işleri ezmesi, yanıtı kaybolan katılma, açık davet varken yanlış ekran, çıkılmışken silmenin iki telefonu söylememesi, dolu alanda bırakamama, artık alan silinirken katılan, bitmeyen halka, ortaklık yokken sessiz kalan paylaşma.
- **Kabul edilen risk:** iPhone’da davet sayfasındaki “Mim’de aç” gizliyi `com.sefabarlas.mim` adresiyle verir. Aynı adresi alan kötü niyetli bir uygulama kuruluysa bağlantıyı o da okuyabilir. Doğrulanmış bağlantı çalıştığında bu düğmeye gerek kalmaz; davet tek kullanımlıktır ve beklenmeyen kişi katılırsa adı görünür.

**Denenmedi:** gerçek telefonlar, doğrulanmış bağlantının (`https`) Mim’de kendiliğinden açılması, 5.000 kayıt ve yavaş bağlantı. İlk ikisi Görev 13’tedir.

## Görev 13: Dağıtım, telefonlar ve kapanış

Gerçek görevler iki iPhone’dadır; Redmi yalnız deneme telefonudur.

- [x] **Onay:** sunucuda gece yedeğinin alındığına bakmak, iki yeni değişkeni `mim.env`’e eklemek ve yeni sunucuyu dağıtmak (2 Ocak 2027, `92fed6d`; Dilim 10’un sunucusu da bununla çıktı)
- [x] İki iPhone’daki 0.9 yeni sunucuyla eskisi gibi eşitlendi (2 Ocak 2027)
- [x] `.well-known` dosyaları dışarıdan açılır; Google’ın denetimi bağlı diyor, Apple’ın kopyası doğru (2 Ocak 2027)
- [x] **Onay:** Apple’da Mim’in kaydına **Associated Domains** yetkisini eklemek (2 Ocak 2027)
- [x] **Onay:** Redmi’ye imzalı sürüm kurmak. 2 Ocak 2027’de 0.9.0’ın üstüne 0.11.0 (6) kuruldu; açıldı, eşitlendi, davet bağlantısı doğrulandı, görevler yerinde
- [x] **Sen ve Ayşe:** 0.11.0 yüklenmeden önce iki iPhone’da **Şimdi yedekle**, dosya Mim klasörünün dışına kopyalanır, görev sayısı yazılır
- [x] **Onay:** TestFlight’a göndermek (**ios** iş akışı): 0.11.0 (7), 2 Ocak 2027
- [x] İki iPhone’da da 0.11.0’dan sonra görev sayısı aynı (ürün sahibi, 2 Ocak 2027)
- [x] **Deneme listesi:** iki uydurma işli “Deneme” listesi açılır, bağlantı WhatsApp’tan gönderilir. Davetten listeyi görmeye kadar süre ölçülür (hedef bir dakika). Önizleme daveti harcamamış olmalı. 2 Ocak 2027: katıldı; sunucuya göre davetin Mim’de açılmasından katılmaya dokuz saniye
- [ ] İkiniz aynı işi değiştirir, internetsiz yazar, tekrarlayan işi birlikte bitirirsiniz. Saatli iş iki telefonda da hatırlatır
- [ ] Ayşe’nin telefonunda senin kişisel listelerinden hiçbiri yok
- [x] Sunucudaki dökümde deneme işinin adı okunmuyor (2 Ocak 2027)
- [ ] Deneme listesi ortaklıktan çıkarılır, yeniden paylaşılır, sonra **Birlikte kullanmayı bırak**: liste iki telefonda da kalır, sunucuda ortak alan yoktur
- [ ] Gerçek listeni paylaşırsın; birkaç gün kullanılır
- [ ] Sana göster; onayınla dilim kapanır

## Bir şey ters giderse

| Durum | Yapılacak |
| --- | --- |
| Yeni sunucu açılmadı | Dağıtım komutu eskisine döner; yeni tablo eskisini bozmaz |
| Bağlantı Mim’de değil tarayıcıda açılıyor | Sayfadaki **Mim’de aç** çalışır; doğrulama sonra düzeltilir |
| Ortak listede iş eksik görünüyor | Kullanım durur, bırakılmaz. Öbür telefondaki ve sunucudaki sayıya bakılır; gerekirse yedek dosyası |
| 0.10.0 sorun çıkardı | 0.9’a dönülmez (şema 6’yı açamaz); düzeltilmiş sürüm gönderilir. Bu yüzden önce Redmi, sonra iki iPhone’un yedeği |

## Kabul ölçütleri

[birlikte.md](../urun/birlikte.md#kabul-ölçütleri) içindeki “Ortak liste (Dilim 9)” listesi. Hangi görevde kanıtlandığı:

| Ölçüt | Görev |
| --- | --- |
| Davetten ortak listeye, giriş dahil bir dakika; parola yok | 13 |
| Hesap silinince sunucuda kişiye ait kayıt kalmaz, görevler durur | 1, 8 |
| Görev, not, liste ve kişi adı sunucuda okunamaz; ayrılınca silinir | 7, 13 |
| Sunucu kapalıyken yazma, bitirme ve hatırlatma çalışır | 7, 12 |
| Ortak olmayan hiçbir şey öbür telefona gitmez | 6, 7, 13 |
| İnternetsiz değişiklikler birleşir, tekrarlayan iş iki kez açılmaz | 6, 7, 13 |
| Ayrılınca liste iki telefonda kalır, değişiklik gidip gelmez | 8, 13 |
| Önceki testler geçer; 0.8 verisinin üstüne kurulum kayıpsız | 3, 12 |

## Senden gerekecekler

1. Bu planın onayı. 1 Ocak 2027: verildi.
2. Kodlamadan önce: iPhone’unda “Deneme” adlı bir iş yazıp Mim’i bir dakika açık tutmak ve haber vermek.
3. Görev 13’te: Apple’daki yetki, iki iPhone’un yedeği, Ayşe ile birlikte yarım saatlik deneme.
