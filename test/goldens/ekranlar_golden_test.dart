@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/arama/presentation/arama_ekrani.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/ayarlar/presentation/ayar_bildirim_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/ayar_gun_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/bugun/presentation/widget_ipucu.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/cop/presentation/cop_ekrani.dart';
import 'package:mim/features/gelen_kutusu/presentation/gelen_kutusu_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/haftalik/presentation/haftalik_ekrani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/listeler/presentation/liste_ekrani.dart';
import 'package:mim/features/listeler/presentation/listeler_ekrani.dart';
import 'package:mim/features/listeler/presentation/tamamlananlar_ekrani.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yaklasan/presentation/yaklasan_ekrani.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';
import 'package:mim/features/yedek/presentation/yedek_uyarisi.dart';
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

const _ev = Liste(kimlik: 'ev', ad: 'Ev', renk: Renk.cam);
const _is = Liste(kimlik: 'is', ad: 'İş', renk: Renk.gok);
const _kisisel = Liste(kimlik: 'kisisel', ad: 'Kişisel', renk: Renk.mor);

const _alisveris = Etiket(kimlik: 'e1', ad: 'alışveriş', renk: Renk.cam);
const _fatura = Etiket(kimlik: 'e2', ad: 'fatura', renk: Renk.bal);
const _isEtiketi = Etiket(kimlik: 'e3', ad: 'iş', renk: Renk.mor);
const _telefon = Etiket(kimlik: 'e4', ad: 'telefon', renk: Renk.gok);

Seri _seri(Tekrar tekrar, Gun tarih, [GunSaati? saat]) =>
    Seri(kimlik: 's', tekrar: tekrar, tarih: tarih, saat: saat);

const _market = Gorev(
  kimlik: '3',
  ad: 'Market alışverişi',
  not: 'Bez çantaları al.',
  tarih: _bugun,
  saat: GunSaati(18, 30),
  liste: _ev,
  etiketler: [_alisveris],
  altGorevler: [
    AltGorev(kimlik: 'a1', ad: 'Süt', tamam: true),
    AltGorev(kimlik: 'a2', ad: 'Yumurta', tamam: true),
    AltGorev(kimlik: 'a3', ad: 'Ekmek'),
    AltGorev(kimlik: 'a4', ad: 'Zeytin'),
    AltGorev(kimlik: 'a5', ad: 'Bulaşık deterjanı'),
  ],
);

const _elektrik = Gorev(
  kimlik: '1',
  ad: 'Elektrik faturasını öde',
  tarih: Gun(2026, 12, 23),
  liste: _ev,
  etiketler: [_fatura],
);

final List<Gorev> _gorevler = [
  const Gorev(kimlik: '2', ad: 'Ayşe’yi ara', tarih: Gun(2026, 12, 22)),
  _elektrik,
  _market,
  Gorev(
    kimlik: '4',
    ad: 'Çiçekleri sula',
    tarih: _bugun,
    saat: const GunSaati(20, 0),
    seri: _seri(
      const BitinceTekrar(TekrarBirimi.gun, 3),
      _bugun,
      const GunSaati(20, 0),
    ),
  ),
  const Gorev(
    kimlik: '5',
    ad: 'Rapor gönder',
    tarih: _bugun,
    oncelik: Oncelik.yuksek,
    liste: _is,
  ),
  const Gorev(kimlik: '6', ad: 'Kitap siparişi ver', tarih: _bugun),
];

const _gelen = [
  Gorev(kimlik: '7', ad: 'Pasaportun süresine bak'),
  Gorev(kimlik: '8', ad: 'Kış lastiği için randevu al', etiketler: [_telefon]),
  Gorev(
    kimlik: '9',
    ad: 'Can’a doğum günü hediyesi seç',
    oncelik: Oncelik.orta,
  ),
  Gorev(kimlik: '10', ad: 'Balkona raf tak'),
];

