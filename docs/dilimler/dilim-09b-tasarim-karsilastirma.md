# Dilim 9b: tasarımla karşılaştırma

[design/ekranlar/README.md](../../design/ekranlar/README.md) içindeki dört “Birlikte” bölümünün ekranları, `test/goldens/birlikte_golden_test.dart` görüntülerinin yanına kondu (2 Ocak 2027). Ekranlar henüz telefonda görülmedi. Aşağıda yalnız kalan farklar var.

## Tuvalde olmayan, eklenen

- **Çizilmemiş hâller** (süresi dolan davet, kendi davetin, zaten birlikte, açılamayan ortak listeler) planda onaylanan yazılarla, tuvaldeki uyarı kartı ve boş ekran kalıbıyla yapıldı.
- **Davet açılırken** ekranın ortasında dönen halka vardır; ekran okuyucu “Davet açılıyor” der.
- **Ortak liste kimse katılmadan silinirse** sayfa iki telefondan söz etmez; davet açıksa “Gönderdiğin davet açık kalır. İstemiyorsan önce onu iptal et.” yazar.
- **Birden çok ortak liste varken** Bugün’deki haber liste adı yerine sayısını yazar: “2 listeyi birlikte kullanıyorsunuz.”
- Sunucuyla konuşan sayfalar iş bitene kadar açık kalır, düğmenin içinde halka döner; olmazsa nedeni sayfada yazar.

## Bilerek farklı

- **Ad alanının** yazısı Mim’in öbür yazı alanlarıyla aynı yerden başlar, tuvalden 2 piksel sağdadır.
- **Listeler ekranında** Tamamlananlar ve Çöp kutusu satırları da vardır; tuvalin bu çizimi onları göstermiyordu.
