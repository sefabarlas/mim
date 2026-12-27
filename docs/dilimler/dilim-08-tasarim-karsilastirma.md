# Dilim 8: tasarımla karşılaştırma

[BugunIlk](../../design/ekranlar/BugunIlk.png), [YazOrnek](../../design/ekranlar/YazOrnek.png), [BugunIpucu](../../design/ekranlar/BugunIpucu.png), [YazSes](../../design/ekranlar/YazSes.png), [YazSesYazi](../../design/ekranlar/YazSesYazi.png), [YazSesSon](../../design/ekranlar/YazSesSon.png), [YazSesYok](../../design/ekranlar/YazSesYok.png), [YazSesIzin](../../design/ekranlar/YazSesIzin.png) ve [YazSesPaket](../../design/ekranlar/YazSesPaket.png) gerçek yazı tipli görüntülerin yanına kondu (26 Aralık 2026). İlk ekran, ipucu, widget ve mesajlı hâller Android emülatöründe, izin mesajı ve widget iPhone simülatöründe de görüldü. Dinlerken ve sözler gelirken ekran henüz telefonda görülmedi. Aşağıda yalnız kalan farklar var.

## Tuvalde olmayan, eklenen

- “Türkçe ses paketi iniyor. Bu sırada yazarak ekleyebilirsin.” ve inmediğinde çıkan mesaj; YazSesPaket ile aynı yerleşim.
- Android’de “Widget ekle”ye basınca kutu yolu yazar: “Ana ekranda boş yere uzun bas, Widget’lardan Mim’i ekle.” Bazı telefonlar pencereyi açmadan açtığını söyler. Widget eklenince kutu kalkar.
- Kısa ve yan çevrilmiş ekranda ilk ekran ve öteki boş durumlar kayar; önce taşıyordu.

## Bilerek farklı

- **Widget seçme önizlemesinde** mikrofon yoktur: Türkçe tanımayan telefona söz verilmesin. Ana ekrandaki widget’ta mikrofon, telefon destekliyorsa çizilir.
