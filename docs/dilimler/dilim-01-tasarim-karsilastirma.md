# Dilim 1: tasarımla karşılaştırma

Uygulamanın gerçek yazı tipiyle çizilen görüntüleri, [design/ekranlar](../../design/ekranlar) ile yan yana kondu (24 Aralık 2026). Aşağıda yalnız kalan farklar var.

## Sonraki dilimlerde kapanacak

| Ekran | Fark | Ne zaman |
| --- | --- | --- |
| BugunIlk | “Zamanını da yazarsan günü gelince burada görürsün.” Tuvalde “vakti gelince üç kez hatırlatır” | 2, hatırlatma |
| Main | “15:00’te hatırlattı” hâli ve bekleyen halka yok | 2 |
| GorevZaman | Hatırlatmadan söz eden cümle yok | 2 |
| Gelen | “Zamanı olmayan … görev”; tuvalde “Zamanı ve listesi olmayan” | 4, listeler |
| Sekme çubuğu | Yaklaşan ve Listeler gizli | 4 |
| BugunBitti | “Yarına bak” düğmesi yok | 4, Yaklaşan |
| Gorev | Yalnız Zaman satırı var; Tekrar, Liste, Öncelik, Etiketler ve alt görevler yok | 3 ve 4 |
| Etiketler | Noktaları gri | 4 |

## Tuvalde olmayan, eklenen

- Bugüne iş yoksa ve bir şey bitmediyse “Bugün için iş yok” ekranı.
- Bloğun üst yazıları: “21 Aralık’tan kaldı”, “Geciken, 14:05”, “Şimdi, 15:00” (metin [ilk-surum.md](../urun/ilk-surum.md) kurallarından).
- Satır kaydırılırken arkadaki gri alan ve simge.
- Görev ekranında boş notta “Not ekle”.
- Hata metinleri: “Görevler açılamadı”, “Görev açılamadı”, “Kaydedilemedi. Yeniden dene.”

## Bilerek farklı

- **Açılış, Android:** yalnız logo var, “Aklında tutma, mim koy.” yok; Android 12 ve üstünde açılış ekranı yazı taşımaz. iPhone'da ikisi de var.
- **İkon çizgisi** 1,75 yerine 1,5: ikon paketinde ara kalınlık yok.
- **Yazma alanındaki seçim simgeleri** 44 yerine 48 genişlikte: dokunma alanı kuralı.
- **“Geri al” altındaki çizgi** yazıya biraz daha yakın.
