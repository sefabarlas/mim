@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_ekrani.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/birlikte/presentation/birlikte_sayfalari.dart';
import 'package:mim/features/birlikte/presentation/davet_ekrani.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/gorev/presentation/kim_sayfasi.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/features/hesap/presentation/hesap_sayfalari.dart';
import 'package:mim/features/listeler/presentation/liste_ekrani.dart';
import 'package:mim/features/listeler/presentation/listeler_ekrani.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yedek/presentation/yedek_uyarisi.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../yardimci/sahte_birlikte.dart';
import '../yardimci/sahte_ekran_hesabi.dart';
import '../yardimci/sahte_telefon.dart';
import '../yardimci/uygulama.dart';

// 24 Aralık 2026 Perşembe, 15:05.
final _simdi = DateTime(2026, 12, 24, 15, 5);
const _bugun = Gun(2026, 12, 24);

const _ev = Liste(kimlik: 'ev', ad: 'Ev', renk: Renk.cam, ortak: true);
const _is = Liste(kimlik: 'is', ad: 'İş', renk: Renk.gok);
const _tatil = Liste(kimlik: 't', ad: 'Tatil', renk: Renk.bal, ortak: true);
const ListeOzeti _evOzeti = (liste: _ev, acik: 6);
const ListeOzeti _isOzeti = (liste: _is, acik: 4);
const ListeOzeti _tatilOzeti = (liste: _tatil, acik: 2);

const _gorevler = [
  Gorev(
    kimlik: '1',
    ad: 'Market alışverişi',
    tarih: _bugun,
    saat: GunSaati(18, 30),
    liste: _ev,
  ),
  Gorev(kimlik: '2', ad: 'Elektrik faturasını öde', tarih: _bugun, liste: _ev),
  Gorev(kimlik: '3', ad: 'Rapor gönder', tarih: _bugun, liste: _is),
];

/// Ortak listede kimin yapacağı belli olan ve olmayan işler.
const _kimler = [
  Gorev(
    kimlik: 'k1',
    ad: 'Eczaneden ilacı al',
    tarih: _bugun,
    saat: GunSaati(18, 0),
    liste: _ev,
    kimde: Kimde.ondaUlasmadi,
  ),
  Gorev(
    kimlik: 'k2',
    ad: 'Market alışverişi',
    tarih: _bugun,
    saat: GunSaati(18, 30),
    liste: _ev,
    kimde: Kimde.sende,
  ),
  Gorev(
    kimlik: 'k3',
    ad: 'Kirayı yatır',
    tarih: Gun(2027, 1, 1),
    liste: _ev,
    kimde: Kimde.ondaAldi,
  ),
  Gorev(
    kimlik: 'k4',
    ad: 'Su filtresini değiştir',
    tarih: Gun(2027, 1, 15),
    liste: _ev,
    kimde: Kimde.onda,
  ),
  Gorev(kimlik: 'k5', ad: 'Salonun ampulünü değiştir', liste: _ev),
  Gorev(
    kimlik: 'k6',
    ad: 'Eczaneden ilacı al',
    tarih: _bugun,
    saat: GunSaati(18, 0),
    liste: _ev,
    kimde: Kimde.sendeVerildi,
  ),
];

const _ayse = Birlikte('Ayşe', yeni: false, davetEden: true, adim: 'Sefa');

Widget _ekran(
  Widget ekran,
  BirlikteBilgisi bilgi,
  ThemeData tema,
  double yazi,
) => ProviderScope(
  overrides: [
    saatSaglayici.overrideWithValue(() => _simdi),
    veritabaniSaglayici.overrideWithValue(bellekVeritabani()),
    hesapSaglayici.overrideWithValue(SahteEkranHesabi(ornekGirilmis())),
    hesapBilgisiSaglayici.overrideWithValue(AsyncData(ornekGirilmis())),
    birlikteSaglayici.overrideWithValue(SahteBirlikte(bilgi)),
    birlikteBilgisiSaglayici.overrideWithValue(AsyncData(bilgi)),
    bugunSaglayici.overrideWithValue(
      AsyncData(bugunListesi(_gorevler, _simdi)),
    ),
    gelenKutusuSaglayici.overrideWithValue(const AsyncData([])),
    gunOzetiSaglayici.overrideWithValue(
      const AsyncData((ilk: false, biten: 0, yarin: 0)),
    ),
    listelerSaglayici.overrideWithValue(
      const AsyncData([_evOzeti, _isOzeti, _tatilOzeti]),
    ),
    etiketlerSaglayici.overrideWithValue(const AsyncData([])),
    listeSaglayici('ev').overrideWithValue(const AsyncData(_evOzeti)),
    listeGorevleriSaglayici('ev').overrideWithValue(
      AsyncData([
        for (final g in _gorevler)
          if (g.liste == _ev) g,
      ]),
    ),
    listeGorevleriSaglayici('kim')
        .overrideWithValue(AsyncData(_kimler.sublist(0, 5))),
    listeSaglayici('kim').overrideWithValue(
      const AsyncData((
        liste: Liste(kimlik: 'kim', ad: 'Ev', renk: Renk.cam, ortak: true),
        acik: 5,
      )),
    ),
    for (final g in _kimler)
      gorevSaglayici(g.kimlik).overrideWithValue(AsyncData(g)),
    uyariSaglayici.overrideWithValue(null),
    yedekUyarisiSaglayici.overrideWithValue(false),
    mikrofonVarSaglayici.overrideWithValue(true),
    ...telefonla(SahteTelefon()),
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
  Widget ekran, {
  BirlikteBilgisi bilgi = _ayse,
  double yazi = 1,
}) => goldenTest(
  dosya,
  fileName: dosya,
  constraints: const BoxConstraints(maxWidth: 780, maxHeight: 844),
  builder: () => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final tema in [MimTema.acik(), MimTema.koyu()])
        _ekran(ekran, bilgi, tema, yazi),
    ],
  ),
);

