import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

final Set<String> _birimler = {
  for (final ad in gunAdlari) kucult(ad),
  for (final bolum in GunBolumu.values) bolum.ad,
  ...['saat', 'gün', 'hafta', 'haftanın', 'ay', 'ayın', 'yıl'],
};

final _sayi = RegExp(r'^(\d{1,3}|iki|üç|dört)$');
final _sayiliBirim = RegExp(r'^(saat|gün|hafta|ay|yıl)([dt][ea])?$');

/// Küçük harfli [s] sözcükleri tekrar mı anlatıyor: "her pazartesi",
/// "her ayın", "her 2 günde".
///
/// Tekrar üçüncü dilimde gelecek. O zamana dek böyle bir cümleden zaman
/// alınmaz ki "her pazartesi 9’da" tek seferlik görev olmasın.
bool tekrarMi(List<String> s) => switch (s) {
  ['her', final sayi, final birim, ...]
      when _sayi.hasMatch(sayi) && _sayiliBirim.hasMatch(birim) =>
    true,
  ['her', final birim, ...] => _birimler.contains(birim),
  _ => false,
};
