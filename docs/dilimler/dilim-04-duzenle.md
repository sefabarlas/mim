# Yapım planı: Dilim 4, Düzenle

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda dört sekme de açılır. İşini listeye koyar, alt görevlere böler, etiketle ve aramayla bulursun; önündeki günleri Yaklaşan’da görürsün. Yazarken yine yalnız ad gerekir.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Ekranlar, Alt görev, etiket ve öncelik), [ekran görüntüleri](../../design/ekranlar/README.md) ve [Mobil Sistem](../../design/sistem/mobil/README.md).

**Mimari:** Gruplama, sıralama ve arama saf Dart’tır; zamanı dışarıdan alır. Listeler, etiketler ve alt görevler kendi depolarındadır; üç depo aynı işlem ve değişiklik kaydı tabanını kullanır. Bölüm başlıklı bütün ekranlar aynı görev dizisini kullanır, bu yüzden halka, kaydırma ve geri alma her yerde aynıdır.

**Teknolojiler:** Yeni paket yok.

## Her görevde geçerli kurallar

[Dilim 1](dilim-01-yakala-ve-gor.md#her-görevde-geçerli-kurallar), [Dilim 2](dilim-02-hatirlat.md#her-görevde-geçerli-kurallar) ve [Dilim 3](dilim-03-tekrarla.md#her-görevde-geçerli-kurallar) kurallarının hepsi geçerlidir. Ek olarak:

- Şema 4 olur; 1, 2 ve 3. sürümden geçişte hiçbir kayıt değişmez. Geçiş yalnız iki tablo ve bir boş sütun ekler.
- Bir serinin aynı anda tek açık görevi vardır; yeniden açma da bunu bozmaz.
- Liste veya etiket silmek görev silmez.
- Çöp kutusu (Dilim 7) ve Ayarlar (Dilim 5) satırları o dilimlere kadar görünmez.

## Özellikle denenecek durumlar

1. **Tekrarlayan görevin alt görevleri:** yeni sefere işaretsiz geçer; geri alınca eski işaretler döner (Görev 2).
2. **Tamamlananlar’dan yeniden açma:** sıradaki sefere dokunulmadıysa o kalkar ve iş seriye döner. Dokunulduysa açılan iş tek seferlik olur, seri sürer (Görev 3).
3. **Silinen listenin geri alınması:** arada başka listeye konan görev yerinde kalır (Görev 1).
4. **Listeden yazmak:** art arda yazılan bütün görevler o listeye gider; alan boş kapanınca liste taslakta kalmaz (Görev 8).
5. **Türkçe arama:** “IŞIK” yazınca da “isik” yazınca da “ışık” bulunur (Görev 7).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/shared/renk.dart` | Sekiz renk ve temadaki karşılığı |
| `lib/features/gorev/data/` | Şema 4; `depo.dart` ortak taban, `liste_deposu.dart`, `alt_gorev_deposu.dart` |
| `lib/features/gorev/domain/bolumler.dart` | Gün gün, liste bölümleri, tamamlananlar ve arama; saf Dart |
| `lib/features/yaklasan/`, `listeler/`, `arama/` | Yeni ekranlar |
| `lib/features/gorev/presentation/` | Alt görevler, liste ve düzenleme sayfaları |

## Görev 1: Şema 4, listeler ve etiketler

**Sonuç:** Liste ve etiketin adı ile rengi kaydedilir; silinince görevler kalır.

- [x] Test yaz: 1, 2 ve 3. sürümün kayıtları geçişten aynen çıkar; tekrarlayan görev dahil
- [x] Test yaz: liste eklenir, adı ve rengi değişir; görev sayısı yalnız açık görevlerdir
- [x] Test yaz: liste silinince görevleri listesiz kalır; geri alınca döner, arada başka listeye konan kalır
- [x] Test yaz: etiket silinince görevlerden kalkar; geri alınca aynı sırada döner
- [x] Test yaz: aynı adda ikinci liste veya etiket açılmaz (“İş” ile “iş”)
- [x] Test yaz: görevin listesi, önceliği ve etiketleri değişir; hepsi değişiklik kaydındadır
- [x] Test yaz: listesi olan tarihsiz görev Gelen kutusu’nda görünmez
- [x] Commit: `feat(gorev): listeler, etiketler ve şema 4`

## Görev 2: Alt görevler

**Sonuç:** Kabul ölçütü: alt görevli tekrarlayan görev tamamlanınca yeni seferin alt görevleri işaretsiz gelir.

- [x] Test yaz: eklenir, adı değişir, işaretlenir, taşınır, silinir ve geri alınır
- [x] Test yaz: ana görev tamamlanınca açık olanlar da tamamlanır; geri alınca yalnız onlar açılır
- [x] Test yaz: bütün alt görevler bitince ana görev açık kalır
- [x] Test yaz: yeni sefere sırasıyla ve işaretsiz geçer; geri alma yeni seferi alt görevleriyle kaldırır
- [x] Test yaz: yeni seferin alt görevine dokunulduysa geri alma onu bozmaz
- [x] Test yaz: bildirimden Tamamla da aynı sonucu verir
- [x] Commit: `feat(gorev): alt görevler`

## Görev 3: Yeniden açma

**Sonuç:** Tamamlanan iş yeniden açılabilir; bir seride iki açık görev oluşmaz.

- [x] Test yaz: yeniden açılan görev, onunla biten alt görevleriyle açılır; önceden bitmiş olan bitmiş kalır
- [x] Test yaz: sıradaki sefere dokunulmadıysa kalkar, iş seriye döner
- [x] Test yaz: sıradaki sefer ertelendiyse, düzenlendiyse veya açılan iş son sefer değilse iş seriden ayrılır, seri sürer
- [x] Test yaz: silinen sefer geri alınırken seride başka açık görev varsa yine tek kalır
- [x] Test yaz: yeniden açmanın geri alınması her şeyi eski hâline getirir
- [x] Commit: `feat(gorev): tamamlananı yeniden açma`

## Görev 4: Yaklaşan

**Sonuç:** Tuvaldeki Yaklasan ve YaklasanBos; dört sekme açık.

- [x] Test yaz: yarından başlayarak gün gün; gün içinde saatliler, sonra önceliğe göre saatsizler; “Saatsiz” günde bir kez
- [x] Test yaz: gece yarısı geçince yarının işleri kalkar
- [x] Test yaz: zaten yarın olan iş sola kaydırılmaz
- [x] Test yaz: BugunBitti’de “Yarına bak” Yaklaşan’ı açar; geri tuşu Bugün’e döner
- [x] Test yaz: satır ve blokta alt görev sayısı, liste ve etiket renkleri
- [x] Commit: `feat(yaklasan): gün gün yaklaşan işler`

## Görev 5: Listeler, Liste ve Etiket

**Sonuç:** Tuvaldeki Listeler, Liste, ListeBos, ListeDuzenle ve Etiket.

- [x] Test yaz: listeler açık görev sayılarıyla, etiketler renkleriyle görünür; Çöp kutusu ve Ayarlar yok
- [x] Test yaz: yeni liste adsız kaydedilmez, var olan ad söylenir; ilk boş renk seçili gelir
- [x] Test yaz: Liste’de Geciken, Tarihli ve Tarihsiz bölümleri; boş bölümün başlığı yok
- [x] Test yaz: düzenleme ve silme; silinince Listeler’e dönülür, Geri al çalışır
- [x] Test yaz: etiket ekranında o etiket satırda yinelenmez
- [x] Commit: `feat(listeler): Listeler, Liste ve Etiket`

## Görev 6: Tamamlananlar

**Sonuç:** Tuvaldeki Tamamlanan.

- [x] Test yaz: gün gün, yenisi üstte; solda bittiği saat
- [x] Test yaz: halkaya basınca yeniden açılır, Geri al çalışır
- [x] Test yaz: tamamlanmış görevin ekranında “Yeniden aç” vardır
- [x] Commit: `feat(listeler): Tamamlananlar`

## Görev 7: Arama

**Sonuç:** Tuvaldeki Ara ve AraYok.

- [x] Test yaz: ad, not ve alt görev adı; Türkçe büyük küçük harf; sözcük sırası önemsiz; iki kesme işareti aynı
- [x] Test yaz: açıklar ve tamamlananlar ayrı bölümde; silinen görünmez
- [x] Test yaz: görevden geri dönünce aranan durur
- [x] Commit: `feat(arama): görev, not ve alt görevlerde arama`

## Görev 8: Görev ekranı ve yazma alanı

**Sonuç:** Tuvaldeki Gorev, GorevBekliyor, GorevListe, GorevOncelik, GorevEtiket ve Yaz’daki liste simgesi.

- [x] Test yaz: Liste, Öncelik ve Etiketler satırları değeri gösterir, dokununca seçtirir ve hemen kaydeder
- [x] Test yaz: “Yeni liste” oradan açılır ve göreve verilir; vazgeçince seçime dönülür
- [x] Test yaz: alt görev ekleme; Enter bir sonrakini açar. Dokununca düzenlenir, uzun basınca taşınır, silinir
- [x] Test yaz: yazma alanında liste seçimi, çipi ve kaldırması; listeden açılınca o liste seçili gelir
- [x] Golden: yeni ekranlar ve sayfalar, açık ve koyu; 2 kat yazıda taşma yok
- [x] Commit: `feat(gorev): alt görevler, liste, öncelik ve etiketler görev ekranında`

## Görev 9: Deneme ve kapanış

- [x] Android emülatörü: ana akışlar, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [x] 0.3.0 üstüne kurulumda görevler durur
- [x] Tuvalle karşılaştır, farkları `dilim-04-tasarim-karsilastirma.md` içine yaz
- [x] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.4.0
- [ ] Redmi Note 15: aşağıdaki listenin 1., 2. ve 4. adımları ile alt görev eklemek sorunsuz (25 Aralık 2026, 0.7.0); 3., 5., 7. ve 8. adımlar, liste sıralaması ve işaretsiz arama sorunsuz (25 Aralık 2026, 0.7.1); büyük harfle arama (6) kaldı
- [ ] iPhone: aşağıdaki listenin 1. ve 3–6. adımları, liste silip geri almak sorunsuz (25 Aralık 2026, 0.7.0); Redmi listesinin 2., 5., 6. ve 7. adımları, seçim sayfalarının görünümü ve 0.7.1’deki liste sıralaması kaldı
- [ ] Sana göster; onayınla dilim kapanır

### Android emülatöründe görülen

Pixel 9 Pro emülatörü, sürüm derlemesi. İşletim sisteminin ekran klavyesi yüzer hâlde açıldı; alta yapışık klavyeyle yazılan yerin görünür kaldığı yalnız testle denetlendi.

- 0.3.0’daki altı görev, etiketleri, tekrarı ve kurulu hatırlatmaları güncellemeden sonra aynen durdu.
- Listeler’den “Ev” açıldı. Boş listeden art arda yazılan iki görev o listeye gitti; Gelen kutusu’nun sayısına girmedi.
- Art arda dokuz alt görev yazıldı. Uzun basıp sürükleyince taşındı, halka işaretledi, çarpı sildi.
- Görev tamamlandı, Tamamlananlar’dan yeniden açıldı: önceden işaretli tek alt görev işaretli, ötekiler açık döndü.
- Aynı göreve “Her gün” verilip tamamlandı: yarınki sefer 0/8 ile geldi; listesi, önceliği ve etiketi yanındaydı.
- Mim kapalıyken bildirimdeki Tamamla da aynısını yaptı: yarınki sefer 0/1 ile ve üç hatırlatmasıyla kuruldu.
- “AMPUL” araması hem açık hem tamamlanan seferi buldu; görevden geri dönünce aranan durdu.
- Liste silinince görevler durdu, tarihsiz olan Gelen kutusu’na düştü; Geri al hepsini listeye döndürdü. Etiketin rengi değişince her ekranda değişti.
- “Yarına bak” Yaklaşan’ı açtı, geri tuşu Bugün’e döndü. Yarınki iş sola kaydırılınca bir şey olmadı.
- Uçak modu, koyu tema ve 2 kat yazı sorunsuz.
- Denemede bulunan ve düzeltilen: yeni alt görevin ipucu yazılmış metin gibi koyu görünüyordu.

Kod yazılırken bulunan ve testiyle düzeltilen:

- Eski hata: boş Bugün’deki “İlk görevi yaz” yazma alanını sekme çubuğunun altında açıyordu; 0.3.0’da emülatörde de görüldü.
- Bölümün son işi bitince “Geri al” çubuğu kayboluyordu.
- İleri tarihli iş, saati bugün için geçmişse gecikmiş sayılıyordu.

### Redmi Note 15’te denenecekler

1. 0.4.0’ı eskisinin üstüne kur. Eski görevler, saatleri ve tekrarları durmalı; altta dört sekme olmalı.
2. Listeler’de bir liste aç, içinden art arda iki görev yaz. İkisi de listede olmalı, Gelen kutusu’nda olmamalı.
3. Bir göreve alt görevler ekle: Enter bir sonrakini açmalı, yazdığın yer klavyenin altında kalmamalı. Birine uzun basıp sürükle, birini çarpıyla sil, Geri al’a bas.
4. O göreve “Her gün” ver, birkaç alt görevi işaretle, tamamla. Yaklaşan’da yarınki iş işaretsiz alt görevlerle durmalı.
5. Listeler’den Tamamlananlar’ı aç, o işin halkasına bas. İş Bugün’e dönmeli, yarınki kalkmalı.
6. Ara’da “IŞIK” gibi büyük harfle bir şey ara; küçük harfle yazdığını bulmalı.
7. Yazma alanında liste simgesinden liste seç, çipini çarpıyla kaldır.
8. Bir listeyi sil; görevler durmalı, tarihsiz olanlar Gelen kutusu’na düşmeli. Geri al hepsini döndürmeli.

### iPhone’da denenecekler

Kod derleniyor ve ortak kurallar testlerden geçiyor, ama bu dilimin hiçbir parçası iPhone’da veya simülatörde çalışırken görülmedi. Önce [Dilim 2](dilim-02-hatirlat.md#iphoneda-denenecekler) ve [Dilim 3](dilim-03-tekrarla.md#iphoneda-denenecekler) listelerini bitir.

1. TestFlight’tan eskisinin üstüne kur. Eski görevler, saatleri ve tekrarları durmalı.
2. Yukarıdaki Redmi listesinin 2-8. adımlarını yap.
3. Alt görev yazarken iPhone klavyesine bak: tamam tuşu bir sonrakini açmalı, klavye arada kapanıp açılmamalı.
4. Liste, Etiket, Tamamlananlar, Ara ve görev ekranından sol kenardan kaydırarak dön.
5. Alt görev sürüklerken titreşim gelmeli ve ekran kendiliğinden geri gitmemeli.
6. Tekrarlayan ve alt görevli bir işi, Mim kapalıyken kilit ekranından Tamamla ile bitir. Yarınki iş işaretsiz alt görevlerle gelmeli.
7. Listeler, Liste, görev ekranı ve seçim sayfalarına açık, koyu ve en büyük yazıda bak.

## Bu dilimde olmayan

- Çöp kutusu yedinci, Ayarlar beşinci dilimdedir. Silinen görev yalnız 5 saniyelik Geri al ile döner.
- Listelerin sırası bu dilimde değiştirilemiyordu. Telefon denemesinden sonra, 25 Aralık 2026’da ürün sahibinin isteğiyle sürükleyerek sıralama eklendi.
- Liste cümleyle yazılmaz, simgesinden seçilir.
- Alt görevin tarihi, önceliği ve kendi hatırlatması yoktur.
