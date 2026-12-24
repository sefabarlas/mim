# PermissionStep

Hatırlatma kontrolü ekranındaki tek adım.

- `no`, `ad`, `metin` (neden gerektiği), `eylem`, `tamam`.
- Android'de üç adım vardır; Xiaomi'de dördüncü adım otomatik başlatmadır. iPhone'da yalnız bildirim izni görünür.
- Ayardan dönünce durum kendiliğinden yenilenir.

**Flutter:** `IzinAdimi`; `AppLifecycleState.resumed` ile yeniden denetlenir.
