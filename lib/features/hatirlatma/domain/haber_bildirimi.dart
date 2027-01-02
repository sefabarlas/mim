import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Haber veren bildirimin numarası. Bir işin en çok iki haberi ekranda durur:
/// [verildi] olan "sana iş verdi" ve öbürlerinin sonuncusu. Hatırlatmaların
/// hiç kullanmadığı numaralardır. iPhone eklentisi de aynısını hesaplar.
int haberNo(String gorev, {required bool verildi}) {
  const yer = (1 << 25) - ayrilmisBildirim;
  final no = bildirimOzeti(gorev) % yer * 2 + (verildi ? 0 : 1);
  return ayrilmisBildirim + no * 4 + _sonuncu;
}

/// Hatırlatmalar her işin dört numarasından ilk üçünü kullanır.
const _sonuncu = 3;

/// [no] bir haberin numarası mı.
bool haberMi(int no) =>
    no >= ayrilmisBildirim && (no - ayrilmisBildirim) % 4 == _sonuncu;

/// [no], "sana iş verdi" haberinin mi.
bool verildiMi(int no) => haberMi(no) && ((no - ayrilmisBildirim) ~/ 4).isEven;

/// Haberin başlığı ve altındaki yazı: "Ayşe sana iş verdi", "Eczaneden ilacı
/// al, bugün 18:00". [gizli] ise işin adı ve zamanı yazmaz. Adı bilinmeyen
/// kişi [karsiAd] ile, o da yoksa adsız anılır.
({String baslik, String? govde}) haberMetni(
  HaberIcerigi h, {
  required Gun bugun,
  required bool gizli,
  String? karsiAd,
}) {
  final kim = h.kim.trim().isEmpty ? karsiAd ?? 'Öbür kişi' : h.kim.trim();
  final baslik = switch (h.tur) {
    HaberTuru.verildi => '$kim sana iş verdi',
    HaberTuru.saat => '$kim saati değiştirdi',
    HaberTuru.birakti => '$kim işi bıraktı',
    HaberTuru.alindi => '$kim aldı',
    HaberTuru.bitti => '$kim bitirdi',
  };
  final zamanli = h.tur == HaberTuru.verildi || h.tur == HaberTuru.saat;
  return (
    baslik: baslik,
    govde: gizli
        ? null
        : [h.ad.trim(), if (zamanli) ?_zaman(h, bugun)].join(', '),
  );
}

String? _zaman(HaberIcerigi h, Gun bugun) {
  final tarih = h.tarih;
  if (tarih == null) return h.tur == HaberTuru.saat ? 'tarihi kalktı' : null;
  final gun = switch (tarih) {
    _ when tarih == bugun => 'bugün',
    _ when tarih == bugun.ekle(1) => 'yarın',
    _ when tarih == bugun.ekle(-1) => 'dün',
    _ => ayliGun(tarih, bugun: bugun),
  };
  return [gun, ?h.saat?.metin].join(' ');
}
