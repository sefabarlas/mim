@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/gun_saat_sayfasi.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/cop/presentation/cop_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/features/gorev/presentation/etiket_sayfasi.dart';
import 'package:mim/features/gorev/presentation/liste_sayfasi.dart';
import 'package:mim/features/gorev/presentation/tekrar_sayfasi.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

// 24 Aralık 2026 Perşembe, 15:05.
final _simdi = DateTime(2026, 12, 24, 15, 5);
const _bugun = Gun(2026, 12, 24);

class _HazirTaslak extends TaslakDenetimi {
  new(this._metin, this._liste, this._kim, {required this._sesli});
  final String _metin;
  final String? _liste;
  final Kisi? _kim;
  final bool _sesli;

  @override
  Taslak build() =>
      Taslak(metin: _metin, liste: _liste, kim: _kim, sesli: _sesli);
}

class _HazirDinleme extends DinlemeDenetimi {
  new(this._hal);
  final DinlemeHali _hal;

  @override
  DinlemeHali build() {
    super.build();
    duzey.value = 1;
    return _hal;
  }
}

const _ev = Liste(kimlik: 'l1', ad: 'Ev', renk: Renk.cam);
const _ortak = Liste(kimlik: 'l4', ad: 'Ev', renk: Renk.cam, ortak: true);

List<Override> _kayitlar({Liste? ek}) => [
  listelerSaglayici.overrideWithValue(
    AsyncData([
      const (liste: _ev, acik: 6),
      const (liste: Liste(kimlik: 'l2', ad: 'İş', renk: Renk.gok), acik: 4),
      const (
        liste: Liste(kimlik: 'l3', ad: 'Kişisel', renk: Renk.mor),
        acik: 3,
      ),
      if (ek != null) (liste: ek, acik: 6),
    ]),
  ),
  etiketlerSaglayici.overrideWithValue(
    const AsyncData([
      Etiket(kimlik: 'e1', ad: 'alışveriş', renk: Renk.cam),
      Etiket(kimlik: 'e2', ad: 'fatura', renk: Renk.bal),
      Etiket(kimlik: 'e3', ad: 'iş', renk: Renk.mor),
      Etiket(kimlik: 'e4', ad: 'telefon', renk: Renk.gok),
    ]),
  ),
];

Widget _yazma(
  String metin, {
  String? liste,
  Kisi? kim,
  DinlemeHali ses = DinlemeHali.bos,
}) => ProviderScope(
  overrides: [
    saatSaglayici.overrideWithValue(() => _simdi),
    gunBolumleriSaglayici.overrideWithValue(const GunBolumleri()),
    mikrofonVarSaglayici.overrideWithValue(true),
    dinlemeSaglayici.overrideWith(() => _HazirDinleme(ses)),
    taslakSaglayici.overrideWith(
      () => _HazirTaslak(metin, liste, kim, sesli: ses != DinlemeHali.bos),
    ),
    birlikteBilgisiSaglayici.overrideWithValue(
      const AsyncData(Birlikte('Ayşe', yeni: false)),
    ),
    ..._kayitlar(ek: _ortak),
  ],
  child: const HizliEkleme(),
);

Widget _sayfa(Widget sayfa, {double yazi = 1}) => Builder(
  builder: (context) => MediaQuery.withClampedTextScaling(
    minScaleFactor: yazi,
    child: Material(color: context.mimRenkler.zeminYukseltilmis, child: sayfa),
  ),
);

Future<void> _golden(String dosya, List<Widget> parcalar) => goldenTest(
  dosya,
  fileName: dosya,
  constraints: const BoxConstraints(maxWidth: 780),
  builder: () => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final tema in [MimTema.acik(), MimTema.koyu()])
        Theme(
          data: tema,
          child: Builder(
            builder: (context) => Material(
              color: context.mimRenkler.zemin,
              child: SizedBox(
                width: MimBoyut.ekranGenislik,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final p in parcalar)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 640),
                        child: p,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  ),
);

