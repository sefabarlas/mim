# Yapım planı: Dilim 5, Ritim

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda Mim güne ritim verir: sabah o günün işlerini söyler, akşam aklında kalanı sorar, haftada bir tarihsiz işleri önüne getirir. Saatleri, gün bölümlerini, temayı ve kilit ekranını Ayarlar’dan değiştirirsin.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Günlük ritim, Bildirim planlayıcısı, Çözme kuralları), [ekran görüntüleri](../../design/ekranlar/README.md) ve [Mobil Sistem](../../design/sistem/mobil/README.md).

**Mimari:** Hangi günlük bildirimin ne diyeceğine saf Dart olan ritim planı karar verir; görevleri, ayarları ve zamanı dışarıdan alır. Dilim 2’deki tek kurucu onu görev hatırlatmalarıyla birlikte telefona kurar. Ayarlar tek değerdir: çözücü, planlayıcı ve ekranlar aynı kaynaktan okur.

**Teknolojiler:** Yeni paket yok.

## Belgelerden doğrulananlar

| Konu | Sonuç |
| --- | --- |
| Her gün tekrarlayan bildirim | İki platformda da tek yer tutar. Akşam sorusu ve haftalık bakış böyle kurulur, Mim açılmasa da gelir |
| Sabah özeti | Metni her gün başkadır, tekrarlayamaz; sonraki 7 gün ayrı ayrı kurulur |
| Android bildirim kanalı | “Rahatsız Etmeyin’de de göster” kanala verilir. Günlük bildirimler ayrı kanaldadır ki gece modunu delmesin |

## Her görevde geçerli kurallar

