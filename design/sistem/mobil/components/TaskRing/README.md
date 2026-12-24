# TaskRing

Görev kutusu ve markanın kendisi: halka görev, safran nokta mimdir.

- `durum`: `bos` açık görev; `bekliyor` hatırlatması gelmiş, henüz yanıtlanmamış; `tamam` bitmiş.
- `bekliyor` hâli tek başına bırakılmaz: satırda zaman veya "Geciken" başlığı da görünür.
- Görünen boy 26, alt görevde 20; dokunma alanı 48.
- Dokununca halka dolar ve tik 150ms'de çizilir. Hareket azaltma açıksa tik hemen görünür.

**Flutter:** `MimHalka` (`CustomPaint`), `Semantics(checked: …)`, dokununca `HapticFeedback.selectionClick()`.
