import 'package:meta/meta.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Tekrar aralığının birimi; adı koda yazılır.
enum TekrarBirimi {
  /// Gün.
  gun('gün'),

  /// Hafta.
  hafta('hafta'),

  /// Ay.
  ay('ay'),

  /// Yıl.
  yil('yıl');

  new(this.ad);

  /// Cümlede geçen küçük harfli adı.
  final String ad;
}

/// Bir işin hangi günlerde yinelendiği. Saati ve şimdiki zamanı bilmez.
///
/// Aralıklı kuralın düzenini seferin günü belirler: "3 günde bir" 24'ündeki
/// seferden sonra 27, 30 diye gider. Bu yüzden kuralda başlangıç günü yoktur.
@immutable
sealed class Tekrar {
  const new(this.aralik) : assert(aralik > 0, 'Aralık en az 1 olmalı');

  /// [kod] metnini okur; tanınmayan metinde [FormatException] atar.
  factory coz(String kod) {
    if (_coz(kod) case final t? when t.kod == kod) return t;
    throw FormatException('Tekrar değil', kod);
  }

  /// Bir cümleden veya sayfadan seçilebilen en büyük aralık.
  static const enCokAralik = 999;

  /// Kaç günde, haftada, ayda veya yılda bir.
  final int aralik;

  /// Kurala uyan ilk gün; [enErken] uyuyorsa odur. Düzen buradan başlar, bu
  /// yüzden aralık beklenmez.
  Gun ilk(Gun enErken);

  /// [sefer] gününün düzeninde, hem ondan hem [sonra] gününden sonraki ilk gün.
  Gun sonraki(Gun sefer, {required Gun sonra});

  /// Veritabanında ve yedekte duran kısa metin: "hafta/2/5".
  String get kod;

  @override
  bool operator ==(Object other) => other is Tekrar && other.kod == kod;

  @override
  int get hashCode => kod.hashCode;

  @override
  String toString() => kod;

  static Tekrar? _coz(String kod) {
    final [tur, ...kalan] = kod.split('/');
    if (kalan.isEmpty) return null;
    final n = int.tryParse(kalan.first);
    if (n == null || n < 1) return null;
    switch ((tur, kalan.sublist(1))) {
      case ('gun', []):
        return GunlukTekrar(n);
      case ('hafta', [final gunler]):
        final sayilar = [for (final g in gunler.split(',')) int.tryParse(g)];
        return sayilar.every((g) => g != null && g >= 1 && g <= 7)
            ? HaftalikTekrar([...sayilar.nonNulls], n)
            : null;
      case ('ay', ['son']):
        return AylikTekrar.sonGun(n);
      case ('ay', [final gun]):
        final g = int.tryParse(gun);
        return g != null && g >= 1 && g <= 31 ? AylikTekrar(g, n) : null;
      case ('yil', [final gun]):
        final [ay, ...g] = [for (final x in gun.split('-')) int.tryParse(x)];
        return ay != null && g.length == 1 && _varMi(ay, g.single)
            ? YillikTekrar(ay, g.single!, n)
            : null;
      case ('bitince', [final birim]):
        for (final b in TekrarBirimi.values) {
          if (b.name == birim) return BitinceTekrar(b, n);
        }
        return null;
      default:
        return null;
    }
  }

  static bool _varMi(int ay, int? gun) =>
      gun != null &&
      ay >= 1 &&
      ay <= 12 &&
      gun >= 1 &&
      gun <= _ayinSonu(2028, ay);
}

/// Her gün veya N günde bir.
final class GunlukTekrar extends Tekrar {
  /// N günde bir.
  const new([super.aralik = 1]);

  @override
  Gun ilk(Gun enErken) => enErken;

  @override
  Gun sonraki(Gun sefer, {required Gun sonra}) {
    final gecen = _enGec(sefer, sonra).farki(sefer);
    return sefer.ekle((gecen ~/ aralik + 1) * aralik);
  }

  @override
  String get kod => 'gun/$aralik';
}

/// Haftanın belli günlerinde, her hafta veya N haftada bir.
final class HaftalikTekrar extends Tekrar {
  /// [gunler]: pazartesi 1, pazar 7.
  factory(Iterable<int> gunler, [int aralik = 1]) =>
      HaftalikTekrar._(List.unmodifiable({...gunler}.toList()..sort()), aralik);

  const new _(this.gunler, super.aralik);

  /// Pazartesiden cumaya. Resmî tatiller hesaba katılmaz.
  static const isGunu = HaftalikTekrar._([1, 2, 3, 4, 5], 1);

  /// Cumartesi ve pazar.
  static const haftaSonu = HaftalikTekrar._([6, 7], 1);

  /// Haftanın günleri, sıralı.
  final List<int> gunler;

  @override
  Gun ilk(Gun enErken) => _bul(_pazartesi(enErken), enErken, 1);

