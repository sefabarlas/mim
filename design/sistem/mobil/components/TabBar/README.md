# TabBar

Yüzen sekme çubuğu ve ekleme düğmesi.

- `secili`: `bugun`, `gelen`, `yaklasan`, `listeler`. `rozet`: sekmeye göre sayı.
- Kenarlardan 12 içeride, sistem çizgisinin üstünde yüzer; liste arkasından akar.
- Adlar her zaman görünür. "Gelen", Gelen kutusu ekranının kısa adıdır.
- Rozet yalnız Gelen kutusu'ndaki tarihsiz görevleri sayar; sıfırsa görünmez.
- Seçili sekmeye tekrar dokununca liste başa döner.
- Listenin sonunda 120 boşluk bırakılır; son görev çubuğun üstünde kalır.

**Flutter:** `SekmeCubugu`: `Scaffold(extendBody: true, bottomNavigationBar: …)` içinde kendi widget'ımız, rozet `Badge`.
