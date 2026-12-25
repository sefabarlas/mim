@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/gelen_kutusu/presentation/gelen_kutusu_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../yardimci/sahte_telefon.dart';
import '../yardimci/uygulama.dart';

// 24 Aralık 2026 Perşembe, 15:05.
final _simdi = DateTime(2026, 12, 24, 15, 5);
const _bugun = Gun(2026, 12, 24);

Etiket _etiket(String ad) => Etiket(kimlik: ad, ad: ad, renk: Renk.gri);

final _gorevler = [
  Gorev(
    kimlik: '1',
    ad: 'Elektrik faturasını öde',
    tarih: const Gun(2026, 12, 22),
    etiketler: [_etiket('fatura')],
  ),
  const Gorev(kimlik: '2', ad: 'Ayşe’yi ara', tarih: Gun(2026, 12, 23)),
  Gorev(
    kimlik: '3',
    ad: 'Market alışverişi',
    tarih: _bugun,
    saat: const GunSaati(18, 30),
    etiketler: [_etiket('alışveriş')],
  ),
  const Gorev(
    kimlik: '4',
    ad: 'Çiçekleri sula',
    tarih: _bugun,
    saat: GunSaati(20, 0),
    seri: Seri(
      kimlik: 's',
      tekrar: BitinceTekrar(TekrarBirimi.gun, 3),
      tarih: _bugun,
      saat: GunSaati(20, 0),
    ),
  ),
  const Gorev(
    kimlik: '5',
    ad: 'Rapor gönder',
    tarih: _bugun,
    oncelik: Oncelik.yuksek,
  ),
  const Gorev(kimlik: '6', ad: 'Kitap siparişi ver', tarih: _bugun),
];

final _gelen = [
  const Gorev(kimlik: '7', ad: 'Pasaportun süresine bak'),
  Gorev(
    kimlik: '8',
    ad: 'Kış lastiği için randevu al',
    etiketler: [_etiket('telefon')],
  ),
  const Gorev(
    kimlik: '9',
    ad: 'Can’a doğum günü hediyesi seç',
    oncelik: Oncelik.orta,
  ),
  const Gorev(kimlik: '10', ad: 'Balkona raf tak'),
];

typedef _Hal = ({
  int sekme,
  List<Gorev> bugun,
  List<Gorev> gelen,
  GunOzeti ozet,
});

const _Hal _bosHal = (
  sekme: 0,
  bugun: [],
  gelen: [],
  ozet: (ilk: false, biten: 0, yarin: 0),
);

Widget _anaEkran(_Hal hal, ThemeData tema, double yazi, Izin? uyari) => _ekran(
  AnaKabuk(
    secili: hal.sekme,
    onSec: (_) {},
    child: hal.sekme == 0 ? const BugunEkrani() : const GelenKutusuEkrani(),
  ),
  tema,
  yazi,
  hal: hal,
  uyari: uyari,
);

Widget _ekran(
  Widget ekran,
  ThemeData tema,
  double yazi, {
  _Hal hal = _bosHal,
  Gorev? gorev,
  Izin? uyari,
  SahteTelefon? telefon,
}) => ProviderScope(
  overrides: [
    saatSaglayici.overrideWithValue(() => _simdi),
    veritabaniSaglayici.overrideWithValue(bellekVeritabani()),
    bugunSaglayici.overrideWithValue(
      AsyncData(bugunListesi(hal.bugun, _simdi)),
    ),
    gelenKutusuSaglayici.overrideWithValue(AsyncData(hal.gelen)),
    gunOzetiSaglayici.overrideWithValue(AsyncData(hal.ozet)),
    uyariSaglayici.overrideWithValue(uyari),
    odaktaGosterSaglayici.overrideWithValue(const AsyncData(false)),
    ...telefonla(telefon ?? SahteTelefon()),
    if (gorev != null)
      gorevSaglayici(gorev.kimlik).overrideWith((_) => Stream.value(gorev)),
  ],
  child: Theme(
    data: tema,
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        padding: const EdgeInsets.only(top: 44),
        textScaler: TextScaler.linear(yazi),
      ),
      child: SizedBox(
        width: 390,
        height: 844,
        child: ScaffoldMessenger(child: ekran),
      ),
    ),
  ),
);

Future<void> _golden(String dosya, _Hal hal, {double yazi = 1, Izin? uyari}) =>
    _ciz(dosya, (tema) => _anaEkran(hal, tema, yazi, uyari));

