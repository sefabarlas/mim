import 'package:material_ui/material_ui.dart';

/// Altta kısa süre görünen mesaj; öncekinin yerine geçer. Ekran kapandıysa
/// bir şey yapmaz.
void soyle(ScaffoldMessengerState mesajlar, String metin, {bool hata = false}) {
  if (!mesajlar.mounted) return;
  mesajlar
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // Yapılamayan işin nedeni iki satırdır; okunana kadar durur.
        duration: Duration(seconds: hata ? 8 : 4),
        content: Text(metin),
      ),
    );
}
