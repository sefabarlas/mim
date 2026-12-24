Bu sistem Mim'in Android ve iPhone uygulaması içindir. Marka kararları (logo, ses, renk aileleri) **Mim Marka Sistemi**'ndedir; renk adları ve değerleri iki sistemde aynıdır. Uygulama Flutter ile yazılır.

## Üç an

Her ekran şu üç andan birine hizmet eder. Hizmet etmeyen öğe eklenmez.

| An | Ekran | Ölçü |
|---|---|---|
| **Yaz** | `QuickAdd` | Dokunuştan kayda 5 saniye |
| **Gör** | Bugün (`FocusTask`), Gelen kutusu, Yaklaşan, Listeler | Açınca ilk görülen, şimdi yapılacak iş |
| **Unutma** | `ReminderCard`, `HomeWidget`, `PermissionStep` | Kaçan hatırlatma yok |

## Mim nerede görünür

Safran nokta uygulamada tek bir şey söyler: buna bak.

- **`FocusTask` ve `TaskRing` `bekliyor`:** hatırlatma geldi, yanıt verilmedi.
- **`QuickAdd` işaretli sözcük:** tarih anlaşıldı.
- **`TabBar` rozeti:** Gelen kutusu'nda bekleyen tarihsiz görev.
- **`Notice`:** hatırlatmayı engelleyen kapalı ayar.

Başka hiçbir yerde `isaret` kullanılmaz. Ana buton ve ekleme düğmesi `marka` rengindedir.

## Yerleşim

- Tasarım referansı `ekran-genislik` (390). Başlık ve listeler kenardan `bosluk-5`, kart ve bloklar 12 içeridedir.
- **Bugün:** üstte `FocusTask`, altında tek liste. Önce gecikenler, sonra saatliler, sonra saatsizler (önceliğe göre).
- Görevler `zemin` üzerinde, kartsız ve çizgisiz satırlardır. Kart yalnız ayar, görev özellikleri, bildirim ve widget içindir.
- Altta yüzen `TabBar`; sekmeler ve ekleme düğmesi aynı çubuktadır.
- Yüzen her şey (çubuk, yazma kartı, geri al) klavye ve sistem çizgisine değmez.
- Liste sonunda 120 boşluk bırakılır.
- Yatay ekran ve tablet ilk sürümde tek sütundur, içerik en çok 640 genişler.

## Dokunma ve hareket

- Dokunma alanı en az `dokunma-min` (48 × 48). Küçük görünen halka ve çip de bu alanı alır.
- Kaydırma eylemlerinin her zaman buton karşılığı vardır.
- Süreler: basma 80ms, halka ve çip 150ms, alt sayfa ve sayfa geçişi 240ms. Eğri `cubic-bezier(.2,0,0,1)`.
- Tamamlanan görev 600ms yerinde kalır, sonra listeden çıkar; yanlış dokunuş görülebilir.
- Hareket azaltma açıkken kayma ve çizim kapanır, 120ms opaklık kalır.
- Sıradaki iş tamamlanınca nokta halkaya oturur (240ms), halka kapanır, tik çizilir; toplam 640ms. Uygulamadaki tek gösterişli hareket budur.
- Titreşim: tamamlamada hafif, uzun basmada orta. Başka yerde yok.

## Renk

- Ekran `zemin` (nötr taş), alt sayfa, sekme çubuğu ve yazma kartı `zemin-yukseltilmis`.
- Koyu blok `zemin-marka` ekranda bir kez, `FocusTask` için kullanılır; geri al çubuğu dışında ikinci koyu yüzey olmaz.
- `geciken` yalnız zamanı ve bölüm başlığını boyar.
- Öncelik renksizdir: çubuk sayısı ve sözcük.
- Etiket ve liste noktaları `renk-*`. Rengi kullanıcı seçer, anlamı ad taşır.
- Koyu tema sistem ayarını izler, ayarlardan sabitlenebilir.

## Tipografi

- Kök başlık `buyuk-baslik`, alt sayfa `sayfa-basligi`, iç ekran `ust-bar-basligi`.
- Sıradaki iş `siradaki`, görev adı `gorev-adi`, yazma alanı `yazma`, zaman `zaman`.
- Okunan metin en az 14px; 12px yalnız sekme adı ve kısa etikette.
- Saatler ve sayılar hizalı rakamla yazılır.
- Yazı boyutu 2 katına çıkınca zaman adın üstüne çıkar, bloktaki büyük halka gizlenir ve düğmeler alt alta gelir.

## Android ve iPhone

Görünüm ortaktır; şunlar platforma uyar:

| Konu | Android | iPhone |
|---|---|---|
| Büyük başlık | `SliverAppBar.large` | `CupertinoSliverNavigationBar` |
| Geri | Sistem geri tuşu ve hareketi; önce alt sayfayı kapatır | Kenardan kaydırma |
| Anahtar, tarih ve saat seçici | Material | Cupertino |
| Hızlı erişim | Hızlı Ayarlar kutucuğu, simge kısayolu, widget | Kilit ekranı ve ana ekran widget'ı, Kısayollar, Siri |
| Hatırlatma kontrolü | Bildirim, alarm, pil; Xiaomi'de otomatik başlatma | Bildirim |
| Dinamik renk | Kullanılmaz; marka renkleri sabittir. Uygulama ikonu temalı olabilir | Yok |

## Yazım

Marka Sistemi'ndeki ses geçerlidir. Sık kullanılan metinler:

- Boş alan: "Aklında ne var?"
- Geri alma: "Tamamlandı: Ayşe'yi ara", "Yarına alındı: Market", "Silindi: Rapor gönder"
- Sabah özeti: "Bugün 3 işin var"
- Akşam sorusu: "Aklında kalan bir şey var mı?"
- Uyarı: "Hatırlatmalar geç gelebilir"

## Bileşenleri kullanmak

`components/bundle.js` içinde `window.Mim` vardır; her işlev HTML metni döndürür (`Mim.TaskItem({ad: "Ayşe'yi ara", zaman: "15:00"})`). Ekran taslakları bu işlevlerle kurulur, böylece tasarım ve bileşen aynı kalır. Flutter karşılığı her bileşenin kılavuzunda yazılıdır; kurulum **Flutter** bölümündedir.
