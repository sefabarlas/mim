# Yapım planı: Dilim 3, Tekrarla

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda “her pazartesi 9’da haftalık plan” yazman yeter. Tamamladığın iş geçmişe geçer, sıradaki zamanı kendiliğinden gelir ve uygulamayı açmasan da hatırlatır.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Tekrar ve tamamlama, Türkçe cümle örnekleri), [ekran görüntüleri](../../design/ekranlar/README.md) ve [Mobil Sistem](../../design/sistem/mobil/README.md).

**Mimari:** Kural ve sıradaki zaman saf Dart’tır; saati dışarıdan alır. Bir serinin aynı anda tek açık görevi vardır. Yeni seferi yalnız `GorevDeposu.tamamla` açar, bu yüzden uygulama, bildirim düğmesi ve kaydırma aynı yoldan geçer.

**Teknolojiler:** Yeni paket yok.

## Her görevde geçerli kurallar

[Dilim 1](dilim-01-yakala-ve-gor.md#her-görevde-geçerli-kurallar) ve [Dilim 2](dilim-02-hatirlat.md#her-görevde-geçerli-kurallar) kurallarının hepsi geçerlidir. Ek olarak:

- Şema 3 olur; 0.1.0 ve 0.2.0’daki görevler geçişten aynen çıkar. Geçiş yalnız boş sütun ekler, tabloyu yeniden kurmaz.
- Erteleme görevin tarihini ve saatini değiştirir; serinin kendi günü ve saati (`seri_tarih`, `seri_saat`) ayrı durur.
- Yeni sefer tek yerde kopyalanır. Dördüncü dilimin listesi ve alt görevleri oraya eklenir.

## Özellikle denenecek durumlar

1. **Ayın 31’i:** şubatta 28 veya 29’unda gelir, martta yine 31’ine döner (Görev 1).
2. **Gece yarısından sonra bitirme:** 23:50 işi 00:10’da bitince o akşamın seferi atlanmaz (Görev 2).
3. **Dünkü sefer bitmeden bugünkü hatırlatma gelir:** listede tek görev vardır ama bugünkü hatırlatması yanıt bekler (Görev 3).
4. **Geri al ile arka plandaki kurma çakışırsa:** kaldırılan seferin bildirimi telefonda kalmaz (Görev 3).
5. **Üç gün hiç dokunulmayan günlük görev:** dördüncü gün sessizce susmaz, “Mim’i bir kez aç” gelir (Görev 3).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/shared/tekrar/` | Tekrar kuralı ve adı; saf Dart |
| `lib/features/gorev/domain/seri.dart` | Sıradaki sefer ve sonraki zamanlar; saf Dart |
| `lib/features/gorev/data/` | Şema 3, seriyi ilerleten depo |
| `lib/features/yazma/domain/tekrar_kaliplari.dart` | Türkçe tekrar ifadeleri |
| `lib/features/gorev/presentation/tekrar_sayfasi.dart` | Tekrar ve Özel tekrar sayfaları |

## Görev 1: Tekrar kuralları

**Sonuç:** Her kuralın sıradaki günü bellidir.

**Dosyalar:** `lib/shared/tekrar/tekrar.dart`, `tekrar_metni.dart`, `test/shared/tekrar/`

**Verdiği:**

```dart
sealed class Tekrar {
  Gun ilk(Gun enErken);                       // kurala uyan ilk gün; enErken dahil
  Gun sonraki(Gun sefer, {required Gun sonra}); // seferin düzeninde, sonra'dan sonraki ilk gün
  String get kod;                             // 'hafta/2/5'; veritabanında ve yedekte aynı
  static Tekrar coz(String kod);
}
GunlukTekrar(aralik) · HaftalikTekrar(gunler, aralik) · AylikTekrar(gun, aralik) · AylikTekrar.sonGun(aralik) · YillikTekrar(ay, gun, aralik) · BitinceTekrar(birim, aralik)
String tekrarMetni(Tekrar t);                 // 'Her pazartesi', 'Her 3 ay', 'Bitince 3 gün sonra'
```

- [x] Test yaz: her gün, 3 günde bir, iş günü, tek ve çok günlü hafta, 2 haftada bir
- [x] Test yaz: ayın 31’i 30 çeken ayda, şubatta ve artık yılda; ardından yine 31. Ayın son günü. 3 ayda bir
- [x] Test yaz: 29 Şubat her yıl
- [x] Test yaz: birikme olmaz, aylar sonra da tek adımda düzene uyan ilk gün bulunur
- [x] Test yaz: bitince N gün, hafta, ay ve yıl sonra
- [x] Test yaz: kod gidip gelir, bozuk kod kabul edilmez
- [x] Commit: `feat(tekrar): tekrar kuralları`

## Görev 2: Şema 3 ve seri

**Sonuç:** Tamamlanan görev geçmişe geçer, yerine sıradaki sefer gelir.

**Dosyalar:** `veritabani.dart`, `gorev_deposu.dart`, `gorev.dart`, `seri.dart`, `drift_schemas/drift_schema_v3.json`

**Verdiği:** `gorev` tablosuna `tekrar`, `seri`, `seri_tarih`, `seri_saat`; `GorevDeposu.tekrarla(kimlik, Tekrar?)`; `guncelle(…, zaman, erteleme)`

- [x] Test yaz: 1. ve 2. sürümün veritabanındaki kayıtlar geçişten sonra aynen durur
- [x] Test yaz: tamamlanınca ad, not, öncelik ve etiketler yeni sefere geçer; eskisi bitmiş olarak durur
- [x] Test yaz: üç gün yapılmayan günlük görev tektir; tamamlanınca yarına geçer
- [x] Test yaz: 1 saat, Yarın ve Başka zaman yalnız o seferi kaydırır; sonraki sefer kendi günü ve saatindedir
- [x] Test yaz: Zaman’dan saat değişince serinin saati de değişir, gün değişince yalnız o sefer kayar; tarih kalkınca tekrar da kalkar
- [x] Test yaz: geri alma yeni seferi kaldırır; yeni sefere dokunulduysa geri alma bir şey bozmaz
- [x] Test yaz: silinince seri durur, geri alınca döner
- [x] Test yaz: gece 04.00’ten önce bitirilen iş önceki güne sayılır
- [x] Commit: `feat(gorev): tekrarlayan görev ve sıradaki sefer`

## Görev 3: Hatırlatmayla birleşim

**Sonuç:** Uygulama kapalıyken “Tamamla” görevi bitirir ve sonraki tekrarı kurar.

**Dosyalar:** `planlayici.dart`, `hatirlatma_hali.dart`, `hatirlatma_kurucu.dart`, `gorev_deposu.dart`, `bugun_listesi.dart`

- [x] Test yaz: tekrarlayan görevin sonraki üç zamanı, üçer kez kurulur; “bitince” seferi bitmeden yalnız kendisi
- [x] Test yaz: kapasite sınırları tekrarlayan görevlerle de aşılmaz (390 ve 54)
- [x] Test yaz: bildirimden Tamamla sonraki seferi kurar; 1 saat ve Yarın yalnız o seferi kaydırır
- [x] Test yaz: dünkü sefer açıkken bugünkü hatırlatma gelince görev bloktadır ve o saati söyler
- [x] Test yaz: ekranda aynı görevin tek bildirimi durur
- [x] Test yaz: geri alınan seferin bildirimi kalmaz, kurma çakışsa da
- [x] Test yaz: dördüncü zamandan önce “Mim’i bir kez aç” kurulur
- [x] Commit: `feat(hatirlatma): tekrarlayan görevin sonraki üç zamanı`

## Görev 4: Bir ay boyunca

**Sonuç:** Kabul ölçütü: bir ay boyunca ertelenen, kaçan ve tamamlanan günlük görevde seri kopmaz.

**Dosyalar:** `test/features/hatirlatma/bir_ay_test.dart`

- [ ] Günlük 09:00 ve 23:50 görevini gün gün yürüt: tamamla, 1 saat, Yarın, hiç dokunma, geç tamamla, geri al. Her adımda tek açık sefer, kurulu bir sonraki hatırlatma ve serinin kendi saati denetlenir
- [ ] Aynı ay haftalık, ayın 31’i ve “bitince 3 gün sonra” ile
- [ ] Commit: `test(tekrar): bir ay boyunca seri kopmaz`

## Görev 5: Türkçe çözücü

**Sonuç:** Tekrar cümleden anlaşılır; belgedeki iki tekrar örneği geçer.

**Dosyalar:** `tekrar_kaliplari.dart`, `cozucu.dart`, `cozum.dart`, `ornekler.csv` (yeni sütun: tekrar)

- [ ] Test yaz: “her pazartesi 9’da haftalık plan” ve “her ayın 1’inde kira” belgedeki gibi
- [ ] Test yaz: her gün, iş günü, hafta sonu, “pazartesi, çarşamba ve cuma”, “2 haftada bir cuma”, “her akşam 9’da”, “her yıl 5 ocak”, “bitince 3 gün sonra”
- [ ] Test yaz: tekrarın saati yazıldığı ana göre değişmez; “her gün 9’da” akşam yazılsa da sabah 9’dur
- [ ] Test yaz: tanınmayan tekrar bütünüyle adda kalır ve zaman almaz: “her saat su iç”, “her ayın ilk pazartesi”, “haftada 3 gün spor”
- [ ] Var olan örneklerden tekrar içermeyenler aynı sonucu verir
- [ ] Commit: `feat(yazma): tekrar ifadeleri`

## Görev 6: Tekrar ve Özel tekrar sayfaları

**Sonuç:** Tuvaldeki GorevTekrar ve GorevTekrarOzel; görev ekranında Tekrar satırı.

**Dosyalar:** `tekrar_sayfasi.dart`, `gorev_ekrani.dart`, `secim_sayfasi.dart`, `gorev_satiri.dart`, `gorev_dizisi.dart`, `bugun_ekrani.dart`, `gelen_kutusu_ekrani.dart`

- [ ] Test yaz: seçenekler görevin gününe göre açıklanır (“Perşembe”, “Ayın 24’ü”); seçilen Tamam deyince geçerlidir
- [ ] Test yaz: Özel tekrar 1’den aşağı inmez, birim ve “Neye göre?” seçilir, sıradaki üç gün yazar; geri tuşu Tekrar’a döner
- [ ] Test yaz: çok günlü tekrar açılıp Tamam denince bozulmaz
- [ ] Test yaz: görev ekranında Tekrar satırı; satırlarda ve blokta tekrarın adı
- [ ] Golden: iki sayfa, görev ve Bugün, açık ve koyu; 2 kat yazıda taşma yok
- [ ] Commit: `feat(gorev): Tekrar ve Özel tekrar`

## Görev 7: Yazma alanı

**Sonuç:** Tuvaldeki YazTekrar.

**Dosyalar:** `hizli_ekleme.dart`, `yazma_saglayicisi.dart`, `isaretli_denetleyici.dart`

- [ ] Test yaz: “her pazartesi 9’da” tek işaret, iki çip; işarete dokununca ikisi de gider
- [ ] Test yaz: tekrar çipinin çarpısı yalnız tekrarı, zaman çipininki ikisini kaldırır; sözcükler adda kalır
- [ ] Test yaz: çipe dokununca Tekrar sayfası açılır, seçilen yazılanın yerine geçer
- [ ] Golden: tekrarlı yazma alanı
- [ ] Commit: `feat(yazma): tekrar çipi`

## Görev 8: Deneme ve kapanış

- [ ] Android emülatörü: uygulama kapalıyken Tamamla, 1 saat ve Yarın; uçak modu, koyu tema, 2 kat yazı, geri tuşu, yeniden başlatma
- [ ] 0.2.0 üstüne kurulumda görevler durur
- [ ] Tuvalle karşılaştır, farkları `dilim-03-tasarim-karsilastirma.md` içine yaz
- [ ] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.3.0
- [ ] Redmi Note 15 (sen)
- [ ] iPhone (sen)
- [ ] Sana göster; onayınla dilim kapanır

## Bu dilimde olmayan

- Liste, alt görev ve etiket ekranları dördüncü dilimdedir. “Alt görevler yeni sefere işaretsiz geçer” kuralı onlarla gelir; yeri hazırdır.
- Haftanın birden çok günü yalnız cümleyle seçilir (“her pazartesi ve perşembe”); tuvaldeki Özel tekrar sayfasında gün seçimi yoktur.
- Saatlik tekrar yoktur; “her saat su iç” görev adında kalır.