Future<void> _sayfaGolden(
  String dosya,
  List<Widget> sayfalar, {
  double yazi = 1,
}) => goldenTest(
  dosya,
  fileName: dosya,
  constraints: const BoxConstraints(maxWidth: 780),
  builder: () => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final tema in [MimTema.acik(), MimTema.koyu()])
        ProviderScope(
          child: Theme(
            data: tema,
            child: Builder(
              builder: (context) => MediaQuery.withClampedTextScaling(
                minScaleFactor: yazi,
                child: Material(
                  color: context.mimRenkler.zemin,
                  child: SizedBox(
                    width: MimBoyut.ekranGenislik,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final s in sayfalar)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 780),
                            child: Material(
                              color: context.mimRenkler.zeminYukseltilmis,
                              child: s,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  ),
);

Future<void> main() async {
  final bekliyor = DavetBekliyor(DateTime(2026, 12, 25, 14, 20), adim: 'Sefa');
  const yeni = Birlikte('Ayşe', yeni: true, davetEden: true, adim: 'Sefa');
  const katildi = Birlikte('Sefa', yeni: true, adim: 'Ayşe');
  Widget sekme(int secili, Widget ekran) =>
      AnaKabuk(secili: secili, onSec: (_) {}, child: ekran);
  for (final (yazi, ek) in const [(1.0, ''), (2.0, '_2x')]) {
    await _golden(
      'birlikte_giris$ek',
      const GirisEkrani(
        baslik: birlikteGirisBasligi,
        metinler: birlikteGirisMetinleri,
      ),
      yazi: yazi,
    );
    await _golden(
      'birlikte_davet_et$ek',
      const DavetEtEkrani(liste: _isOzeti, adim: null),
      bilgi: const Yalniz(),
      yazi: yazi,
    );
    await _golden(
      'birlikte_davet_bekliyor$ek',
      DavetBekliyorEkrani(bitis: bekliyor.bitis, liste: 'Ev'),
      bilgi: bekliyor,
      yazi: yazi,
    );
    await _golden(
      'birlikte_katil$ek',
      KatilEkrani(
        onizleme: (ad: 'Sefa', liste: 'Ev', renk: 'cam', sayi: 6),
        adim: 'Ayşe',
        onKatil: (_) {},
      ),
      bilgi: const Yalniz(),
      yazi: yazi,
    );
    await _golden(
      'birlikte_kisi$ek',
      const KisiEkrani(
        ad: 'Ayşe',
        adim: 'Sefa',
        listeler: [_evOzeti, _tatilOzeti],
      ),
      yazi: yazi,
    );
    await _golden(
      'birlikte_bugun$ek',
      sekme(0, const BugunEkrani()),
      bilgi: yeni,
      yazi: yazi,
    );
    await _golden(
      'birlikte_listeler$ek',
      sekme(3, const ListelerEkrani()),
      yazi: yazi,
    );
    await _golden(
      'birlikte_liste$ek',
      const ListeEkrani(kimlik: 'ev'),
      bilgi: katildi,
      yazi: yazi,
    );
    await _golden('kim_liste$ek', const ListeEkrani(kimlik: 'kim'), yazi: yazi);
    await _golden(
      'kim_verilen$ek',
      const GorevEkrani(kimlik: 'k1'),
      yazi: yazi,
    );
    await _golden('kim_sana$ek', const GorevEkrani(kimlik: 'k6'), yazi: yazi);
    await _sayfaGolden('kim_sayfasi$ek', [
      for (final k in [null, ...Kisi.values]) KimSayfasi(ad: 'Ayşe', secili: k),
    ], yazi: yazi);
    await _sayfaGolden('birlikte_sayfalari$ek', [
      paylasSayfasi(_isOzeti, kisi: 'Ayşe', paylas: () async {}),
      cikarSayfasi(_evOzeti, cikar: () async => null),
      ortakSilSayfasi(
        _evOzeti,
        katilan: true,
        davetBekliyor: false,
        sil: () async {},
        cikar: () async => null,
      ),
      birakSayfasi(2, birak: () async {}),
      hesapSilOnayi(birlikte: true),
    ], yazi: yazi);
  }
  await _golden(
    'birlikte_davet_doldu',
    DavetBekliyorEkrani(bitis: DateTime(2026, 12, 24, 14, 20), liste: 'Ev'),
    bilgi: bekliyor,
  );
  await _golden(
    'birlikte_davet_hata',
    const DavetEtEkrani(
      liste: _isOzeti,
      adim: 'Sefa',
      sorun: 'İnternet yok. Bağlanınca yeniden dene.',
    ),
    bilgi: const Yalniz(adim: 'Sefa'),
  );
  await _golden(
    'birlikte_kisi_bos',
    const KisiEkrani(ad: 'Ayşe', adim: 'Sefa', listeler: []),
  );
  await _golden(
    'birlikte_acilamadi',
    const KisiEkrani.acilamadi(),
    bilgi: const Acilamiyor(),
  );
}
