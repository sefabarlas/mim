import 'package:meta/meta.dart';

/// Birlikte kullanan iki kişi, bu telefondan bakınca.
enum Kisi {
  /// Telefonun sahibi.
  ben,

  /// Öbür kişi.
  karsi,
}

/// Ortak işin kimde olduğu, bu telefondan bakınca. Belli değilse yoktur.
enum Kimde {
  /// Bana verildi, daha "Aldım" demedim.
  sendeVerildi,

  /// Bende.
  sende,

  /// Karşıdakine verdim; telefonuna ulaştı.
  onda(karsida: true),

  /// Karşıdakinde, ama son hâli telefonuna daha ulaşmadı.
  ondaUlasmadi(karsida: true),

  /// Karşıdaki aldı.
  ondaAldi(karsida: true);

  new({this.karsida = false});

  /// Öbür kişide; bu telefonda Bugün'de durmaz ve hatırlatmaz.
  final bool karsida;
}

/// Ortak işin kimde olduğu nasıl belli oldu.
enum YapacakHali {
  /// Öbür kişi verdi, daha "Aldım" denmedi.
  verildi,

  /// Verilen işe "Aldım" dendi.
  alindi,

  /// Kişi işi kendisi üstlendi.
  kendi,
}

/// Ortak işi yapacak kişi. Belli değilse yoktur.
///
/// Kişi ile hâl tek değerdir: ayrı ayrı birleşselerdi birinin "Aldım"ı
/// öbürünün üstüne kalabilirdi.
@immutable
final class Yapacak {
  /// [uye], kişinin ortak alandaki kimliğidir.
  const new(this.uye, this.hal);

  /// [kod]dan; tanınmazsa [FormatException].
  factory coz(String kod) {
    final m = _bicim.firstMatch(kod);
    final hal = YapacakHali.values.asNameMap()[m?[2]];
    if (m == null || hal == null) throw const FormatException('Yapacak');
    return Yapacak(m[1]!, hal);
  }

  /// Kişinin üye kimliği.
  final String uye;

  /// Nasıl belli olduğu.
  final YapacakHali hal;

  static final _bicim = RegExp(
    r'^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/(\w+)$',
  );

  /// Veritabanına ve öbür telefona giden hâli.
  String get kod => '$uye/${hal.name}';

  /// [kod] okunabilir mi.
  static bool gecerli(String kod) {
    try {
      Yapacak.coz(kod);
      return true;
    } on FormatException {
      return false;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Yapacak && other.uye == uye && other.hal == hal;

  @override
  int get hashCode => Object.hash(uye, hal);
}
