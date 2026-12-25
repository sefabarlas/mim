# Dilim 7: tasarımla karşılaştırma

[Cop](../../design/ekranlar/Cop.png), [CopBosalt](../../design/ekranlar/CopBosalt.png), [CopBos](../../design/ekranlar/CopBos.png), [Yedek](../../design/ekranlar/Yedek.png), [YedekYukle](../../design/ekranlar/YedekYukle.png) ve [YedekHata](../../design/ekranlar/YedekHata.png), açık ve koyu hâlleriyle gerçek yazı tipli görüntülerin yanına kondu (25 Aralık 2026). Aynı ekranlar Android emülatöründe de görüldü. iPhone hâli yalnız test görüntüsünden bakıldı. Aşağıda yalnız kalan farklar var.

## Önceki dilimlerden kapananlar

| Yer | Fark | Bırakan dilim |
| --- | --- | --- |
| Listeler | Çöp kutusu satırı artık görünür | 4 ve 5 |
| Ayarlar | “Veri” bölümü (Yedek ve Çöp kutusu) artık görünür | 5 |

Yediye bırakılan başka fark kalmadı.

## Tuvalde olmayan, eklenen

- Klasör seçilmemişken: Klasör satırında “Seçilmedi”, altta “Yedek alınması için önce bir klasör seç.”, Ayarlar’da “Klasör seç”.
- Klasör seçilmemişken Bugün’de “Yedek alınmıyor” uyarısı (25 Aralık 2026’da eklendi). Var olan uyarı şerididir, sağ üstünde kapatma çarpısı vardır. Kılavuzdaki “sorun çözülene kadar kapatılamaz” kuralı hatırlatmayı etkileyen ayarlar için geçerlidir; onların şeridi aynı kaldı.
- Klasör var ama dosya yoksa “Henüz yedek yok.”
- Yüklemeden önce alınan yedeğin satırında “yükleme öncesi” yazar.
- Günlük yedek kapalıysa Ayarlar’da “Kapalı”, son deneme başarısızsa “Alınamadı”.
- Yapılan ve yapılamayan işin sonucu altta kısa bir yazıyla söylenir; hata 8 saniye durur.
- Klasöre yalnız bakılırken ulaşılamadıysa uyarının başlığı “Klasöre ulaşılamıyor” olur; “Yedek alınamadı” yalnız gerçekten yedek denendiğinde yazar.
- 2 kat yazıda iki düğme alt alta, satırın değeri adının altındadır.

## Bilerek farklı

- **Klasörün adı** telefondaki adıdır: tuvalde “Belgeler/Mim”, telefonda “Documents/Mim”. Çevirmek, Dosyalar uygulamasında olmayan bir adı göstermek olurdu.
- **Yükleme sayfası** “görevlerinin ve ayarlarının yerine geçer” der; tuvalde yalnız “görevlerinin”. Yedek tema ve bildirim saatlerini de getirir.
- **YedekHata’daki liste** yoktur. Klasöre ulaşılamayınca içindekiler de okunamaz; tuvalde bir satır duruyor.
- **Satır bölünmeleri** iki yerde bir sözcük kayar: “orada da / yükleyebilirsin” ve “kalıcı olarak / silinir”.
