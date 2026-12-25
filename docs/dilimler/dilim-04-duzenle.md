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
5. **Türkçe arama:** “IŞIK” yazınca “ışık” bulunur, “İğne” ile “ığne” karışmaz (Görev 7).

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

- [ ] Test yaz: yarından başlayarak gün gün; gün içinde saatliler, sonra önceliğe göre saatsizler; “Saatsiz” günde bir kez
- [ ] Test yaz: gece yarısı geçince yarının işleri kalkar
- [ ] Test yaz: zaten yarın olan iş sola kaydırılmaz
- [ ] Test yaz: BugunBitti’de “Yarına bak” Yaklaşan’ı açar; geri tuşu Bugün’e döner
- [ ] Test yaz: satır ve blokta alt görev sayısı, liste ve etiket renkleri
- [ ] Commit: `feat(yaklasan): gün gün yaklaşan işler`

## Görev 5: Listeler, Liste ve Etiket

**Sonuç:** Tuvaldeki Listeler, Liste, ListeBos, ListeDuzenle ve Etiket.

- [ ] Test yaz: listeler açık görev sayılarıyla, etiketler renkleriyle görünür; Çöp kutusu ve Ayarlar yok
- [ ] Test yaz: yeni liste adsız kaydedilmez, var olan ad söylenir; ilk boş renk seçili gelir
- [ ] Test yaz: Liste’de Geciken, Tarihli ve Tarihsiz bölümleri; boş bölümün başlığı yok
- [ ] Test yaz: düzenleme ve silme; silinince Listeler’e dönülür, Geri al çalışır
- [ ] Test yaz: etiket ekranında o etiket satırda yinelenmez
- [ ] Commit: `feat(listeler): Listeler, Liste ve Etiket`

## Görev 6: Tamamlananlar

**Sonuç:** Tuvaldeki Tamamlanan.

- [ ] Test yaz: gün gün, yenisi üstte; solda bittiği saat
- [ ] Test yaz: halkaya basınca yeniden açılır, Geri al çalışır
- [ ] Test yaz: tamamlanmış görevin ekranında “Yeniden aç” vardır
- [ ] Commit: `feat(listeler): Tamamlananlar`

## Görev 7: Arama

**Sonuç:** Tuvaldeki Ara ve AraYok.

- [ ] Test yaz: ad, not ve alt görev adı; Türkçe büyük küçük harf; sözcük sırası önemsiz; iki kesme işareti aynı
- [ ] Test yaz: açıklar ve tamamlananlar ayrı bölümde; silinen görünmez
- [ ] Test yaz: görevden geri dönünce aranan durur
- [ ] Commit: `feat(arama): görev, not ve alt görevlerde arama`

## Görev 8: Görev ekranı ve yazma alanı

**Sonuç:** Tuvaldeki Gorev, GorevBekliyor, GorevListe, GorevOncelik, GorevEtiket ve Yaz’daki liste simgesi.

- [ ] Test yaz: Liste, Öncelik ve Etiketler satırları değeri gösterir, dokununca seçtirir ve hemen kaydeder
- [ ] Test yaz: “Yeni liste” oradan açılır ve göreve verilir; vazgeçince seçime dönülür
- [ ] Test yaz: alt görev ekleme; Enter bir sonrakini açar. Dokununca düzenlenir, uzun basınca taşınır, silinir
- [ ] Test yaz: yazma alanında liste seçimi, çipi ve kaldırması; listeden açılınca o liste seçili gelir
- [ ] Golden: yeni ekranlar ve sayfalar, açık ve koyu; 2 kat yazıda taşma yok
- [ ] Commit: `feat(gorev): alt görevler, liste, öncelik ve etiketler görev ekranında`

## Görev 9: Deneme ve kapanış

- [ ] Android emülatörü: ana akışlar, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [ ] 0.3.0 üstüne kurulumda görevler durur
- [ ] Tuvalle karşılaştır, farkları `dilim-04-tasarim-karsilastirma.md` içine yaz
- [ ] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.4.0
- [ ] Redmi Note 15: aşağıdaki liste (sen)
- [ ] iPhone: aşağıdaki liste (sen)
- [ ] Sana göster; onayınla dilim kapanır