final _yaklasan = [
  const Gorev(
    kimlik: '20',
    ad: 'Dişçiden randevu al',
    tarih: Gun(2026, 12, 25),
    saat: GunSaati(10, 30),
    etiketler: [_telefon],
  ),
  const Gorev(
    kimlik: '21',
    ad: 'Kargoyu şubeden al',
    tarih: Gun(2026, 12, 25),
    liste: _kisisel,
  ),
  const Gorev(
    kimlik: '22',
    ad: 'Annemlerle kahvaltı',
    tarih: Gun(2026, 12, 26),
    saat: GunSaati(10, 0),
  ),
  Gorev(
    kimlik: '23',
    ad: 'Haftalık plan',
    tarih: const Gun(2026, 12, 28),
    saat: const GunSaati(9, 0),
    seri: _seri(HaftalikTekrar(const [1]), const Gun(2026, 12, 28)),
  ),
  const Gorev(
    kimlik: '24',
    ad: 'Sunumu hazırla',
    tarih: Gun(2026, 12, 28),
    oncelik: Oncelik.yuksek,
    etiketler: [_isEtiketi],
  ),
  Gorev(
    kimlik: '25',
    ad: 'Kirayı yatır',
    tarih: const Gun(2027, 1, 1),
    liste: _ev,
    seri: _seri(const AylikTekrar(1), const Gun(2027, 1, 1)),
  ),
];

final List<Gorev> _evdekiler = [
  _elektrik,
  _market,
  Gorev(
    kimlik: '30',
    ad: 'Kirayı yatır',
    tarih: const Gun(2027, 1, 1),
    liste: _ev,
    seri: _seri(const AylikTekrar(1), const Gun(2027, 1, 1)),
  ),
  Gorev(
    kimlik: '31',
    ad: 'Su filtresini değiştir',
    tarih: const Gun(2027, 1, 15),
    liste: _ev,
    seri: _seri(const AylikTekrar(15, 3), const Gun(2027, 1, 15)),
  ),
  const Gorev(
    kimlik: '32',
    ad: 'Kombi bakımı için ara',
    liste: _ev,
    etiketler: [_telefon],
  ),
  const Gorev(kimlik: '33', ad: 'Salonun ampulünü değiştir', liste: _ev),
];

final List<Gorev> _faturalar = [
  _elektrik,
  Gorev(
    kimlik: '34',
    ad: 'İnternet faturası',
    tarih: const Gun(2026, 12, 29),
    liste: _ev,
    etiketler: const [_fatura],
    seri: _seri(const AylikTekrar(29), const Gun(2026, 12, 29)),
  ),
  Gorev(
    kimlik: '35',
    ad: 'Telefon faturası',
    tarih: const Gun(2027, 1, 5),
    liste: _kisisel,
    etiketler: const [_fatura],
    seri: _seri(const AylikTekrar(5), const Gun(2027, 1, 5)),
  ),
];

Gorev _biten(String ad, DateTime an, [Liste? liste]) =>
    Gorev(kimlik: '$ad $an', ad: ad, liste: liste, tamamlanma: an);

final List<Gorev> _bitenler = [
  _biten('Toplantı notlarını yolla', DateTime(2026, 12, 24, 11, 5), _is),
  _biten('Çöpü çıkar', DateTime(2026, 12, 24, 8, 40)),
  _biten('Eczaneye uğra', DateTime(2026, 12, 23, 18, 20)),
  _biten('Berber randevusu', DateTime(2026, 12, 23, 13)),
  _biten('Çöpü çıkar', DateTime(2026, 12, 23, 8, 35)),
  _biten('Su faturasını öde', DateTime(2026, 12, 21, 20, 10), _ev),
];

const List<Silinen> _cop = [
  (kimlik: '40', ad: 'Eski modemi iade et', kalan: 28),
  (kimlik: '41', ad: 'Spor salonunu ara', kalan: 12),
];

