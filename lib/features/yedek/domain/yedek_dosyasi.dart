import 'dart:convert';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:mim/shared/zaman/gun.dart';

/// Yedeğin neden alındığı; adı dosyanın adına ve içine yazılır.
enum YedekTuru {
  /// Günde bir, kendiliğinden. Yalnız bunların eskisi silinir.
  gunluk('gunluk'),

  /// "Şimdi yedekle" ile.
  elle('elle'),

  /// Başka bir yedek yüklenmeden hemen önce.
  yuklemeOncesi('yukleme-oncesi');

  new(this.ad);

  /// Dosyadaki adı.
  final String ad;
}

/// Yedek dosyasının veriden önce gelen özeti.
typedef YedekOzeti = ({
  YedekTuru tur,
  DateTime an,
  String surum,
  int gorev,
  int liste,
  int etiket,
});

/// Tablo adına göre satırlar; her satır sütun adına göre değerlerdir.
typedef YedekVerisi = Map<String, List<Map<String, Object?>>>;

/// Dosyanın neden yüklenemediği.
enum YedekSorunu {
  /// Mim'in yazmadığı dosya.
  yabanci('Bu dosya bir Mim yedeği değil.'),

  /// Yarım kalmış veya elle değiştirilmiş yedek.
  bozuk('Yedek dosyası eksik veya bozuk. Başka bir yedek dene.'),

  /// Daha yeni bir Mim'in yedeği.
  yeni('Bu yedek Mim’in daha yeni bir sürümüyle alınmış. Önce Mim’i güncelle.');

  new(this.metin);

  /// Kullanıcıya söylenen.
  final String metin;
}

/// Dosya yüklenemez. İçindeki metin taşınmaz, yalnız nedeni.
final class YedekHatasi implements Exception {
  /// Nedeniyle.
  const new(this.sorun);

  /// Neden.
  final YedekSorunu sorun;

  @override
  String toString() => 'YedekHatasi(${sorun.name})';
}

/// Dosya biçiminin sürümü. Yedeklenen bir tabloya sütun eklenince veya yeni
/// bir tablo yedeğe girince artar; eski biçimler açılmaya devam eder.
const yedekBicimi = 2;

const _uygulama = 'com.sefabarlas.mim';

/// Dosyanın bu kadarlık başında özet bütünüyle vardır.
const yedekOzetBoyu = 1024;

/// "mim-gunluk-2026-12-24-031005.json"; saat telefonunkidir.
String yedekAdi(YedekTuru tur, DateTime an) {
  String iki(int n) => '$n'.padLeft(2, '0');
  return 'mim-${tur.ad}-${Gun.an(an)}-'
      '${iki(an.hour)}${iki(an.minute)}${iki(an.second)}.json';
}

/// Klasördeki dosya bir Mim yedeği olabilir mi; asıl denetim özetindedir.
/// Kopyalanınca adına "(1)" eklenen yedek de listede görünür.
bool yedekAdiMi(String ad) => ad.startsWith('mim-') && ad.endsWith('.json');

/// Mim'in kendiliğinden yazdığı günlük yedeğin adı mı. Temizlik yalnız bunlara
/// bakar; bu yüzden benzeyen ad yetmez.
bool gunlukYedekAdiMi(String ad) => _gunluk.stringMatch(ad) == ad;

final _gunluk = RegExp(
  'mim-${YedekTuru.gunluk.ad}-'
  r'\d{4}-\d{2}-\d{2}-\d{6}\.json',
);

/// Dosyanın içeriği: ilk satırı özet, kalanı veridir.
String yedekYaz(
  YedekVerisi veri, {
  required YedekTuru tur,
  required DateTime an,
  required String surum,
}) {
  final ozet = jsonEncode({
    'uygulama': _uygulama,
    'bicim': yedekBicimi,
    'surum': surum,
    'tur': tur.ad,
    'an': an.toUtc().toIso8601String(),
    'sayi': _say(veri),
  });
  return '${ozet.substring(0, ozet.length - 1)},\n"veri":${jsonEncode(veri)}}';
}

/// Dosyanın başından özeti; Mim yedeği değilse `null`. Başka programın yeniden
/// biçimlediği dosyada da yoktur.
YedekOzeti? yedekOzetiCoz(List<int> bas) {
  // Özet satırı virgülle biter; kapatılınca kendi başına JSON olur.
  final son = bas.indexOf(0x0A);
  if (son < 1 || bas[son - 1] != 0x2C) return null;
  try {
    return _ozet(jsonDecode('${utf8.decode(bas.sublist(0, son - 1))}}'));
  } on Object {
    return null;
  }
}

/// Dosyayı okur. Yüklenemeyecek dosyada [YedekHatasi] atar. Satırların
/// içeriğine bakmaz; onu veritabanı denetler.
({YedekOzeti ozet, YedekVerisi veri}) yedekCoz(List<int> dosya) {
  final Object? json;
  try {
    // utf8, başa eklenmiş BOM işaretini kendisi atar.
    json = jsonDecode(utf8.decode(dosya));
  } on FormatException {
    throw YedekHatasi(
      yedekOzetiCoz(dosya) == null ? YedekSorunu.yabanci : YedekSorunu.bozuk,
    );
  }
  if (json is! Map<String, dynamic> || json['uygulama'] != _uygulama) {
    throw const YedekHatasi(YedekSorunu.yabanci);
  }
  if (json['bicim'] case final int b when b > yedekBicimi) {
    throw const YedekHatasi(YedekSorunu.yeni);
  }
  final ozet = _ozet(json);
  final veri = _veri(json['veri']);
  if (ozet == null || veri == null || !mapEquals(_say(veri), _sayi(ozet))) {
    throw const YedekHatasi(YedekSorunu.bozuk);
  }
  return (ozet: ozet, veri: veri);
}

YedekOzeti? _ozet(Object? json) {
  if (json
      case {
        'uygulama': _uygulama,
        'bicim': final int bicim,
        'surum': final String surum,
        'tur': final String tur,
        'an': final String an,
        'sayi': {
          'gorev': final int gorev,
          'liste': final int liste,
          'etiket': final int etiket,
        },
      }
      when bicim >= 1) {
    final bilinen = YedekTuru.values.where((t) => t.ad == tur).firstOrNull;
    final zaman = DateTime.tryParse(an);
    if (bilinen == null || zaman == null) return null;
    return (
      tur: bilinen,
      an: zaman.toUtc(),
      surum: surum,
      gorev: gorev,
      liste: liste,
      etiket: etiket,
    );
  }
  return null;
}

YedekVerisi? _veri(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  final veri = <String, List<Map<String, Object?>>>{};
  for (final MapEntry(key: tablo, value: satirlar) in json.entries) {
    if (satirlar is! List || satirlar.any((s) => s is! Map<String, dynamic>)) {
      return null;
    }
    veri[tablo] = satirlar.cast<Map<String, dynamic>>();
  }
  return veri;
}

/// Ekranda yazan sayılar: açık görevler, listeler ve etiketler.
Map<String, int> _say(YedekVerisi veri) => {
  'gorev': (veri['gorev'] ?? const [])
      .where((g) => g['tamamlanma'] == null && g['silinme'] == null)
      .length,
  'liste': veri['liste']?.length ?? 0,
  'etiket': veri['etiket']?.length ?? 0,
};

Map<String, int> _sayi(YedekOzeti o) => {
  'gorev': o.gorev,
  'liste': o.liste,
  'etiket': o.etiket,
};