  @override
  Gun sonraki(Gun sefer, {required Gun sonra}) =>
      _bul(_pazartesi(sefer), _enGec(sefer, sonra).ekle(1), aralik);

  /// [hafta] pazartesisinin düzeninde, [enErken] gününden önce olmayan ilk gün.
  Gun _bul(Gun hafta, Gun enErken, int aralik) {
    var h = enErken.farki(hafta) ~/ 7 ~/ aralik * aralik;
    while (true) {
      for (final g in gunler) {
        final gun = hafta.ekle(h * 7 + g - 1);
        if (gun.compareTo(enErken) >= 0) return gun;
      }
      h += aralik;
    }
  }

  static Gun _pazartesi(Gun g) => g.ekle(1 - g.haftaGunu);

  @override
  String get kod => 'hafta/$aralik/${gunler.join(',')}';
}

/// Ayın belli gününde, her ay veya N ayda bir. O gün olmayan ayda son gün
/// gelir; sonraki uzun ayda yine kendi gününe döner.
final class AylikTekrar extends Tekrar {
  /// [gun]: 1–31.
  const new(int this.gun, [super.aralik = 1])
    : assert(gun >= 1 && gun <= 31, 'Ayın günü 1–31 olmalı');

  /// Ayın son günü.
  const new sonGun([super.aralik = 1]) : gun = null;

  /// Ayın günü; son günse `null`.
  final int? gun;

  @override
  Gun ilk(Gun enErken) => _bul(enErken, enErken, 1);

  @override
  Gun sonraki(Gun sefer, {required Gun sonra}) =>
      _bul(sefer, _enGec(sefer, sonra).ekle(1), aralik);

  Gun _bul(Gun duzen, Gun enErken, int aralik) {
    final gecen = _ay(enErken) - _ay(duzen);
    var i = gecen ~/ aralik * aralik;
    while (true) {
      final g = _aydaki(_ay(duzen) + i, gun ?? 31);
      if (g.compareTo(enErken) >= 0) return g;
      i += aralik;
    }
  }

  @override
  String get kod => 'ay/$aralik/${gun ?? 'son'}';
}

/// Her yıl veya N yılda bir aynı gün. 29 Şubat, artık olmayan yılda 28'indedir.
final class YillikTekrar extends Tekrar {
  /// [ay] 1–12, [gun] o ayın günü.
  const new(this.ay, this.gun, [super.aralik = 1]);

  /// Ay.
  final int ay;

  /// Ayın günü.
  final int gun;

  @override
  Gun ilk(Gun enErken) => _bul(enErken.yil, enErken, 1);

  @override
  Gun sonraki(Gun sefer, {required Gun sonra}) =>
      _bul(sefer.yil, _enGec(sefer, sonra).ekle(1), aralik);

  Gun _bul(int duzen, Gun enErken, int aralik) {
    var yil = duzen + (enErken.yil - duzen) ~/ aralik * aralik;
    while (true) {
      final g = _aydaki(yil * 12 + ay - 1, gun);
      if (g.compareTo(enErken) >= 0) return g;
      yil += aralik;
    }
  }

  @override
  String get kod => 'yil/$aralik/$ay-$gun';
}

/// İşin bittiği günden belli bir süre sonra. Çiçek sulamak gibi son yapılışa
/// göre ilerleyen işler için.
final class BitinceTekrar extends Tekrar {
  /// Bitince [aralik] [birim] sonra.
  const new(this.birim, [super.aralik = 1]);

  /// Aralığın birimi.
  final TekrarBirimi birim;

  @override
  Gun ilk(Gun enErken) => enErken;

  /// [sonra], işin bittiği gündür; [sefer] gününe bakılmaz.
  @override
  Gun sonraki(Gun sefer, {required Gun sonra}) => switch (birim) {
    TekrarBirimi.gun => sonra.ekle(aralik),
    TekrarBirimi.hafta => sonra.ekle(aralik * 7),
    TekrarBirimi.ay => _aydaki(_ay(sonra) + aralik, sonra.gun),
    TekrarBirimi.yil => _aydaki(_ay(sonra) + aralik * 12, sonra.gun),
  };

  @override
  String get kod => 'bitince/$aralik/${birim.name}';
}

Gun _enGec(Gun a, Gun b) => a.compareTo(b) < 0 ? b : a;

/// Sıfırıncı yıldan beri kaçıncı ay.
int _ay(Gun g) => g.yil * 12 + g.ay - 1;

/// [ay] sırasındaki ayın [gun] günü; ay kısaysa son günü.
Gun _aydaki(int ay, int gun) {
  final (yil, sira) = (ay ~/ 12, ay % 12 + 1);
  final son = _ayinSonu(yil, sira);
  return Gun(yil, sira, gun < son ? gun : son);
}

int _ayinSonu(int yil, int ay) => DateTime.utc(yil, ay + 1, 0).day;
