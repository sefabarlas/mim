import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Ay adları, ocaktan başlayarak.
const ayAdlari = [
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

/// Gün adları, pazartesiden başlayarak.
const gunAdlari = [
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

  final gun = tarih == bugun.ekle(1) ? 'Yarın' : _kisaAy(tarih);
  final gecmis = tarih.compareTo(bugun) < 0;
  return saat == null || gecmis ? gun : '$gun ${saat.metin}';
}

/// "24 Aralık Perşembe".
String uzunGun(Gun g) =>
    '${g.gun} ${ayAdlari[g.ay - 1]} ${gunAdlari[g.haftaGunu - 1]}';

const _kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

String _kisaAy(Gun g) => '${g.gun} ${ayAdlari[g.ay - 1].substring(0, 3)}';

/// "24 Ara Per".
String kisaGun(Gun g) => '${_kisaAy(g)} ${_kisaGunler[g.haftaGunu - 1]}';

/// Yazma alanındaki zaman çipi: "Yarın 10:30", "Pzt, 28 Ara".
String cipZamani(Gun tarih, GunSaati? saat, {required Gun bugun}) {
  final gun = switch (tarih) {
    _ when tarih == bugun => 'Bugün',
    _ when tarih == bugun.ekle(1) => 'Yarın',
    _ => '${_kisaGunler[tarih.haftaGunu - 1]}, ${_kisaAy(tarih)}',
  };
  return saat == null ? gun : '$gun ${saat.metin}';
}
