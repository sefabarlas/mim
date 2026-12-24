# UndoBar

Tamamlama, silme ve ertelemeden sonra 5 saniye geri alma.

- `metin`: ne olduğu ve görevin adı.
- Yüzen sekme çubuğunun 12 üstünde durur, aynı genişliktedir.
- Yeni bir eylem öncekinin yerine geçer. Ekran okuyucu açıkken süre 10 saniyedir.

**Flutter:** `SnackBar(behavior: floating, duration: 5s, action: SnackBarAction(label: 'Geri al'))`.