[Dilim 1](dilim-01-yakala-ve-gor.md#her-görevde-geçerli-kurallar), [Dilim 2](dilim-02-hatirlat.md#her-görevde-geçerli-kurallar), [Dilim 3](dilim-03-tekrarla.md#her-görevde-geçerli-kurallar) ve [Dilim 4](dilim-04-duzenle.md#her-görevde-geçerli-kurallar) kurallarının hepsi geçerlidir. Ek olarak:

- Şema 4’te kalır; ayarlar var olan `ayar` tablosundadır.
- Kurulu bildirim sayısı hiçbir anda Android’de 400’ü, iPhone’da 64’ü aşmaz: 390 / 54 görev, 7 sabah özeti, 3 öteki. Deneme bildirimi beklerken görevlerden bir yer alır.
- Görev veya ayar değişince günlük bildirimlerin metni de yenilenir.
- Varsayılan ayarlarla çözücünün bütün örnek cümleleri aynı sonucu verir.
- Yedek ve Çöp kutusu (Dilim 7) satırları o dilime kadar görünmez.

## Özellikle denenecek durumlar

1. **Özetten sonra değişen iş:** sabah özeti kurulduktan sonra biten, eklenen veya ertelenen iş metni değiştirir; bildirim düğmesinden de (Görev 3).
2. **Yedi gün açılmayan Mim:** son özetten önce “Mim’i bir kez aç” gelir; gösterecek iş yoksa gelmez (Görev 2).
3. **Telefon 08:30’da kapalıysa:** açılınca o sabahın özeti gelir, gelecek haftanınki onu ezmez (Görev 3).
4. **Gece 00:30 seçilirse:** “bu gece” ve “yarın gece”, o günün gecesidir; takvimde ertesi gündür (Görev 1).
5. **Adı gizliyken sabah özeti:** ilk işin adı da yazmaz (Görev 2).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/ayarlar/` | Ayarların değeri, deposu ve ekranları |
| `lib/features/hatirlatma/domain/ritim.dart` | Sabah özeti, akşam sorusu ve haftalık bakış; saf Dart |
| `lib/features/hatirlatma/data/` | Tekrarlayan bildirim, ayrı kanal, kurucu |
| `lib/features/haftalik/` | Haftalık bakış ekranı |
| `lib/features/yazma/` | Ayarlı gün bölümleri, dışarıdan açılan yazma alanı |

## Görev 1: Ayarlar ve gün bölümleri

**Sonuç:** Ayarlar telefonda durur; “yarın akşam” ayardaki saati alır.

- [x] Test yaz: hiçbir şey yazılmamışken varsayılanlar belgedekilerdir; yazılan değer okunur ve akışta yenilenir
- [x] Test yaz: tanınmayan değer varsayılana döner
- [x] Test yaz: çözücü ayarlı saatleri kullanır; tek günde, tekrarda ve yazma alanında
- [x] Test yaz: gece yarısından sonraya kurulan “gece” takvimde ertesi güne düşer
- [x] Test yaz: varsayılanlarla bütün örnek cümleler aynı kalır
- [x] Commit: `feat(ayarlar): ayarlar ve ayarlı gün bölümleri`

## Görev 2: Ritim planı

**Sonuç:** Verilen görevler, ayarlar ve saatle hangi günlük bildirimin ne zaman, hangi metinle geleceği bellidir.

- [x] Test yaz: özet o günün işlerini ve gecikenleri sayar; ilk saatli işi ve geciken sayısını söyler; işsiz güne özet yok
- [x] Test yaz: 7 gün; saati geçtiyse yarından başlar; bitmeyen iş sonraki günlerin gecikenidir, tekrarlayan iş bir kez sayılır
- [x] Test yaz: adı gizliyken özet ad yazmaz; adı noktayla biten iş iki nokta bırakmaz
- [x] Test yaz: akşam sorusu her gün, haftalık bakış seçilen günde ve tarihsiz iş varsa
- [x] Test yaz: kapatılan bildirim planda yoktur
- [x] Test yaz: kurulmayan ilk özet, sığmayan hatırlatmadan önceyse “uygulamayı aç” ona göredir
- [x] Commit: `feat(hatirlatma): sabah özeti, akşam sorusu ve haftalık bakış planı`

## Görev 3: Kurmak ve yenilemek

**Sonuç:** Telefonda kurulu olan her zaman plana eşittir, sınır aşılmaz.

- [x] Test yaz: günlük bildirimler kurulur; ikinci çalıştırma bir şey yapmaz; iş veya ayar değişince yalnız değişen yenilenir
- [x] Test yaz: dolu kapasitede toplam 400 ve 64; deneme beklerken de
- [x] Test yaz: “Kilit ekranında adı gizle” kurulu hatırlatmalara uygulanır, başlık “Bir hatırlatman var” olur
- [x] Test yaz: kaçan bu sabahın özeti durur, eskisi kalkar; tarihsiz iş kalmayınca ekrandaki haftalık bakış kalkar
- [x] Test yaz: günlük bildirimler Rahatsız Etmeyin’i delmez
- [x] Commit: `feat(hatirlatma): günlük bildirimleri kur ve yenile`

## Görev 4: Haftalık bakış

**Sonuç:** Tuvaldeki Haftalik.

- [x] Test yaz: bütün tarihsiz işler; önce listesizler, sonra liste sırasıyla; listesi sağda
- [x] Test yaz: Tarih ver tarihi yazar ve satır gider; Kalsın satırı kaldırır, işi değiştirmez; Sil geri alınır
- [x] Test yaz: hepsine bakılınca ve hiç iş yokken boş durum; Bitti Bugün’e döner
- [x] Commit: `feat(haftalik): Haftalık bakış`

## Görev 5: Dokununca

**Sonuç:** Sabah özeti Bugün’ü, akşam sorusu yazma alanını, haftalık bakış kendi ekranını açar.

- [x] Test yaz: uygulama kapalıyken ve açıkken üçü de doğru yeri açar
- [x] Test yaz: açık bir sayfa varken gelen dokunuş onun altında kalmaz; yazılan taslak durur
- [x] Test yaz: Mim açılınca sabah özeti ekrandan kalkar
- [x] Commit: `feat(hatirlatma): günlük bildirimlere dokununca`

## Görev 6: Ayarlar ekranları

**Sonuç:** Tuvaldeki Ayarlar, AyarBildirim, AyarGun ve AyarTema; Listeler’de Ayarlar düğmesi.

- [ ] Test yaz: Listeler’den açılır; Yedek ve Çöp kutusu satırları yok; kontrol satırı hazır mı söyler
- [ ] Test yaz: anahtarlar, saatler ve haftanın günü hemen kaydedilir; kapalı bildirimin saati sorulmaz
- [ ] Test yaz: bildirim izni kapalıysa Günlük bildirimler bunu söyler
- [ ] Test yaz: tema hemen değişir ve açılışta geçerlidir; durum çubuğu simgeleri ona uyar
- [ ] Test yaz: sürüm `pubspec.yaml` ile aynıdır; lisanslarda yazı tipi ve ikonlar vardır
- [ ] Golden: yeni ekranlar, açık ve koyu; 2 kat yazıda taşma yok
- [ ] Commit: `feat(ayarlar): Ayarlar, Günlük bildirimler, Gün bölümleri ve Tema`

## Görev 7: Deneme ve kapanış

- [ ] Android emülatörü: üç bildirim, dokunma, ayarlar, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [ ] 0.4.0 üstüne kurulumda görevler durur
- [ ] Tuvalle karşılaştır, farkları `dilim-05-tasarim-karsilastirma.md` içine yaz
- [ ] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.5.0
- [ ] Redmi Note 15: aşağıdaki liste (sen)
- [ ] iPhone: aşağıdaki liste (sen)
- [ ] Sana göster; onayınla dilim kapanır