YedekKaydi _yedek(int gun, int dakika, int gorev, [YedekTuru? tur]) => (
  kimlik: '$gun',
  ozet: (
    tur: tur ?? YedekTuru.gunluk,
    an: DateTime(2026, 12, gun, 3, dakika).toUtc(),
    surum: '0.7.0',
    gorev: gorev,
    liste: 3,
    etiket: 4,
  ),
);

/// Klasörü seçilmiş, son yedeği bu gece alınmış Android.
final _yedekVar = YedekDurumu(
  gunluk: true,
  secilir: true,
  klasor: 'x',
  klasorAdi: 'Documents/Mim',
  son: DateTime(2026, 12, 24, 3, 10),
);

final List<YedekKaydi> _yedekler = [
  _yedek(24, 10, 42),
  _yedek(23, 10, 40),
  _yedek(22, 12, 41),
];

typedef _Hal = ({
  int sekme,
  List<Gorev> bugun,
  List<Gorev> gelen,
  List<Gorev> yaklasan,
  GunOzeti ozet,
});

const _Hal _bosHal = (
  sekme: 0,
  bugun: [],
  gelen: [],
  yaklasan: [],
  ozet: (ilk: false, biten: 0, yarin: 0),
);

Widget _anaEkran(
  _Hal hal,
  ThemeData tema,
  double yazi, {
  Izin? uyari,
  bool yedekUyarisi = false,
  bool ipucu = false,
}) => _ekran(
  AnaKabuk(
    secili: hal.sekme,
    onSec: (_) {},
    child: const [
      BugunEkrani(),
      GelenKutusuEkrani(),
      YaklasanEkrani(),
      ListelerEkrani(),
    ][hal.sekme],
  ),
  tema,
  yazi,
  hal: hal,
  uyari: uyari,
  yedekUyarisi: yedekUyarisi,
  ipucu: ipucu,
);

