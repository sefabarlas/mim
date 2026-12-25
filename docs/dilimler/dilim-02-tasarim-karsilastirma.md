# Dilim 2: tasarımla karşılaştırma

Uygulamanın gerçek yazı tipiyle çizilen görüntüleri, [design/ekranlar](../../design/ekranlar) ile açık ve koyu temada yan yana kondu (25 Aralık 2026). Bildirimler, uyarı ve bekleyen görev Android emülatöründe de görüldü. Hatırlatma kontrolü ve hatırlatan görev iPhone simülatöründe de görüldü; gerçek iPhone’da bakılmadı. Aşağıda yalnız kalan farklar var.

[Dilim 1’den kalan](dilim-01-tasarim-karsilastirma.md) üç hatırlatma farkı kapandı: BugunIlk cümlesi, “15:00’te hatırlattı” hâli ve “Ne zaman?” sayfasındaki cümle.

## Sonraki dilimlerde kapanacak

| Ekran | Fark | Ne zaman |
| --- | --- | --- |
| GorevBekliyor | Tekrar, Liste, Öncelik ve Etiketler satırları yok | 3 ve 4 |
| Main, BugunUyari | Liste adı, “2/5”, “Bitince 3 gün sonra” ve etiket renkleri yok | 3 ve 4 |
| Bildirimler | “Kilit ekranında adı gizliyse” hâli yok | 5, Ayarlar |
| Bildirimler | Sabah özeti, akşam sorusu ve haftalık bakış yok | 5 |

## Tuvalde olmayan, eklenen

- Pil dışındaki kapalı ayarların uyarıları: “Hatırlatmalar gelmiyor” (bildirim), “geç gelebilir” (alarm), “gelmeyebilir” (otomatik başlatma).
- Son hatırlatmanın bildirimine dokununca: “Bu son hatırlatmaydı. Yeni bir zaman seçebilirsin.”
- Xiaomi olmayan Android’de üç adım. Pil adımında “Kısıtlama yok” yazmaz, çünkü o seçenek yalnız Xiaomi’dedir. Deneme gelmezse yalnız Pil adımı görünür.
- iPhone’da deneme gelmezse yalnız Bildirim adımı görünür.
- Deneme bildiriminin metni: “Deneme hatırlatması”, altında “Dokun ve kontrolü bitir.”
- En büyük yazıda iki düğmeli alt çubuk (“Geldi” ve “Gelmedi”, “Yarına al” ve “Tamamla”) sözcük bölünmesin diye alt alta gelir; asıl düğme üsttedir.
- Bekleyen görevde boş not için “Not ekle”; Dilim 1’deki görev ekranıyla aynı.

## Bilerek farklı

- **Bildirimin görünümü telefonundur.** Android’de saat yerine “now”, büyük ikon yerine tek renk ikon görünür; düğmeler solda durur. Metinler ve üç düğme tuvaldeki gibidir.
- **KontrolIphone’daki Odak satırı** kenardan 12 yerine 20 içeride: tuvalde KontrolTamam’daki aynı satır 20’dedir, ikisi eşitlendi.
- **KontrolDeneme’deki işaret ve metin** biraz daha aşağıda ve başlık başka yerden bölünür: boş ekranlarla aynı bileşen, alt çubuğun arkasını da sayarak ortalar.
- **“Aç” ve “İzin ver” düğmeleri** 2-4 birim aşağıda, satırları o kadar uzun: dokunma alanı 48 olsun diye.
- **“Ayarı düzelt”** 2 birim aşağıda, altındaki çizgi yazıya daha yakın: aynı nedenle, aynı bileşen.
