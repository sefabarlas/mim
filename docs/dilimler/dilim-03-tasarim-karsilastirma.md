# Dilim 3: tasarımla karşılaştırma

Uygulamanın gerçek yazı tipiyle çizilen görüntüleri, [design/ekranlar](../../design/ekranlar) ile açık ve koyu temada yan yana kondu (25 Aralık 2026). Tekrar ve Özel tekrar sayfaları, yazma kartı, görev ekranı ve Bugün Android emülatöründe de görüldü. iPhone görüntüsü yalnız çizimdir, telefonda bakılmadı. Aşağıda yalnız kalan farklar var.

[Dilim 2’den kalan](dilim-02-tasarim-karsilastirma.md) iki tekrar farkı kapandı: görev ekranındaki Tekrar satırı ve Bugün’deki “Bitince 3 gün sonra”.

## Sonraki dilimde kapanacak

| Ekran | Fark | Ne zaman |
| --- | --- | --- |
| GorevTekrar, GorevTekrarOzel | Arkadaki görev ekranında Liste, Öncelik, Etiketler satırları ve alt görevler yok | 4 |
| YazTekrar | Liste simgesi yok | 4 |
| Main | Liste adı, “2/5” ve etiket renkleri yok | 4 |

## Tuvalde olmayan, eklenen

- Bekleyen görevde Tekrar satırı, erteleme satırlarının altında ayrı kartta.
- Hazır satırlara uymayan kural (“Her pazartesi ve perşembe”) “Özel” satırında adıyla ve onay işaretiyle görünür.
- Tekrarlayan görevin son hatırlatmasında: “Bu seferin son hatırlatmasıydı. Yeni bir zaman seçebilirsin.”
- Büyük yazıda veya uzun adda satırın değeri alta iner; kesilmez.

## Bilerek farklı

- **Özel tekrar’daki eksi** yazı karakteri değil, ikon: artı ile aynı kalınlıkta durur.
- **Özel tekrar’daki “Neye göre?”** çevresindeki boşluklar birkaç birim farklı: satırlar Tekrar sayfasındakiyle aynı bileşendir.
