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
/// ([gunBasligiVar]) gün yinelenmez, yalnız saat yazar. [bugunuYaz], bugünün
/// işinde de günü yazar: "Bugün 18:30".
String satirZamani(
  Gun tarih,
  GunSaati? saat, {
  required Gun bugun,
  bool gunBasligiVar = false,
  bool bugunuYaz = false,
}) {
  if (gunBasligiVar || (tarih == bugun && !bugunuYaz)) {
    return saat?.metin ?? 'Saatsiz';
  }
  if (tarih == bugun.ekle(-1)) return 'Dün';

  final gun = switch (tarih) {
    _ when tarih == bugun => 'Bugün',
    _ when tarih == bugun.ekle(1) => 'Yarın',
    _ => '${_kisaAy(tarih)}${_yil(tarih, bugun)}',
  };
  final gecmis = tarih.compareTo(bugun) < 0;
  return saat == null || gecmis ? gun : '$gun ${saat.metin}';
}

/// "24 Aralık Perşembe"; [bugun] verilirse uzak günün yılı da yazar.
String uzunGun(Gun g, {Gun? bugun}) =>
    '${g.gun} ${ayAdlari[g.ay - 1]}${bugun == null ? '' : _yil(g, bugun)} '
    '${gunAdlari[g.haftaGunu - 1]}';

/// Aynı ay ve gün başka yılla karışmasın diye 300 günden uzakta " 2028".
String _yil(Gun g, Gun bugun) => g.farki(bugun).abs() > 300 ? ' ${g.yil}' : '';

const _kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

String _kisaAy(Gun g) => '${g.gun} ${ayAdlari[g.ay - 1].substring(0, 3)}';

/// "24 Ara Per".
String kisaGun(Gun g) => '${_kisaAy(g)} ${_kisaGunler[g.haftaGunu - 1]}';

/// Yazma alanındaki çip ve görev ekranındaki zaman:
/// "Yarın 10:30", "Pzt, 28 Ara".
String cipZamani(Gun tarih, GunSaati? saat, {required Gun bugun}) {
  final gun = switch (tarih) {
    _ when tarih == bugun => 'Bugün',
    _ when tarih == bugun.ekle(1) => 'Yarın',
    _ when tarih == bugun.ekle(-1) => 'Dün',
    _ =>
      '${_kisaGunler[tarih.haftaGunu - 1]}, ${_kisaAy(tarih)}'
          '${_yil(tarih, bugun)}',
  };
  return saat == null ? gun : '$gun ${saat.metin}';
}

/// Saatin yönelme hâli, okunuşuna göre: "16:05’e", "20:00’ye". Dakika sıfırsa
/// eki saat belirler.
String saateDogru(GunSaati s) {
  final sayi = s.dakika == 0 ? s.saat : s.dakika;
  final ek = switch (sayi % 10) {
    1 || 3 || 4 || 5 || 8 => 'e',
    2 || 7 => 'ye',
    6 => 'ya',
    9 => 'a',
    // Onluklar: sıfır, on, yirmi, otuz, kırk, elli.
    _ => sayi == 20 || sayi == 50 ? 'ye' : 'a',
  };
  return '${s.metin}’$ek';
}

/// Saatin bulunma hâli, okunuşuna göre: "15:00’te", "15:10’da". Dakika sıfırsa
/// eki saat belirler.
String saatinde(GunSaati s) {
  final sayi = s.dakika == 0 ? s.saat : s.dakika;
  final ek = switch (sayi % 10) {
    1 || 2 || 7 || 8 => 'de',
    3 || 4 || 5 => 'te',
    6 || 9 => 'da',
    _ when sayi == 40 => 'ta',
    _ when sayi == 20 || sayi == 50 => 'de',
    _ => 'da',
  };
  return '${s.metin}’$ek';
}

/// Günü geçmiş işin hangi günden kaldığı: "Dünden kaldı", "21 Aralık’tan
/// kaldı".
String gundenBeri(Gun g, {required Gun bugun}) {
  if (g == bugun.ekle(-1)) return 'Dünden kaldı';
  return '${gundenItibaren(g, bugun: bugun)} kaldı';
}

/// Günün ayrılma hâli: "bugünden", "dünden", "21 Aralık’tan".
String gundenItibaren(Gun g, {required Gun bugun}) {
  if (g == bugun) return 'bugünden';
  if (g == bugun.ekle(-1)) return 'dünden';
  final ek = switch (g.ay) {
    4 || 6 || 7 || 11 => 'dan',
    9 || 10 => 'den',
    _ => 'tan',
  };
  return '${g.gun} ${ayAdlari[g.ay - 1]}’$ek';
}

/// "24 Aralık"; uzak günün yılı da yazar.
String ayliGun(Gun g, {required Gun bugun}) =>
    '${g.gun} ${ayAdlari[g.ay - 1]}${_yil(g, bugun)}';
