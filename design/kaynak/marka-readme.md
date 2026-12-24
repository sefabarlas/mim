Mim, aklındakini tek satırda dışarı alan ve zamanı gelince sen ilgilenene kadar hatırlatan bir görev uygulamasıdır. Android ve iPhone'da çalışır; veri telefonda durur.

**Slogan:** Aklında tutma, mim koy.

"Mim koymak", unutmamak için işaretlemek demektir. Markanın her parçası bu deyimden gelir: halka görevdir, üstündeki safran nokta konan mimdir. Logoda, uygulama ikonunda ve hatırlatması yanıt bekleyen görevde aynı nokta görünür.

Bu sistem markanın temelidir: logo, renk, yazı, boşluk, ses. Bileşenler, ekran ölçüleri ve Flutter teması **Mim Mobil Sistemi**'ndedir; o sistem buradaki renk adlarını ve değerlerini aynen kullanır.

## Karakter

Mim sakin, sıcak ve güvenilirdir. Israr eder ama azarlamaz; hatırlatır ama telaş yaratmaz.

| Mim | Mim değildir |
|---|---|
| Kısa ve net | Neşeli ve geveze |
| Israrcı | Suçlayıcı |
| Sessiz ve ferah, tek vurgulu | Rozet, seri ve puanla oyunlaştırılmış |
| Senden az şey ister | Kurulum isteyen bir proje aracı |

## Ses ve ton

- **Hitap "sen"dir.** Uygulama kişiseldir: "Yarın 3 işin var."
- **Mim kendinden az söz eder.** Gerektiğinde birinci tekil konuşur: "15:10'da yine hatırlatırım."
- **Önce bilgi, sonra ayrıntı.** "Hatırlatma kuruldu. Yarın 15:00."
- **Butonlar fiildir**, 1–3 kelime, noktasız: "Kaydet", "Yarına al", "Geri al".
- **Suçlama yok.** Geciken görev "Geciken" bölümünde durur; "Yine unuttun" denmez.
- **Kutlama yok.** Tamamlanan görev sessizce kapanır.
- **Ünlem ve emoji kullanılmaz.** "Lütfen", "başarıyla", "kolayca" ve "sadece" de kullanılmaz.
- **Hata mesajı** ne olduğunu ve ne yapılacağını söyler: "Alarm izni kapalı. Hatırlatmalar geç gelebilir. İzni aç."

| Yaz | Yazma |
|---|---|
| Ayşe'yi ara | Hey! Ayşe'yi aramayı unutma! |
| Aklında kalan bir şey var mı? | Bugün hiç görev eklemedin 😢 |
| 2 iş gecikti. | 2 görevi kaçırdın! |
| Tarih anlaşılmadı, görev adında bıraktım. | Geçersiz tarih formatı. |

## Söz verme sınırları

- "Hiçbir şeyi unutmazsın" denmez. Doğrusu: "Sen yanıt verene kadar üç kez hatırlatır."
- "Verin telefonunda durur" sözü, senkron açılana kadar doğrudur; senkron gelince metin değişir.
- Yapay zekâ sözü verilmez. Tarihi anlayan kısım kurallarla çalışır.
- Hatırlatma, Android'de izin ve pil ayarına bağlıdır. Tanıtım metni bunu gizlemez.

## Yazım kuralları

- **Marka adı** metinde **Mim** yazılır, ek kesme işaretiyle ayrılır: "Mim'i aç". Logodaki küçük harf metinde taklit edilmez.
- Uygulamada kayda **görev** denir; "todo", "task", "madde" kullanılmaz. Genel konuşmada "iş" olabilir: "Bugün 3 iş var."
- Başlık, buton ve sekmeler cümle düzenindedir: "Gelen kutusu", "Gelen Kutusu" değil.
- **Saat** 24 saatliktir: `09:00`, `15:30`. **Tarih:** "25 Aralık Cuma"; dar alanda "25 Ara Cum".
- **Yakın zaman sözle yazılır:** "bugün", "yarın", "dün 22:00". Daha uzağı tarihle.
- Etiket `#iş`, öncelik `!yüksek`, `!orta`, `!düşük` yazılır.

## Logo

Kelime markası küçük harfli **mim**'dir; ortadaki harfin noktası safrandır. **İşaret**, sağ üstü açık bir halka ve o açıklığa konan noktadır.

- **Varsayılan:** `mim-logo.svg`, açık zeminde (`zemin`, `zemin-yukseltilmis`, `zemin-ikincil`).
- **Koyu zemin:** `mim-logo-ters.svg`, `zemin-marka` üzerinde ve koyu temada.
- **Kare ve dar alan:** `mim-isaret.svg` / `mim-isaret-ters.svg`.
- **Tek renk:** mono sürümler; tek renk baskı ve `isaret` dolgulu alanlar.
- **Koruma alanı:** her yanda en az nokta çapı kadar boşluk.
- **En küçük boy:** kelime markası 48px genişlik, işaret 16px.
- **Yapma:** işareti ve kelime markasını yan yana dizmek, noktayı başka renge boyamak, halkayı kapatmak, gölge veya degrade eklemek, harfleri başka yazı tipiyle yeniden yazmak.

