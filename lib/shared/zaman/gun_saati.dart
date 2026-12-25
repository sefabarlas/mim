import 'package:meta/meta.dart';

/// Günün saati: tarihi ve saat dilimi yoktur.
@immutable
final class GunSaati {
  /// Saat ve dakikadan kurar.
  const new(this.saat, this.dakika)
    : assert(saat >= 0 && saat < 24, 'Saat 0–23 olmalı'),
      assert(dakika >= 0 && dakika < 60, 'Dakika 0–59 olmalı');

  /// [an] zamanının telefondaki saati.
  factory an(DateTime an) {
    assert(!an.isUtc, 'Saat, telefonun yerel zamanından alınır');
    return GunSaati(an.hour, an.minute);
  }

  /// Saat, 0–23.
  final int saat;

  /// Dakika, 0–59.
  final int dakika;

  /// `09:05` biçimi.
  String get metin => '${'$saat'.padLeft(2, '0')}:${'$dakika'.padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is GunSaati && other.saat == saat && other.dakika == dakika;

  @override
  int get hashCode => Object.hash(saat, dakika);

  @override
  String toString() => metin;
}
