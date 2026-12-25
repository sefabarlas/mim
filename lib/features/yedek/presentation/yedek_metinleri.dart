import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Yedek satırının adı: "24 Aralık, 03:10".
String yedekZamani(DateTime an, {required Gun bugun}) =>
    '${ayliGun(Gun.an(an), bugun: bugun)}, '
    '${GunSaati(an.hour, an.minute).metin}';

/// Yedek satırının ikincil bilgisi: "42 görev".
String yedekIcerigi(YedekOzeti ozet) => [
  '${ozet.gorev} görev',
  if (ozet.tur == YedekTuru.yuklemeOncesi) 'yükleme öncesi',
].join(', ');

/// Ayarlar'daki Yedek satırının değeri; sorun son yedekten önce gelir.
String? yedekDegeri(YedekDurumu d, {required Gun bugun}) => switch (d) {
  YedekDurumu(ariza: _?) => 'Alınamadı',
  YedekDurumu(yeriVar: false) => 'Klasör seç',
  YedekDurumu(gunluk: false) => 'Kapalı',
  YedekDurumu(:final son?) => cipZamani(
    Gun.an(son),
    GunSaati(son.hour, son.minute),
    bugun: bugun,
  ),
  _ => null,
};

/// Alınamayan yedeğin nedeni ve ne yapılacağı.
String arizaMetni(YedekAriza ariza, DateTime? son, {required Gun bugun}) {
  final (neden, yapilacak) = switch (ariza) {
    YedekAriza.klasor => (
      'Seçtiğin klasöre ulaşılamıyor.',
      'Klasörü yeniden seç.',
    ),
    YedekAriza.yazma => (
      'Dosya klasöre yazılamadı.',
      'Telefonda yer olduğundan emin ol.',
    ),
  };
  return [
    neden,
    if (son != null) 'Son yedek ${gundenItibaren(Gun.an(son), bugun: bugun)}.',
    yapilacak,
  ].join(' ');
}