Widget _ekran(
  Widget ekran,
  ThemeData tema,
  double yazi, {
  _Hal hal = _bosHal,
  Gorev? gorev,
  Izin? uyari,
  bool yedekUyarisi = false,
  bool ipucu = false,
  SahteTelefon? telefon,
  List<Silinen> cop = _cop,
  YedekDurumu? yedek,
  List<YedekKaydi>? yedekler,
}) => ProviderScope(
  overrides: [
    copSaglayici.overrideWithValue(AsyncData(cop)),
    yedekDurumuSaglayici.overrideWithValue(AsyncData(yedek ?? _yedekVar)),
    yedeklerSaglayici.overrideWithValue(AsyncData(yedekler ?? _yedekler)),
    saatSaglayici.overrideWithValue(() => _simdi),
    veritabaniSaglayici.overrideWithValue(bellekVeritabani()),
    bugunSaglayici.overrideWithValue(
      AsyncData(bugunListesi(hal.bugun, _simdi)),
    ),
    gelenKutusuSaglayici.overrideWithValue(AsyncData(hal.gelen)),
    listelerSaglayici.overrideWithValue(
      const AsyncData([
        (liste: _ev, acik: 6),
        (liste: _is, acik: 4),
        (liste: _kisisel, acik: 3),
      ]),
    ),
    for (final (liste, acik) in [(_ev, 6), (_kisisel, 3)])
      listeSaglayici(liste.kimlik)
          .overrideWithValue(AsyncData((liste: liste, acik: acik))),
    etiketlerSaglayici.overrideWithValue(
      const AsyncData([_alisveris, _fatura, _isEtiketi, _telefon]),
    ),
    listeGorevleriSaglayici(_ev.kimlik)
        .overrideWithValue(AsyncData(_evdekiler)),
    listeGorevleriSaglayici(_kisisel.kimlik)
        .overrideWithValue(const AsyncData([])),
    etiketGorevleriSaglayici(_fatura.kimlik)
        .overrideWithValue(AsyncData(_faturalar)),
    tamamlananlarSaglayici.overrideWithValue(AsyncData(_bitenler)),
    butunGorevlerSaglayici.overrideWithValue(
      AsyncData([..._faturalar, _bitenler.last]),
    ),
    tarihsizlerSaglayici.overrideWithValue(
      AsyncData([..._gelen, ..._evdekiler.reversed.take(2)]),
    ),
    tercihlerSaglayici.overrideWithValue(const AsyncData(Tercihler())),
    yaklasanSaglayici.overrideWithValue(AsyncData(hal.yaklasan)),
    gunOzetiSaglayici.overrideWithValue(AsyncData(hal.ozet)),
    uyariSaglayici.overrideWithValue(uyari),
    yedekUyarisiSaglayici.overrideWithValue(yedekUyarisi),
    widgetIpucuSaglayici.overrideWithValue(ipucu),
    mikrofonVarSaglayici.overrideWithValue(true),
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

Future<void> _golden(
  String dosya,
  _Hal hal, {
  double yazi = 1,
  Izin? uyari,
  bool yedekUyarisi = false,
  bool ipucu = false,
}) => _ciz(
  dosya,
  (tema) => _anaEkran(
    hal,
    tema,
    yazi,
    uyari: uyari,
    yedekUyarisi: yedekUyarisi,
    ipucu: ipucu,
  ),
);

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

Future<void> _altGolden(String dosya, Widget ekran, {double yazi = 1}) =>
    _ciz(dosya, (tema) => _ekran(ekran, tema, yazi));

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
  _Hal hal(
    int sekme, {
    List<Gorev> bugun = const [],
    List<Gorev> gelen = _gelen,
    List<Gorev> yaklasan = const [],
    GunOzeti ozet = bos,
  }) => (
    sekme: sekme,
    bugun: bugun,
    gelen: gelen,
    yaklasan: yaklasan,
    ozet: ozet,
  );
  final dolu = hal(0, bugun: _gorevler);
  await _golden('ekran_bugun', dolu);
  await _golden('ekran_bugun_2x', dolu, yazi: 2);
  final ilk = hal(0, gelen: const [], ozet: (ilk: true, biten: 0, yarin: 0));
  await _golden('ekran_bugun_ilk', ilk);
  await _golden('ekran_bugun_ilk_2x', ilk, yazi: 2);
  final az = hal(0, bugun: [_elektrik, _market, _gorevler[3]]);
  await _golden('ekran_bugun_ipucu', az, ipucu: true);
  await _golden(
    'ekran_bugun_ipucu_2x',
    hal(0, bugun: const [_elektrik]),
    ipucu: true,
    yazi: 2,
  );
  await _golden(
    'ekran_bugun_bitti',
    hal(0, ozet: (ilk: false, biten: 8, yarin: 2)),
  );
  await _golden('ekran_gelen', hal(1));
  await _golden('ekran_gelen_bos', hal(1, gelen: const []));
  await _golden('ekran_yaklasan', hal(2, yaklasan: _yaklasan));
  await _golden('ekran_yaklasan_2x', hal(2, yaklasan: _yaklasan), yazi: 2);
  await _golden('ekran_yaklasan_bos', hal(2));
  await _golden('ekran_listeler', hal(3));
  await _golden('ekran_listeler_2x', hal(3), yazi: 2);
  await _altGolden('ekran_liste', ListeEkrani(kimlik: _ev.kimlik));
  await _altGolden('ekran_liste_2x', ListeEkrani(kimlik: _ev.kimlik), yazi: 2);
  await _altGolden('ekran_liste_bos', ListeEkrani(kimlik: _kisisel.kimlik));
  await _altGolden('ekran_tamamlananlar', const TamamlananlarEkrani());
  await _altGolden('ekran_arama', const AramaEkrani(aranan: 'fatura'));
  await _altGolden('ekran_arama_yok', const AramaEkrani(aranan: 'vergi'));
  for (final (ad, ekran) in const [
    ('haftalik', HaftalikEkrani()),
    ('ayarlar', AyarlarEkrani()),
    ('ayar_bildirim', AyarBildirimEkrani()),
    ('ayar_gun', AyarGunEkrani()),
  ]) {
    await _altGolden('ekran_$ad', ekran);
    await _altGolden('ekran_${ad}_2x', ekran, yazi: 2);
  }
  await _altGolden('ekran_cop', const CopEkrani());
  await _altGolden('ekran_cop_2x', const CopEkrani(), yazi: 2);
  await _ciz(
    'ekran_cop_bos',
    (tema) => _ekran(const CopEkrani(), tema, 1, cop: const []),
  );
  await _altGolden('ekran_yedek', const YedekEkrani());
  await _altGolden('ekran_yedek_2x', const YedekEkrani(), yazi: 2);
  await _ciz(
    'ekran_yedek_iphone',
    (tema) => _ekran(
      const YedekEkrani(),
      tema,
      1,
      yedek: YedekDurumu(
        gunluk: true,
        secilir: false,
        son: DateTime(2026, 12, 24, 3, 10),
      ),
      yedekler: [_yedek(24, 40, 42, YedekTuru.yuklemeOncesi), ..._yedekler],
    ),
  );
  await _ciz(
    'ekran_yedek_secilmedi',
    (tema) => _ekran(
      const YedekEkrani(),
      tema,
      1,
      yedek: const YedekDurumu(gunluk: true, secilir: true),
      yedekler: const [],
    ),
  );
  for (final yazi in const [1.0, 2.0]) {
    await _ciz(
      'ekran_yedek_hata${yazi == 1 ? '' : '_2x'}',
      (tema) => _ekran(
        const YedekEkrani(),
        tema,
        yazi,
        yedek: YedekDurumu(
          gunluk: true,
          secilir: true,
          klasor: 'x',
          klasorAdi: 'Documents/Mim',
          son: DateTime(2026, 12, 22, 3, 12),
          ariza: YedekAriza.klasor,
        ),
        // Klasöre ulaşılamayınca içindekiler de okunamaz.
        yedekler: const [],
      ),
    );
  }
  await _altGolden('ekran_etiket', EtiketEkrani(kimlik: _fatura.kimlik));
  await _gorevGolden('ekran_gorev', _market);
  await _gorevGolden('ekran_gorev_2x', _market, yazi: 2);
  await _gorevGolden(
    'ekran_gorev_zamansiz',
    const Gorev(kimlik: '7', ad: 'Pasaportun süresine bak'),
  );

  await _gorevGolden('ekran_gorev_bitmis', _bitenler.last);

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
  final hatirlatti = hal(0, bugun: [bekleyen, ..._gorevler.skip(1)]);
  await _golden('ekran_bugun_hatirlatti', hatirlatti);
  await _golden('ekran_bugun_uyari', dolu, uyari: Izin.pil);
  await _golden('ekran_bugun_uyari_2x', dolu, uyari: Izin.pil, yazi: 2);
  await _golden('ekran_bugun_yedek', dolu, yedekUyarisi: true);
  await _golden('ekran_bugun_yedek_2x', dolu, yedekUyarisi: true, yazi: 2);
  await _gorevGolden('ekran_gorev_bekliyor', bekleyen);
  await _gorevGolden('ekran_gorev_bekliyor_2x', bekleyen, yazi: 2);

  final acik = {for (final i in Izin.values) i: true};
  final yarim = {for (final i in Izin.values) i: i == Izin.bildirim};
  await _kontrolGolden('ekran_kontrol_android', yarim);
  await _kontrolGolden('ekran_kontrol_android_2x', yarim, yazi: 2);
  await _kontrolGolden('ekran_kontrol_iphone', {Izin.bildirim: false});
  await _kontrolGolden('ekran_kontrol_deneme', acik);
  // iPhone'un en büyük erişilebilirlik boyutu; düğmeler alt alta gelir.
  await _kontrolGolden('ekran_kontrol_deneme_3x', acik, yazi: 3.12);
  await _kontrolGolden('ekran_kontrol_gelmedi', acik, bas: 'Gelmedi');
  await _kontrolGolden('ekran_kontrol_tamam', acik, geldi: true);
}
