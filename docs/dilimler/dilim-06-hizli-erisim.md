# Yapım planı: Dilim 6, Hızlı erişim

25 Ara 2026 · @Sefa Barlas · Onay sabaha kaldı; seçilen yollar [sabah kararları](../sabah-kararlari.md) içinde

Bu dilimin sonunda aklına geleni yazmak için Mim’i bulup açman gerekmez: ana ekrandan, Hızlı Ayarlar’dan, kilit ekranından, simgeden veya Siri’den tek dokunuşla yazma alanı klavyesiyle gelir. Widget bugünün ilk işlerini de gösterir.

**Dayanak:** [İlk sürüm tasarımı](../urun/ilk-surum.md) (Yakalama, Kararlar), [ekran görüntüleri](../../design/ekranlar/README.md) (HizliAndroid, HizliIphone) ve [HomeWidget kılavuzu](../../design/sistem/mobil/components/HomeWidget/README.md).

**Mimari:** Widget’ın ne göstereceğine Dart karar verir. Görevlerden, şimdiden başlayıp 14 gün ileriye giden kareler çıkarır: her kare bir andan sonra görünecek metinlerdir. Yerel taraf veritabanını açmaz; özeti okur ve anı gelen kareyi çizer. Sıralama Bugün ekranınınkiyle aynı işlevden gelir.

```
görev, ayar veya bildirim düğmesi
  → Dart özeti yazar (widget/ozet.json)
  → Android: dosyayı izleyen uygulama widget’ı çizer, sıradaki kareye alarm kurar
  → iPhone: App Group’a yazılır, WidgetKit bütün kareleri birden alır
```

**Teknolojiler:** Yeni Flutter paketi yok. Android Kotlin ve RemoteViews, iPhone Swift, WidgetKit ve App Intents.

## Belgelerden doğrulananlar

| Konu | Sonuç |
| --- | --- |
| Android kilit ekranı widget’ı | Ana ekran widget’ının aynısıdır; Android 16’dan sonraki ilk ara sürümle ve tablette gelir, telefonun üreticisi açar. Etkinlik açmak kilidi açtırır |
| Bildirim düğmesinin arka plan motoru (Android) | Paket kendi motorunu kurar; bizim kanalımız orada yoktur. Bu yüzden özet dosyadır, kanal değil |
| `home_widget` paketi | Kılavuz öneriyordu. Glance ve WorkManager’ı da getirir, bize gereken bir dosya ve bir çağrıdır; alınmadı |
| Sabit (static) simge kısayolu | Açık uygulamayı kapatıp yeniden açar, yazılan taslak kaybolur. Kısayol çalışırken (dynamic) kurulur |
| Widget’ta yazı tipi (Android) | RemoteViews uygulamanın yazı tipini yüklemez; telefonunki kullanılır |

## Her görevde geçerli kurallar

Önceki dilimlerin kurallarının hepsi geçerlidir. Ek olarak:

- Şema 4’te kalır.
- Hiçbir yol görevi arka planda kaydetmez; widget görev tamamlamaz.
- Görev adları yalnız uygulamanın kendi alanında veya App Group’ta durur, günlüğe yazılmaz. Özet telefonun yedeğine girmez: görevlerden yeniden çıkar.
- Yerel taraftaki renkler temayla aynıdır; testi vardır.
- Özet yoksa, okunamıyorsa veya süresi geçtiyse widget çökmez; “Aklında ne var?” ve ekleme düğmesi kalır.

## Özellikle denenecek durumlar

1. **Uygulama kapalıyken bildirimden “Tamamla”:** iş widget’tan da kalkar (Görev 1, 3).
2. **Gece yarısı:** dünkü iş “Dün” olur, bugünün işleri gelir; Mim açılmaz (Görev 1, 3).
3. **Son uygulamalardan dönmek:** widget’la açılmış Mim’e oradan dönünce yazma alanı kendiliğinden bir daha açılmaz (Görev 3).
4. **Yarım kalan yazı:** Mim açıkken kısayola basınca taslak durur (Görev 2, 3).
5. **App Group kaydı yokken iPhone:** uygulama çalışır, widget boş hâlini gösterir (Görev 4).

## Dosyalar

