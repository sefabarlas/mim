@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/features/hesap/presentation/hesap_ekrani.dart';
import 'package:mim/features/hesap/presentation/hesap_sayfalari.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';
import 'package:mim/features/yedek/presentation/yedek_uyarisi.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../yardimci/sahte_ekran_hesabi.dart';
import '../yardimci/sahte_telefon.dart';
import '../yardimci/uygulama.dart';

// 24 Aralık 2026 Perşembe, 15:05.
final _simdi = DateTime(2026, 12, 24, 15, 5);
const _bugun = Gun(2026, 12, 24);

class _SurenGiris extends HesapIsiDenetimi {
  new(this._neyle);

  final Saglayici _neyle;

  @override
  Saglayici get giren => _neyle;

  @override
  HesapIsi build() => HesapIsi.suruyor;
}

Widget _ekran(
  Widget ekran,
  HesapBilgisi bilgi,
  ThemeData tema,
  double yazi, {
  Saglayici? giren,
}) => ProviderScope(
  overrides: [
    if (giren != null) hesapIsiSaglayici.overrideWith(() => _SurenGiris(giren)),
    saatSaglayici.overrideWithValue(() => _simdi),
    veritabaniSaglayici.overrideWithValue(bellekVeritabani()),
    hesapSaglayici.overrideWithValue(SahteEkranHesabi(bilgi)),
    hesapBilgisiSaglayici.overrideWithValue(AsyncData(bilgi)),
    bugunSaglayici.overrideWithValue(AsyncData(bugunListesi(const [], _simdi))),
    gelenKutusuSaglayici.overrideWithValue(const AsyncData([])),
    gunOzetiSaglayici.overrideWithValue(
      const AsyncData((ilk: true, biten: 0, yarin: 0)),
    ),
    uyariSaglayici.overrideWithValue(null),
    yedekUyarisiSaglayici.overrideWithValue(false),
    mikrofonVarSaglayici.overrideWithValue(true),
    copSaglayici.overrideWithValue(const AsyncData([])),
    yedekDurumuSaglayici.overrideWithValue(
      AsyncData(
        YedekDurumu(
          gunluk: true,
          secilir: true,
          klasor: 'x',
          klasorAdi: 'Documents/Mim',
          son: DateTime(2026, 12, 24, 3, 10),
        ),
      ),
    ),
    ...telefonla(SahteTelefon()),
  ],
  child: Theme(
    data: tema,
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        padding: const EdgeInsets.only(top: 44),
        textScaler: TextScaler.linear(yazi),
        disableAnimations: giren != null,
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
  HesapBilgisi bilgi = const Girilmemis(),
  double yazi = 1,
  bool iphone = false,
  Saglayici? giren,
}) => goldenTest(
  dosya,
  fileName: dosya,
  constraints: const BoxConstraints(maxWidth: 780, maxHeight: 844),
  pumpBeforeTest: (tester) async {
    await onlyPumpAndSettle(tester);
    debugDefaultTargetPlatformOverride = null;
  },
  builder: () {
    if (iphone) debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final tema in [MimTema.acik(), MimTema.koyu()])
          _ekran(ekran, bilgi, tema, yazi, giren: giren),
      ],
    );
  },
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
        Theme(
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
    ],
  ),
);

Future<void> main() async {
  for (final (yazi, ek) in const [(1.0, ''), (2.0, '_2x')]) {
    await _golden('hesap_giris$ek', const GirisEkrani(), yazi: yazi);
    await _golden(
      'hesap_giris_iphone$ek',
      const GirisEkrani(),
      yazi: yazi,
      iphone: true,
    );
    await _golden(
      'hesap_giris_suruyor$ek',
      const GirisEkrani(),
      yazi: yazi,
      iphone: true,
      giren: Saglayici.apple,
    );
    await _golden(
      'hesap_giris_izin$ek',
      const GirisEkrani(sorun: GirisSorunu.izinYok),
      yazi: yazi,
    );
    await _golden(
      'hesap$ek',
      const HesapEkrani(),
      bilgi: ornekGirilmis(),
      yazi: yazi,
    );
    await _golden(
      'hesap_acilmadi$ek',
      const HesapEkrani(),
      bilgi: ornekGirilmis(hal: const Acilamadi(), bekleyen: 40),
      yazi: yazi,
    );
    await _golden(
      'hesap_bugun_geliyor$ek',
      AnaKabuk(secili: 0, onSec: (_) {}, child: const BugunEkrani()),
      bilgi: ornekGirilmis(hal: const Geliyor(0.35)),
      yazi: yazi,
    );
    final sayfalar = [
      birlesmeOnayi(23),
      telefonCikarOnayi('iPhone'),
      cikisSorusu(0),
      cikisSorusu(3),
      hesapSilOnayi(),
      sifirlaOnayi(),
      yuklemeOnayi(
        (
          tur: YedekTuru.gunluk,
          an: DateTime(2026, 12, 23, 3, 10).toUtc(),
          surum: '0.7.0',
          gorev: 40,
          liste: 3,
          etiket: 4,
        ),
        bugun: _bugun,
        hesapta: true,
      ),
    ];
    await _sayfaGolden('hesap_sayfalari$ek', sayfalar, yazi: yazi);
  }
  await _golden('hesap_ayarlar', const AyarlarEkrani(), bilgi: ornekGirilmis());
  await _golden(
    'hesap_cikarildi',
    const HesapEkrani(),
    bilgi: ornekGirilmis(hal: const Cikarildi()),
  );
  await _golden(
    'hesap_gidiyor',
    const HesapEkrani(),
    bilgi: ornekGirilmis(hal: const Gidiyor(120, 340)),
  );
  await _golden(
    'hesap_bekliyor',
    const HesapEkrani(),
    bilgi: ornekGirilmis(
      hal: const Bekliyor(3, internetYok: true),
      bekleyen: 3,
    ),
  );
  await _golden(
    'hesap_iphone',
    const HesapEkrani(),
    bilgi: ornekGirilmis(
      girisler: const {Saglayici.apple},
      telefonlar: [
        (
          cihaz: 'c2',
          ad: 'iPhone',
          platform: 'ios',
          sonEsitleme: _simdi,
          bu: true,
        ),
      ],
    ),
  );
  await _golden(
    'hesap_bugun_ilk',
    AnaKabuk(secili: 0, onSec: (_) {}, child: const BugunEkrani()),
  );
}
