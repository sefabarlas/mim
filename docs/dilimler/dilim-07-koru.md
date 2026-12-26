# Yapım planı: Dilim 7, Koru

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda sildiğin iş 30 gün geri gelir ve görevlerin telefon kaybolsa da durur: Mim günde bir yedek alır, o dosya Android’de de iPhone’da da aynen açılır. İlk sürümün son dilimidir.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Veri ve yedek, Kabul ölçütleri) ve [ekran görüntüleri](../../design/ekranlar/README.md) (Cop, CopBosalt, CopBos, Yedek, YedekYukle, YedekHata).

**Mimari:** Yedek, veritabanındaki satırların kendisidir; sütunlar şemadan okunur, elle sayılmaz. Yükleme aynı satırları tek işlemde yazar. Klasöre yalnız dört iş yapan küçük bir arayüzden ulaşılır: adları say, oku, yaz, sil.

```
Mim açılır veya öne gelir
  → bugün yedek alınmadıysa: satırlar → JSON → klasör → geri okunup karşılaştırılır
  → 14’ten eski günlük yedekler silinir
  → çöpte 30 günü dolanlar kalıcı silinir

Yedekten yükle
  → dosya bellekteki boş bir veritabanına yüklenir (burada düşen, gerçek veriye hiç varmaz)
  → o anki veri yedeklenir ve geri okunur (olmadıysa durur)
  → tek işlem: eski satırlar silinir, yenileri yazılır, denetlenir
  → hatırlatmalar ve widget yeniden kurulur
```

**Teknolojiler:** Yeni Flutter paketi yok. Android’de sistemin klasör ve dosya seçicisi (Kotlin), iPhone’da Belgeler klasörü (`dart:io`) ve sistemin dosya seçicisi (Swift).

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- Şema 4’te kalır.
- Kullanıcının verisini silen veya değiştiren her davranışın testi koddan önce yazılır ve düştüğü görülür.
- Geniş depolama izni istenmez. Mim yalnız senin seçtiğin klasöre ve dosyaya ulaşır.
- Yedekte görev metni durur; günlükte ve hata raporunda durmaz.
- Seçilen klasörde Mim’in yazmadığı hiçbir dosya silinmez, değiştirilmez.
- Yedek başarısızsa sessiz kalınmaz; Ayarlar’da ve Yedek ekranında yazar.

## Yedek dosyası

Adı `mim-gunluk-2026-12-24-031005.json`. Elle alınan `mim-elle-…`, yüklemeden önce alınan `mim-yukleme-oncesi-…`.

```json
{"uygulama":"com.sefabarlas.mim","bicim":1,"surum":"0.7.0","tur":"gunluk","an":"2026-12-24T00:10:05.000Z","sayi":{"gorev":42,"liste":3,"etiket":4},
"veri":{"liste":[…],"gorev":[…],"alt_gorev":[…],"etiket":[…],"gorev_etiket":[…],"ayar":[…]}}
```

- İlk satır özettir; liste ekranı dosyanın yalnız başını okur.
- `veri` içindeki adlar veritabanının tablo ve sütun adlarıdır. Boş alan yazılmaz.
- `bicim`, veritabanına sütun veya tablo eklendikçe artar. Eski biçim hep açılır: olmayan sütun varsayılanını alır. Yeni biçim eski Mim’de “Önce Mim’i güncelle” der.
- Girmeyenler: değişiklik kaydı, kurulu hatırlatmalar ve telefona özel ayarlar (izin adımları, Odak anahtarı, yedek klasörü, günlük yedek anahtarı).

## Özellikle denenecek durumlar