| Yer | Görevi |
| --- | --- |
| `lib/features/hizli_erisim/domain/widget_ozeti.dart` | Kareler; saf Dart |
| `lib/features/hizli_erisim/data/` | Özeti yazan ve telefonun açma isteklerini getiren |
| `lib/app/disaridan_ac.dart` | Bildirimin ve hızlı erişimin ortak açma yolu |
| `android/…/kotlin/com/sefabarlas/mim/` | Widget, kutucuk, kısayol |
| `ios/MimWidget/` | Widget uzantısı |
| `ios/Ozet/` | Özeti çözen Swift; Mac’te simülatörsüz test edilir |
| `ios/Runner/HizliErisim.swift` | Kısayol, widget ve Siri’den gelen istek |

## Görev 1: Widget özeti

**Sonuç:** Verilen görevler ve saatle widget’ın 14 gün boyunca ne göstereceği bellidir; her değişiklikte telefona yazılır.

- [ ] Test yaz: sıra ve zamanlar Bugün ekranıyla aynı; “5 iş, 1 geciken”; saatsiz işte zaman yok; iş yoksa “Bugün için iş yok”
- [ ] Test yaz: saat gelince, bir saat geçince ve gün dönünce yeni kare; aynı görünen kare yinelenmez; 14 gün sonrası yok
- [ ] Test yaz: tekrarlayan işin sonraki zamanı; yanıt bekleyen iş başta
- [ ] Test yaz: adı gizle ayarı özete yazılır
- [ ] Test yaz: görev ve ayar değişince, bildirim düğmesinden ve telefon yeniden başlayınca yazılır; içerik aynıysa yazılmaz; yazılamaması hatırlatmayı durdurmaz
- [ ] Commit: `feat(hizli-erisim): widget özeti`

## Görev 2: Dışarıdan açmak

**Sonuç:** Telefondan gelen “yaz”, “görev” ve “bugün” isteği uygulama kapalıyken de açıkken de doğru yeri açar.

- [ ] Test yaz: yaz isteği yazma alanını klavyesiyle açar; başka ekranda ve sayfa açıkken de; taslak durur
- [ ] Test yaz: görev isteği görevi açar, silinmişse Bugün’ü
- [ ] Test yaz: istek bir kez karşılanır
- [ ] Commit: `feat(hizli-erisim): widget ve kısayoldan açmak`

## Görev 3: Android

**Sonuç:** Tuvaldeki HizliAndroid ve destekleyen telefonda kilit ekranı.

- [ ] Test yaz (Kotlin): özetten anın karesi ve sonraki an; bozuk veya eski özet boş hâl verir; boya göre satır sayısı
- [ ] Test yaz: renkler temayla aynı, bildirim dosyasındaki girişler, özet yedeğe girmez
- [ ] Widget: orta ve küçük boy, açık ve koyu, görev, ekleme düğmesi, kilit ekranında ad gizleme
- [ ] Hızlı Ayarlar kutucuğu ve simge kısayolu
- [ ] Klavye soğuk ve sıcak açılışta gelir
- [ ] Commit: `feat(hizli-erisim): Android widget’ı, kutucuk ve simge kısayolu`

## Görev 4: iPhone

**Sonuç:** Tuvaldeki HizliIphone; imzasız derlenir.

- [ ] Test yaz (Swift, simülatörsüz): özetten kareler; bozuk ve eski özet boş hâl; açılacak yerin adresi
- [ ] Test yaz: renkler temayla aynı, uzantı ve uygulama aynı App Group’ta, sürüm numaraları aynı kaynaktan
- [ ] Ana ekran (küçük, orta) ve kilit ekranı (yuvarlak, dikdörtgen) widget’ları
- [ ] Simge kısayolu; Kısayollar ve Siri’de “Mim’de görev ekle”
- [ ] `docs/kurulum.md`: Apple’da yapılacaklar
- [ ] Commit: `feat(hizli-erisim): iPhone widget’ı, simge kısayolu ve Siri`

## Görev 5: Deneme ve kapanış

- [ ] Android emülatörü: bütün yollar soğuk ve sıcak, süreleri; gün dönümü, yeniden başlatma, bildirimden tamamlama; 0.5.0 üstüne kurulum, uçak modu, koyu tema, 2 kat yazı, geri tuşu
- [ ] Tuvalle karşılaştır, farkları `dilim-06-tasarim-karsilastirma.md` içine yaz
- [ ] `AGENTS.md`, `README.md` ve ekran listesini güncelle; sürüm 0.6.0
- [ ] Redmi Note 15 (sen)
- [ ] iPhone (sen)
- [ ] Sana göster; onayınla dilim kapanır
