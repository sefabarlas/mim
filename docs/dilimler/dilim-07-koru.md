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

- [ ] Test yaz: Android geniş depolama izni istemez; iPhone’da Belgeler klasörü Dosyalar’da görünür, veritabanı orada değildir; bulut yedeği kuralı aynı
- [ ] Test yaz: iPhone’un klasörü gerçek dosyalarla; yarım yazılan dosya eskisinin yerine geçmez
- [ ] Android: klasör ve dosya seçici, kalıcı erişim, okuma, yazma, silme
- [ ] iPhone: dosya seçici
- [ ] Commit: `feat(yedek): Android klasörü ve iPhone Dosyalar`

## Görev 5: Ekranlar

**Sonuç:** Tuvaldeki altı ekran; Listeler ve Ayarlar’daki kapalı satırlar açılır.

- [ ] Test yaz: Çöp kutusu, geri getirme, boşaltma sayfası, boş hâl; Listeler ve Ayarlar’da sayı
- [ ] Test yaz: Yedek ekranı iki platformda; klasör seçme, şimdi yedekle, dosyadan ve listeden yükleme, vazgeçme
- [ ] Test yaz: klasöre ulaşılamadı hâli ve anlaşılır hata metinleri
- [ ] Golden: altı ekran, açık ve koyu; 2 kat yazıda taşma yok
- [ ] Commit: `feat(yedek): Çöp kutusu ve Yedek ekranları`

## Görev 6: Deneme ve kapanış

- [ ] Android emülatörü: çöp, klasör seçme, günlük yedek, yükleme, klasörün silinmesi, bozuk dosya; 0.6.0 üstüne kurulum, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [ ] Tuvalle karşılaştır, farkları `dilim-07-tasarim-karsilastirma.md` içine yaz
- [ ] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.7.0
- [ ] İlk sürümün kabul ölçütlerini tek tek gez, aşağıya yaz
- [ ] Redmi Note 15: aşağıdaki liste (sen)
- [ ] iPhone: aşağıdaki liste (sen)
- [ ] Sana göster; onayınla dilim kapanır