1. **Bir telefonda alınan yedek ötekinde:** bütün alanlar aynen gelir; yeniden yedeklenince aynı `veri` çıkar (Görev 2).
2. **Şemaya sütun eklenir, yedek unutulur:** test düşer (Görev 2).
3. **Yarım kalmış, başka uygulamanın, daha yeni sürümün dosyası; olmayan listeye bağlı görev; bir seride iki açık iş:** hiçbir satır değişmeden reddedilir (Görev 2).
4. **Yüklemenin ortasında hata:** eski veri aynen durur (Görev 2).
5. **O anki verinin yedeği alınamadı:** yükleme başlamaz (Görev 3).
6. **Seçilen klasörde başka dosyalar, adı Mim’inkine benzeyen dosya:** temizlikten sonra durur (Görev 3).
7. **Çöpteki tekrarlayan iş döner, serisinde başka açık iş vardır:** dönen tek seferlik olur (Görev 1).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/cop/data/cop_deposu.dart` | Çöpü okur, geri getirir, kalıcı siler |
| `lib/features/cop/presentation/cop_ekrani.dart` | Çöp kutusu ve boşaltma sayfası |
| `lib/features/yedek/domain/yedek_dosyasi.dart` | Dosyanın adı, özeti ve hataları; saf Dart |
| `lib/features/yedek/data/yedek_verisi.dart` | Veritabanından satırlar, satırlardan veritabanı |
| `lib/features/yedek/data/yedek_yeri.dart` | Klasör ve dosya seçici: Android, iPhone |
| `lib/features/yedek/data/yedekci.dart` | Günlük yedek, temizlik, yükleme |
| `lib/features/yedek/presentation/` | Yedek ekranı ve yükleme sayfası |
| `lib/app/koruma_bekcisi.dart` | Açılınca ve öne gelince günlük işler |
| `android/…/YedekKlasoru.kt`, `ios/Runner/YedekDosyasi.swift` | Seçiciler; Android’de okuma ve yazma |

## Görev 1: Çöp kutusu verisi

**Sonuç:** Silinen görev 30 gün durur, geri gelir veya geriye yalnız silindi bilgisi kalarak silinir.

- [x] Test yaz: çöptekiler yeni silinenden eskiye; kalan gün 30’dan 1’e; süresi dolan görünmez
- [x] Test yaz: geri gelen görev alt görevleri, etiketleri, listesi ve serisiyle döner; geri alınca aynı silinme anıyla çöpe döner
- [x] Test yaz: seride başka açık iş varsa dönen görev tek seferlik olur
- [x] Test yaz: kalıcı silme görevi, alt görevleri, etiket bağlarını ve hatırlatma satırlarını siler; değişiklik kaydında yalnız silindi bilgisi kalır; başka göreve dokunmaz
- [x] Test yaz: süresi dolan silinir, 29 gün 23 saatlik durur; boşaltma yalnız sayfada sayılanları siler
- [x] Commit: `feat(cop): silinen görev 30 gün durur, sonra kalıcı silinir`

## Görev 2: Yedek dosyası

**Sonuç:** Veri dosyaya, dosya veriye eksiksiz döner; bozuk dosya veriye dokunmaz.

- [x] Test yaz: gidiş dönüş; örnek veri her tablonun her sütununu doldurur
- [x] Test yaz: yedeklenen sütunların listesi biçim numarasıyla sabittir; yeni sütun veya tablo testi düşürür
- [x] Test yaz: depodaki örnek dosya (biçim 1) açılır ve beklenen veriyi verir
- [x] Test yaz: yalnız paylaşılan ayarlar girer; yükleme telefona özel ayarlara dokunmaz
- [x] Test yaz: reddedilen dosyalar ve metinleri; her birinden sonra veritabanı satır satır aynı
- [x] Test yaz: yüklemenin değişiklik kaydı: gelen, değişen ve kalkan kayıtlar
- [x] Commit: `feat(yedek): yedek dosyası ve tek işlemde yükleme`

## Görev 3: Yedekleme

**Sonuç:** Günde bir yedek, son 14’ü, yükleme öncesi yedek ve hata hâli.

- [x] Test yaz: gün içinde bir kez; ertesi gün yeniden; kapalıyken veya klasör yokken almaz
- [x] Test yaz: yazılan geri okunur; farklıysa yedek alınmamış sayılır
- [x] Test yaz: 15. günlük yedekte en eskisi silinir; elle alınan, yükleme öncesi alınan, başka uygulamanın ve adı benzeyen dosyalar durur
- [x] Test yaz: klasöre ulaşılamayınca hata yazılır, sonraki başarıda kalkar
- [x] Test yaz: yükleme öncesi yedek alınamazsa yükleme başlamaz
- [x] Test yaz: açılınca ve öne gelince günlük yedek ve süresi dolanlar; yüklemeden sonra hatırlatmalar ve widget yeni veriyle
- [x] Commit: `feat(yedek): günlük yedek, temizlik ve geri yükleme`

## Görev 4: Telefon tarafı

**Sonuç:** Android’de seçilen klasör, iPhone’da Dosyalar’daki Mim klasörü.

- [x] Test yaz: Android geniş depolama izni istemez; iPhone’da Belgeler klasörü Dosyalar’da görünür, veritabanı orada değildir; bulut yedeği kuralı aynı
- [x] Test yaz: iPhone’un klasörü gerçek dosyalarla; yarım yazılan dosya eskisinin yerine geçmez
- [x] Android: klasör ve dosya seçici, kalıcı erişim, okuma, yazma, silme
- [x] iPhone: dosya seçici
- [x] Commit: `feat(yedek): Android klasörü ve iPhone Dosyalar`

## Görev 5: Ekranlar

**Sonuç:** Tuvaldeki altı ekran; Listeler ve Ayarlar’daki kapalı satırlar açılır.

- [x] Test yaz: Çöp kutusu, geri getirme, boşaltma sayfası, boş hâl; Listeler ve Ayarlar’da sayı
- [x] Test yaz: Yedek ekranı iki platformda; klasör seçme, şimdi yedekle, dosyadan ve listeden yükleme, vazgeçme
- [x] Test yaz: klasöre ulaşılamadı hâli ve anlaşılır hata metinleri
- [x] Golden: altı ekran, açık ve koyu; 2 kat yazıda taşma yok
- [x] Commit: `feat(yedek): Çöp kutusu ve Yedek ekranları`

## Görev 6: Deneme ve kapanış

- [x] Android emülatörü: çöp, klasör seçme, günlük yedek, yükleme, klasörün silinmesi, bozuk dosya; 0.6.0 üstüne kurulum, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [x] Tuvalle karşılaştır, farkları `dilim-07-tasarim-karsilastirma.md` içine yaz
- [x] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.7.0
- [x] İlk sürümün kabul ölçütlerini tek tek gez, aşağıya yaz
- [ ] Redmi Note 15: aşağıdaki listenin 1., 2., 3. ve 6. adımları, koyu tema ve en büyük yazı sorunsuz (25 Aralık 2026, 0.7.0); 7–9. adımlar sorunsuz (25 Aralık 2026, 0.7.1); ertesi gün isteyen 4 ve 5 kaldı
- [ ] iPhone: güncelleme, Mim klasöründe yalnız yedek dosyaları ve Redmi yedeğinin yüklenmesi, listedeki yedeğin yüklenmesi ve çöp kutusu sorunsuz (25 Aralık 2026, 0.7.0); iPhone yedeğini Redmi’de yüklemek (6), iCloud Drive (7), seçiciden vazgeçmek (8) ve VoiceOver kaldı
- [ ] Sana göster; onayınla dilim kapanır

### Android emülatöründe görülen

Pixel 9 Pro emülatörü, Android 16, sürüm derlemesi. Gün geçişleri saat ileri alınarak denendi.

- 0.6.0’daki görevler, listesi, etiketleri, tekrarı, alt görevi ve koyu tema güncellemeden sonra durdu. 0.6.0’da silinen iki görev Çöp kutusu’nda “30 gün kaldı” ile çıktı.
- Çöpten geri getirme, Geri al ve boşaltma çalıştı; alt görevli iş alt göreviyle döndü. Silinmesinden 28 gün sonra “2 gün kaldı” yazan görev, 30 günü dolunca Mim öne gelince kalktı.
- Sistemin klasör seçicisinde yeni klasör açıldı, seçildi, ilk yedek hemen alındı. Vazgeçince bir şey değişmedi. Klasör değiştirilince eskisinin erişim izni bırakıldı.
- Ertesi gün öne gelince günlük yedek alındı ve 18 günlük yedekten en eski dördü silindi. Klasördeki `fatura.pdf`, yedek adıyla kaydedilmiş bir not ve adı benzeyen kopya yerinde kaldı; yükleme öncesi yedekler de durdu.
- Yüklemede silinen görev, tema ve hatırlatmaları geri geldi; “yükleme öncesi” yedek oluştu. Depodaki biçim 1 örnek dosyası da dosyadan açıldı.
- Yarım dosya, daha yeni biçim ve başka uygulamanın dosyası ayrı ayrı nedeniyle reddedildi.
- Klasör yerinden kaldırılınca “Yedek alınamadı” göründü ve yükleme başlamadı. Klasör yerine konup telefon yeniden başlatılınca izin sürdü ve yedek alındı.
- 3000 görevli yedek birkaç saniyede yüklendi; sonrasında Mim’in açılışı 0,3 saniyeydi.
- Yukarıdakiler uçak modunda denendi. Koyu tema, 2 kat yazı ve geri tuşu sorunsuz; dolu Çöp kutusu’nun 2 kat yazılı hâli yalnız test görüntüsünde görüldü. Uygulamanın depolama ve internet izni yok; günlükte görev adı geçmedi.
- Silinip yedekten dönen görevin hatırlatması, Mim’in süreci kapalıyken dakikasında geldi. Klasörsüz “Şimdi yedekle” önce klasörü seçtirdi, sonra yedek aldı.

Denemede bulunan ve düzeltilen: reddedilen dosyanın nedeni 4 saniyede kayboluyordu; artık 8 saniye durur, testi var.

Denenmeyen: Google Drive gibi bulut klasörü, SD kart, dolu depolama, yükleme sürerken telefonun kapanması, Android 16’dan eski sürümler, TalkBack.

### Redmi Note 15’te denenecekler

1. 0.7.0’ı eskisinin üstüne kur. Eski görevler, saatleri ve tekrarları durmalı.
2. Bir görev sil. Listeler › Çöp kutusu’ndan geri getir; saati ve alt görevleriyle dönmeli.
3. Ayarlar › Yedek › Klasör’e bas, Belgeler içinde “Mim” diye klasör aç ve seç. Hemen bir yedek görünmeli.
4. Ertesi gün Mim’i aç. İkinci günün yedeği de listede olmalı.
5. Birkaç görevi değiştir ve sil, dünkü yedeği yükle. Dünkü hâl gelmeli; listede “yükleme öncesi” yazan bir yedek olmalı. Onu yükleyip bugüne dön.
6. Birkaç dakika sonrasına görev yaz, yedekle, görevi sil, yedeği yükle. Hatırlatma saatinde gelmeli.
7. Dosyalar uygulamasında Mim klasörünün adını değiştir. Yedek ekranı ulaşamadığını söylemeli; klasörü yeniden seçince düzelmeli.
8. Telefonu yeniden başlat; Yedek ekranı klasörü hâlâ tanımalı.
9. Dosyadan yükle’de bir fotoğraf veya PDF seçmeyi dene; seçilemezse de, seçilip reddedilirse de olur.
10. Koyu temada ve en büyük yazıda Çöp kutusu ile Yedek ekranına bak.

### iPhone’da denenecekler

Kod imzasız derleniyor; klasör işlemleri Mac’te gerçek dosyalarla test ediliyor. Telefonda denenen ve kalan adımlar yukarıdaki “iPhone” satırındadır. Yeni bir Apple yetkisi gerekmez.

1. TestFlight’tan eskisinin üstüne kur. Eski görevler durmalı.
2. Mim’i aç, Ayarlar › Yedek’e gir. Klasör satırı olmamalı, bugünün yedeği listede durmalı.
3. Dosyalar uygulaması › iPhone’umda › Mim. İçinde yalnız `mim-….json` dosyaları olmalı; başka bir şey (özellikle `.sqlite`) görürsen söyle.
4. Bir görev sil, listedeki yedeği yükle; görev ve hatırlatması dönmeli.
5. Redmi’de alınan bir yedeği kendine gönder, iPhone’da Dosyalar’a kaydet, “Dosyadan yükle” ile seç. Görevler, alt görevler, listeler, etiketler ve tekrarlar aynı gelmeli.
6. Tersini yap: iPhone’un dosyasını Redmi’de yükle.
7. Dosyayı iCloud Drive’dan da seçmeyi dene; henüz inmemiş dosya da açılmalı.
8. Dosya seçiciden vazgeç; bir şey değişmemeli.
9. Çöp kutusu’nda geri getir ve boşalt.
10. İki ekrana açık, koyu, en büyük yazıda ve VoiceOver ile bak.

## İlk sürümün kabul ölçütleri

[Ölçütler](../urun/ilk-surum.md#kabul-ölçütleri) gerçek bir Android telefon ve gerçek bir iPhone ister. İki telefonda da doğrulananın kutusu işaretlenir. 25 Aralık 2026’daki durum, 0.7.0 ile:

| Ölçüt | Testle | Android emülatöründe | Telefonda bekleyen |
| --- | --- | --- | --- |
| Widget’tan Kaydet’e 5 saniye | Ölçülemez; yazma alanının klavyesiyle açıldığı testte | Dokunuştan klavyeye en çok 0,94 sn (Dilim 6) | Tamam: ikisinde de 5 saniyeyi geçmedi |
| 200 örnek cümle, dokuz örnek içinde | Geçiyor: `ornekler.csv`, 200’den çok cümle | Birkaç cümle yazıldı | Kısa bir deneme yeter |
| Uçak modunda her özellik | Uygulamanın internet izni olmadığı testte | Her dilim uçak modunda denendi | İkisinde de |
| 200 saatli görevde kapasite | Geçiyor: Android 200, iPhone 54, 18 görevde üçer | 200 görevde 390 hatırlatma kuruldu (Dilim 2) | iPhone’da gerçek sınır |
| Gece boyu Redmi’de en çok 1 dakika sapma | Testle görülemez | Görülemez | Tamam: sekiz saat kapalı ekranda en çok 2 saniye (26 Aralık 2026) |
| Yeni seferin alt görevleri işaretsiz | Geçiyor | Görüldü (Dilim 4) | Tamam: ikisinde de işaretsiz geldi |
| Uygulama kapalıyken bildirimden Tamamla | Geçiyor | Görüldü (Dilim 3 ve 4) | İkisinde de bitirdi ve yarına geçti; yarınkinin gelmesi görülecek |
| Yeniden başlayınca hatırlatmalar | Sistemin işi, testle görülemez | Görüldü (Dilim 2, 3 ve 5) | Tamam: ikisinde de Mim açılmadan geldi |
| Bir ay ertelenen, kaçan, biten günlük görev | Geçiyor: `bir_ay_test.dart` | Birkaç günlük kısmı (Dilim 3) | Kullandıkça görülecek |
| Android yedeği iPhone’da aynen açılır | Gidiş dönüş her tablonun her sütunuyla geçiyor; dosyada platforma bağlı alan yok | Android’de alınıp Android’de yüklendi | Tamam: Redmi’nin yedeği iPhone’a yüklendi |
| Büyük yazı, ekran okuyucu, koyu tema | 2 kat yazı, iki tema ve düğme adları testte | Büyük yazı ve koyu tema görüldü; TalkBack denenmedi | Büyük yazı ve koyu temada birkaç ekrana ikisinde de bakıldı; ekran okuyucu hiç denenmedi |
