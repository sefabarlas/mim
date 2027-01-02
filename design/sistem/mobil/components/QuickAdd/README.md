# QuickAdd

Yüzen yazma kartı; uygulamanın en önemli bileşeni.

- `parcalar`: düz metin veya `{mim: "yarın 15'te"}`. Tanınan sözcük `zemin-isaret` ile işaretlenir, yani üstüne mim konur.
- İşarete dokununca tarih kalkar, sözcük görev adında kalır. Çipteki çarpı da aynı işi yapar.
- `cipler`: anlaşılan bilgi. `secenekler`: henüz verilmeyenler (`zaman`, `liste`, `etiket`, `oncelik`; ortak listede `kim` de), simge olarak. Bilgi verilince simgenin yerini çip alır. Hiçbiri zorunlu değildir.
- Simgelerin adını ekran okuyucu okur; uzun basınca da ad görünür.
- Klavyenin 8 üstünde, kenarlardan 8 içeride yüzer. Arkadaki ekran `zemin` rengiyle solar, kararmaz.
- Enter kaydeder ve alanı yeni görev için boş bırakır; aşağı kaydırma kapatır.
- Boş alanda kaydet düğmesinin yerinde mikrofon durur; ilk harf yazılınca kaydet olur. Telefon Türkçeyi cihazında tanıyamıyorsa (`ses: false`) mikrofon çıkmaz, kaydet kapalı durur.
- `dinliyor`: klavye kapanır, simgelerin yerini ses düzeyi, mikrofonun yerini Dinlemeyi bitir alır. Ses düzeyi safran değildir; safran yalnız tanınan sözcüktedir.
- `yeniden`: alan sesle dolduysa sağ üstte mikrofon durur; basınca metin silinir, yeniden dinler. Metin elle değişince kalkar.
- `mesaj`, `eylem`: ses duyulmadığında veya izin kapalıyken alanın altındaki tek cümle ve en çok bir düğme.
- `klavyesiz`: klavye kapalıyken imleç görünmez, kart ekranın altında durur.

**Flutter:** `HizliEkleme`, `showModalBottomSheet` (saydam zemin, içinde kart); işaretleme `TextEditingController.buildTextSpan`, simgeler `IconButton(tooltip: …)`.