Future<void> main() async {
  await _golden('hizli_ekleme', [
    _yazma(''),
    _yazma('yarın 10:30’da dişçi'),
    _yazma('pazartesi sunumu hazırla #iş !yüksek'),
    _yazma('bisiklet kaskı al'),
    _yazma('yarın ampulü değiştir', liste: _ev.kimlik),
  ]);
  await _golden('hizli_ekleme_kim', [
    _yazma('eczaneden ilacı al 18’de', liste: _ortak.kimlik),
    _yazma('eczaneden ilacı al 18’de', liste: _ortak.kimlik, kim: Kisi.karsi),
  ]);
  const soz = 'yarın akşam sekizde annemi ara';
  await _golden('hizli_ekleme_ses', [
    _yazma('', ses: DinlemeHali.dinliyor),
    _yazma(soz, ses: DinlemeHali.dinliyor),
    _yazma(soz, ses: DinlemeHali.bitti),
  ]);
  await _golden('hizli_ekleme_ses_mesaj', [
    for (final hal in [
      DinlemeHali.duyulmadi,
      DinlemeHali.izinYok,
      DinlemeHali.paketYok,
      DinlemeHali.paketIniyor,
    ])
      _yazma('', ses: hal),
  ]);
  await _golden('hizli_ekleme_ses_2x', [
    for (final hal in [DinlemeHali.dinliyor, DinlemeHali.paketYok])
      _sayfa(_yazma('', ses: hal), yazi: 2),
    _sayfa(_yazma(soz, ses: DinlemeHali.bitti), yazi: 2),
  ]);
  await _golden('hizli_ekleme_tekrar', [
    _yazma('her pazartesi 9’da haftalık plan'),
  ]);
  await _golden('zaman_sayfasi', [
    _sayfa(
      ZamanSayfasi(tarih: _bugun, saat: const GunSaati(18, 30), simdi: _simdi),
    ),
  ]);
  await _golden('tekrar_sayfasi', [
    _sayfa(const TekrarSayfasi(secili: null, gun: _bugun)),
    _sayfa(
      const OzelTekrarSayfasi(
        tekrar: BitinceTekrar(TekrarBirimi.gun, 3),
        gun: _bugun,
      ),
    ),
  ]);
  await _golden('ayar_sayfalari', [
    _sayfa(const TemaSayfasi(secili: TemaSecimi.telefon)),
    _sayfa(const GunSaatSayfasi(gun: DateTime.sunday, saat: GunSaati(19, 0))),
  ]);
  final onaylar = [
    _sayfa(copBosaltmaOnayi(2)),
    _sayfa(
      yuklemeOnayi((
        tur: YedekTuru.gunluk,
        an: DateTime(2026, 12, 23, 3, 10).toUtc(),
        surum: '0.7.0',
        gorev: 40,
        liste: 3,
        etiket: 4,
      ), bugun: _bugun),
    ),
  ];
  await _golden('onay_sayfalari', onaylar);
  await _golden('onay_sayfalari_2x', [
    for (final o in onaylar) _sayfa(o, yazi: 2),
  ]);
  await _golden('duzenle_sayfasi', [
    _sayfa(
      DuzenleSayfasi(
        baslik: 'Yeni liste',
        ad: 'Tatil',
        renk: Renk.deniz,
        adVar: '',
        onKaydet: (_, _) async => true,
      ),
    ),
    _sayfa(
      DuzenleSayfasi(
        baslik: 'Etiketi düzenle',
        ad: 'fatura',
        renk: Renk.bal,
        adVar: '',
        silinir: true,
        onKaydet: (_, _) async => true,
      ),
    ),
  ]);
  final secim = [
    ProviderScope(
      overrides: _kayitlar(),
      child: _sayfa(ListeSayfasi(secili: _ev.kimlik)),
    ),
    ProviderScope(
      overrides: _kayitlar(),
      child: _sayfa(const EtiketSayfasi(secili: ['alışveriş'])),
    ),
  ];
  await _golden('liste_etiket_sayfasi', secim);
  await _golden('liste_etiket_sayfasi_2x', [
    for (final s in secim) _sayfa(s, yazi: 2),
  ]);
  final gunlu = HaftalikTekrar(const [1, 3, 5], 2);
  await _golden('tekrar_sayfasi_2x', [
    _sayfa(TekrarSayfasi(secili: gunlu, gun: _bugun), yazi: 2),
    _sayfa(OzelTekrarSayfasi(tekrar: gunlu, gun: _bugun), yazi: 2),
  ]);
}
