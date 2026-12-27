# HomeWidget

Ana ekran widget'ı: bugünün ilk görevleri ve ekleme düğmesi.

- Orta boy üç görevi zamanıyla gösterir. Küçük boy iki görev gösterir; zaman yazmaz, ad iki satıra inebilir, alt satırda geciken sayısı durur. Sıra Bugün ekranıyla aynıdır.
- `ses`: yalnız orta boyda artının solunda mikrofon; yazma alanını dinleyerek açar.
- Göreve dokununca görev, düğmeye dokununca yazma alanı açılır. Widget'tan görev tamamlanmaz.
- Görev yoksa "Bugün için iş yok" yazar.

**Flutter:** Ortak veri `home_widget` paketiyle yazılır; Android Glance (Kotlin), iPhone WidgetKit (Swift). Renkler bu belirteçlerden elle taşınır.