/// Hatırlatma kontrolü; [bas] verilirse iki temada da o düğmeye basılır.
Future<void> _kontrolGolden(
  String dosya,
  Map<Izin, bool> ayarlar, {
  bool geldi = false,
  String? bas,
  double yazi = 1,
}) => _ciz(
  dosya,
  (tema) => _ekran(
    HatirlatmaKontrolu(denemeGeldi: geldi),
    tema,
    yazi,
    telefon: SahteTelefon(ayarlar: {...ayarlar}),
  ),
  once: (tester) async {
    await tester.pumpAndSettle();
    if (bas == null) return;
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(bas).first);
      await tester.pumpAndSettle();
    }
  },
);

Future<void> _gorevGolden(String dosya, Gorev g, {double yazi = 1}) => _ciz(
  dosya,
  (tema) => _ekran(GorevEkrani(kimlik: g.kimlik), tema, yazi, gorev: g),
);

Future<void> _ciz(
  String dosya,
  Widget Function(ThemeData) ekran, {
  PumpAction once = onlyPumpAndSettle,
}) => goldenTest(
  dosya,
  fileName: dosya,
  pumpBeforeTest: once,
  constraints: const BoxConstraints(maxWidth: 780, maxHeight: 844),
  builder: () => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final tema in [MimTema.acik(), MimTema.koyu()]) ekran(tema),
    ],
  ),
);

Future<void> main() async {
  const bos = (ilk: false, biten: 0, yarin: 0);
  final dolu = (sekme: 0, bugun: _gorevler, gelen: _gelen, ozet: bos);
  await _golden('ekran_bugun', dolu);
  await _golden('ekran_bugun_2x', dolu, yazi: 2);
  await _golden('ekran_bugun_ilk', (
    sekme: 0,
    bugun: const [],
    gelen: const [],
    ozet: (ilk: true, biten: 0, yarin: 0),
  ));
  await _golden('ekran_bugun_bitti', (
    sekme: 0,
    bugun: const [],
    gelen: _gelen,
    ozet: (ilk: false, biten: 8, yarin: 2),
  ));
  await _golden('ekran_gelen', (
    sekme: 1,
    bugun: const [],
    gelen: _gelen,
    ozet: bos,
  ));
  await _golden('ekran_gelen_bos', (
    sekme: 1,
    bugun: const [],
    gelen: const [],
    ozet: bos,
  ));
  const gorev = Gorev(
    kimlik: '3',
    ad: 'Market alışverişi',
    not: 'Bez çantaları al.',
    tarih: _bugun,
    saat: GunSaati(18, 30),
  );
  await _gorevGolden('ekran_gorev', gorev);
  await _gorevGolden('ekran_gorev_2x', gorev, yazi: 2);
  await _gorevGolden(
    'ekran_gorev_zamansiz',
    const Gorev(kimlik: '7', ad: 'Pasaportun süresine bak'),
  );

  final tekrarli = Gorev(
    kimlik: '12',
    ad: 'Haftalık planı yap',
    tarih: const Gun(2026, 12, 28),
    saat: const GunSaati(9, 0),
    seri: Seri(
      kimlik: 's',
      tekrar: HaftalikTekrar(const [1, 3, 5]),
      tarih: const Gun(2026, 12, 28),
      saat: const GunSaati(9, 0),
    ),
  );
  await _gorevGolden('ekran_gorev_tekrar', tekrarli);
  await _gorevGolden('ekran_gorev_tekrar_2x', tekrarli, yazi: 2);

  // 15:00'te hatırlattı, yanıt bekliyor.
  const bekleyen = Gorev(
    kimlik: '11',
    ad: 'Eczaneden ilacı al',
    tarih: _bugun,
    saat: GunSaati(15, 0),
    hatirlatmalar: {0, 1, 2},
  );
  final hatirlatti = (
    sekme: 0,
    bugun: [bekleyen, ..._gorevler],
    gelen: _gelen,
    ozet: bos,
  );
  await _golden('ekran_bugun_hatirlatti', hatirlatti);
  await _golden('ekran_bugun_uyari', dolu, uyari: Izin.pil);
  await _golden('ekran_bugun_uyari_2x', dolu, uyari: Izin.pil, yazi: 2);
  await _gorevGolden('ekran_gorev_bekliyor', bekleyen);
  await _gorevGolden('ekran_gorev_bekliyor_2x', bekleyen, yazi: 2);

  final acik = {for (final i in Izin.values) i: true};
  final yarim = {for (final i in Izin.values) i: i == Izin.bildirim};
  await _kontrolGolden('ekran_kontrol_android', yarim);
  await _kontrolGolden('ekran_kontrol_android_2x', yarim, yazi: 2);
  await _kontrolGolden('ekran_kontrol_iphone', {Izin.bildirim: false});
  await _kontrolGolden('ekran_kontrol_deneme', acik);
  await _kontrolGolden('ekran_kontrol_gelmedi', acik, bas: 'Gelmedi');
  await _kontrolGolden('ekran_kontrol_tamam', acik, geldi: true);
}
