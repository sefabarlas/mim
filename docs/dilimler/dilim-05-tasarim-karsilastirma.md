# Dilim 5: tasarımla karşılaştırma

Uygulamanın gerçek yazı tipiyle çizilen görüntüleri, [design/ekranlar](../../design/ekranlar) ile açık ve koyu temada yan yana kondu (25 Aralık 2026). Haftalık bakış, Ayarlar, Günlük bildirimler, Tema ve üç günlük bildirim Android emülatöründe de görüldü. iPhone’da bakılmadı. Aşağıda yalnız kalan farklar var.

Önceki dilimlerden beşinciye bırakılan farkların hepsi kapandı: [Dilim 2](dilim-02-tasarim-karsilastirma.md)’den sabah özeti, akşam sorusu, haftalık bakış ve “Kilit ekranında adı gizliyse” hâli; [Dilim 4](dilim-04-tasarim-karsilastirma.md)’ten Listeler’deki Ayarlar düğmesi.

## Sonraki dilimlerde kapanacak

| Ekran | Fark | Ne zaman |
| --- | --- | --- |
| Ayarlar | “Veri” bölümü (Yedek ve Çöp kutusu satırları) gizli | 7 |
| Listeler | Çöp kutusu satırı yok | 7 |
| Ayarlar | Sürüm 0.5.0 yazar, tuvalde 1.0.0 | İlk yayında |

## Tuvalde olmayan, eklenen

- “Gün ve saat” sayfası: haftanın günleri, saat ve Tamam. Tuvalde yalnız satırı var.
- Haftalık bakışın boş hâlleri: “Hepsine baktın” ve “Tarihsiz iş yok”.
- Bildirim izni kapalıyken Günlük bildirimler’in başında “Bildirimler kapalı” uyarısı.
- Hatırlatma kontrolü hazır değilse satırında kaç ayarın kapalı olduğu yazar.
- Lisanslar ekranı. Flutter’ın hazır ekranıdır; geri düğmesi Mim’inkine benzemez ve “Powered by Flutter” İngilizcedir.

## Bilerek farklı

- **“Bildirimlerde adı gizle”** tuvalde “Kilit ekranında adı gizle” yazar. Ad bildirimin her yerinde gizlendiği için adı 25 Aralık 2026’da değişti; alt yazısı kilit ekranı widget’ını da söyler. Tuval aynı kaldı.
- **Kapalı bildirimin saati** görünmez; satır anahtar açılınca gelir. Tuvalde hepsi açık.
- **Satır aralarındaki çizgi** yüksekliğe 1 birim ekler; dört satırlık kart tuvalden 3 birim uzundur.
- **Günlük bildirimler’in alt yazısı** bir sözcük sonra bölünür.
- **Bildirimlerin görünüşü** telefonundur; tuvaldeki yalnız metin ve düğmeleri anlatır.
