import 'package:mim/shared/oncelik.dart';

/// "#iş", "#market-alışverişi". En az bir harf ister; "#42" etiket değildir.
final _etiket = RegExp(r'^#(?=.*\p{L})([\p{L}\p{M}\p{N}_-]+)$', unicode: true);

/// [sozcuk] etiketse adı, yazıldığı gibi.
String? etiketEsle(String sozcuk) => _etiket.firstMatch(sozcuk)?[1];

/// Küçük harfli [oz] öncelikse düzeyi: "!yüksek", "!yuksek".
Oncelik? oncelikEsle(String oz) => switch (oz) {
  '!düşük' || '!dusuk' => Oncelik.dusuk,
  '!orta' => Oncelik.orta,
  '!yüksek' || '!yuksek' => Oncelik.yuksek,
  _ => null,
};
