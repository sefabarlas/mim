import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

const _aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const _gunler = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

/// Görev satırının solundaki zaman: "15:00", "Yarın 10:30", "1 Oca".
///
/// Geçmiş günde saat yazılmaz. Satır bir gün başlığının altındaysa
/// ([gunBasligiVar]) gün yinelenmez, yalnız saat yazar.
String satirZamani(
  Gun tarih,
  GunSaati? saat, {
  required Gun bugun,
  bool gunBasligiVar = false,
}) {
  if (gunBasligiVar || tarih == bugun) return saat?.metin ?? 'Saatsiz';
  if (tarih == bugun.ekle(-1)) return 'Dün';

  final gun = tarih == bugun.ekle(1)
      ? 'Yarın'
      : '${tarih.gun} ${_aylar[tarih.ay - 1].substring(0, 3)}';
  final gecmis = tarih.compareTo(bugun) < 0;
  return saat == null || gecmis ? gun : '$gun ${saat.metin}';
}

/// "24 Aralık Perşembe".
String uzunGun(Gun g) =>
    '${g.gun} ${_aylar[g.ay - 1]} ${_gunler[g.haftaGunu - 1]}';