## Renk

Dört aile vardır: **mürekkep** (yazı ve eylem), **taş** (nötr zemin), **safran** (mim) ve **kâğıt** (logo ve koyu zemindeki yazı). Arayüzde yalnız semantik renkler kullanılır; `murekkep-600` gibi basamaklar yeni bir semantik renk tanımlarken gerekir.

- **Zemin:** ekran `zemin`, kart ve alt sayfa `zemin-yukseltilmis`, gruplanmış alan `zemin-ikincil`, koyu blok `zemin-marka`, içindeki ikinci düğme `zemin-marka-ikincil`.
- **Metin:** gövde `metin`, yardımcı `metin-ikincil`, bağlantı `metin-marka`. Koyu blokta `metin-ters` ve `metin-ters-ikincil`.
- **Ana eylem:** `marka` dolgusu, üstünde `marka-ustu`. Bir ekranda tek ana eylem olur.
- **Mim:** `isaret` yalnız "buna bak" demektir: yanıt bekleyen hatırlatma, sayaç rozeti, logodaki nokta. Süs veya buton rengi olarak kullanılmaz. Dolgu üstünde metin `isaret-ustu`'dur.
- **Tanınan sözcük:** hızlı eklemede anlaşılan tarih `zemin-isaret` üstünde `metin-isaret` ile gösterilir.
- **Geciken:** `geciken`, zamanın veya "Geciken" başlığının rengidir. Satırın tamamı boyanmaz.
- **Durum tek başına renkle anlatılmaz;** yanında sözcük, saat veya ikon bulunur.
- **Oran:** ekranın yaklaşık %75'i taş ve beyaz, %20'si mürekkep, en çok %5'i safran ve durum renkleri.

Her metin rengi, kullanım notunda adı geçen zeminlerde iki temada da en az 4,5:1 kontrast sağlar. `cizgi-guclu` ve `odak` en az 3:1'dir. `isaret` noktası açık zeminde bu sınırın altındadır; bu yüzden bilgiyi hiçbir zaman tek başına taşımaz.

## Tipografi

Tek aile kullanılır: **Onest** (değişken, 100–900, SIL OFL). Türkçe karakterler ve ₺ ikinci dosyadadır; iki dosya her zaman birlikte yüklenir.

- Başlıklar `gosterim`, `baslik-1`, `baslik-2`, `baslik-3`; 600–650 ağırlık.
- Okunan metin `govde` (16px). Yardımcı bilgi `ikincil` (14px), kısa etiket `aciklama` (12px).
- Buton `etiket`.
- Saat ve sayılar hizalı rakamla yazılır (`font-variant-numeric: tabular-nums`).

## Boşluk, köşe, gölge

- 4px tabanlı ölçek: `bosluk-1` … `bosluk-16`.
- Köşeler: işaretli sözcük `kose-sm`, giriş alanı `kose-md`, kart ve bildirim `kose-lg`, sıradaki iş bloğu, yazma alanı ve alt sayfa `kose-xl`, buton, çip, sekme çubuğu ve halka `kose-tam`.
- Görev listesi kart değildir; satırlar zemin üzerinde çizgisiz durur, boşlukla ayrılır. Ekranda tek koyu blok olur: sıradaki iş.
- Gölge yalnız üstte duran öğede kullanılır: `golge-sm` widget ve kart, `golge-lg` sekme çubuğu, yazma alanı ve alt sayfa.

## İkonografi

- **Lucide** çizgi ikonları: 24px ızgara, 1,75 çizgi, yuvarlak uç. İkon metnin rengini alır.
- Görev kutusu ikon değildir, Mim halkasıdır; hazır onay kutusu kullanılmaz.
- Emoji ikon yerine kullanılmaz.

## Görsel dil

- Motif halka ve noktadır. Kapakta ve mağaza görsellerinde halka dizisi kullanılır, dizide yalnız bir halkanın noktası olur.
- Düz renk blokları ve büyük köşeler. Degrade, cam efekti ve üç boyutlu nesne kullanılmaz.
- Mağaza görselleri gerçek ekranı gösterir; örnek görevler sıradan işlerdir: "Ayşe'yi ara", "Elektrik faturası", "Market".

## Erişilebilirlik

- Odak: 2px `zemin` boşluk ve 2px düz `odak` halkası.
- Dokunma alanı en az 48 × 48.
- Açık ve koyu tema eşit desteklenir. Koyu temada `marka` açılır, üstündeki metin koyulaşır.
- Sistem yazı boyutu büyütülünce metin kesilmez, satır kırılır.
