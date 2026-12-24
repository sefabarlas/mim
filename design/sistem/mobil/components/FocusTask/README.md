# FocusTask

Bugün ekranının başındaki blok: şimdi ilgilenmen gereken tek iş.

- `ust` neden burada olduğunu söyler, `ad`, `alt`, `durum`, `eylemler`, `oturuyor`.
- **Hangi iş:** önce hatırlatması yanıt bekleyen, sonra en eski geciken, sonra günün ilk saatli işi, sonra ilk saatsiz iş. Bloktaki iş listede tekrar edilmez.
- `ust` metinleri: "15:00'te hatırlattı", "Dünden kaldı", "Sıradaki, 18:30", "Bugün, saatsiz".
- Düğmeler bildirimle aynıdır ve sırası değişmez: "Tamamla", "1 saat", "Yarın".
- **Hareket:** Tamamla'ya basınca nokta halkaya oturur, halka kapanır, tik çizilir; toplam 640ms. Ardından sıradaki iş gelir ve `UndoBar` görünür. Hareket azaltma açıksa iş hemen değişir.
- Halka resimdir, dokunulmaz; eylem düğmelerdedir. Bloğun kendisine dokununca görev açılır.
- Ekranda tek koyu blok budur.

**Flutter:** `SiradakiIs`; halka `CustomPaint` ve tek `AnimationController`, içerik değişimi `AnimatedSwitcher`.
