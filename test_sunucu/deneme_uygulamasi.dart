import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/hazirlik.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/data/kasa.dart';
import 'package:mim/features/hesap/data/kimlik.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

/// Emülatör ve simülatörde elle deneme: Mim'in kendisi, yalnız Google penceresi
/// ve Drive sahte. Sunucusu `tool/deneme-sunucusu.sh`. Yayına girmez.
///
/// `flutter run -t test_sunucu/deneme_uygulamasi.dart`; Android'de önce
/// `adb reverse tcp:5480 tcp:5480`. `--dart-define=MIM_DENEME_GOREV=1000` boş
/// telefona o kadar görev yazar; `MIM_DENEME_KIM` başka bir kişiyle girer.
///
/// Kapalıyken uyanan Mim bu dosyayı değil kendi sağlayıcılarını kullanır; onu
/// denemek için `tool/deneme-bildirimi.py` başındaki ayarla derlenir.
const _sunucu = String.fromEnvironment(
  'MIM_DENEME_SUNUCU',
  defaultValue: 'http://localhost:5480',
);
const _gorev = int.fromEnvironment('MIM_DENEME_GOREV');
const _kim = String.fromEnvironment('MIM_DENEME_KIM', defaultValue: 'deneme');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final adres = Uri.parse(_sunucu);
  final kap = ProviderContainer(
    overrides: [
      // Davet bağlantısının adresi.
      hesapAyariSaglayici.overrideWithValue((
        sunucu: adres,
        google: (sunucu: 'deneme', iphone: null),
      )),
      hesapSaglayici.overrideWith(
        (ref) => Hesap(
          ref.watch(veritabaniSaglayici),
          kasa: const TelefonKasasi(),
          kimlik: _DenemeKimligi(adres),
          baglan: (jeton) => HttpSunucu(adres, jeton: jeton),
          drive: (_, {required sor}) => _DenemeDolabi(adres),
          // Platform bundan anlaşılır.
          icloud: Platform.isIOS ? _DenemeDolabi(adres) : null,
          telefonAdi: telefonAdi,
          simdi: ref.watch(saatSaglayici),
          silindi: () => telefonuTazele(ref),
          kur: () => ref.read(telefonEsitleyiciSaglayici).esitle(),
          adres: const _DenemeAdresi(),
          okununca: () => ref.read(gorevDeposuSaglayici).bekleyenleriAl(),
        ),
      ),
    ],
  );
  await _doldur(kap);
  _olc(kap);
  await tercihleriBekle(kap);
  runApp(
    UncontrolledProviderScope(container: kap, child: const MimUygulamasi()),
  );
}

Future<void> _doldur(ProviderContainer kap) async {
  final vt = kap.read(veritabaniSaglayici);
  if (_gorev == 0 || await vt.gorevler.count().getSingle() > 0) return;
  final depo = kap.read(gorevDeposuSaglayici);
  for (var i = 1; i <= _gorev; i++) {
    await depo.ekle(Cozum(ad: 'Deneme işi $i'));
  }
}

/// Eşitlemenin süresini ve o sırada geciken kareleri günlüğe yazar.
void _olc(ProviderContainer kap) {
  final sayac = Stopwatch();
  final kareler = <int>[];
  SchedulerBinding.instance.addTimingsCallback((liste) {
    kareler.addAll([for (final k in liste) k.totalSpan.inMilliseconds]);
  });
  kap.listen(hesapBilgisiSaglayici, (_, yeni) async {
    final hal = switch (yeni.value) {
      Girilmis(:final hal) => hal,
      _ => null,
    };
    if (hal is Gidiyor || hal is Geliyor) {
      if (!sayac.isRunning) {
        kareler.clear();
        sayac
          ..reset()
          ..start();
      }
    } else if (sayac.isRunning) {
      sayac.stop();
      final sure = sayac.elapsedMilliseconds;
      // Kare süreleri yayında saniyede bir gelir.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      kareler.sort();
      final uzun = kareler.where((k) => k > 100).length;
      debugPrint(
        'DENEME ${hal.runtimeType} $sure ms, '
        '${kareler.length} kare, en uzunu ${kareler.lastOrNull} ms, '
        '100 ms üstü $uzun',
      );
    }
  });
}

Future<String> _iste(String yontem, Uri adres, [String? govde]) async {
  final istemci = HttpClient();
  try {
    final istek = await istemci.openUrl(yontem, adres);
    if (govde != null) istek.write(govde);
    final yanit = await istek.close();
    return await utf8.decodeStream(yanit);
  } finally {
    istemci.close();
  }
}

/// Firebase yerine: iletileri `tool/deneme-bildirimi.py` taşır.
class _DenemeAdresi implements BildirimAdresi {
  const new();

  @override
  Future<String?> al() async => 'deneme-$_kim-${Platform.operatingSystem}';

  @override
  Future<void> birak() async {}
}

class _DenemeKimligi implements Kimlik {
  const new(this._adres);

  final Uri _adres;

  @override
  Future<GoogleGirisi?> google(String sayi) async {
    try {
      final belge = await _iste(
        'GET',
        _adres.replace(
          path: '/deneme/belge',
          queryParameters: {'kim': _kim, 'sayi': sayi},
        ),
      );
      return GoogleGirisi(belge: belge, hesap: _kim);
    } on IOException {
      throw const KimlikHatasi();
    }
  }

  @override
  Future<String?> apple(String sayi) async => (await google(sayi))?.belge;

  @override
  Future<String?> driveJetonu(String hesap, {required bool sor}) async =>
      'deneme';

  @override
  Future<void> driveJetonuBirak(String jeton) async {}

  @override
  Future<void> googledanCik() async {}
}

class _DenemeDolabi implements Dolap {
  const new(this._adres);

  final Uri _adres;

  Uri _yol([String? ad]) => _adres.replace(
    path: '/deneme/dolap',
    queryParameters: ad == null ? null : {'ad': '$_kim/$ad'},
  );

  Future<String> _yap(String yontem, Uri adres, [String? govde]) async {
    try {
      return await _iste(yontem, adres, govde);
    } on IOException {
      throw const AnahtarYerineUlasilamadi();
    }
  }

  Future<List<Map<String, Object?>>> _hepsi() async =>
      (jsonDecode(await _yap('GET', _yol())) as List)
          .cast<Map<String, Object?>>()
          .where((d) => (d['ad']! as String).startsWith('$_kim/'))
          .map((d) => {...d, 'ad': (d['ad']! as String).split('/').last})
          .toList();

  @override
  Future<List<DolapDosyasi>> listele() async => [
    for (final d in await _hepsi())
      (
        kimlik: d['ad']! as String,
        ad: d['ad']! as String,
        olusma: DateTime.fromMillisecondsSinceEpoch(d['olusma']! as int),
      ),
  ];

  @override
  Future<List<int>?> oku(DolapDosyasi dosya) async => [
    for (final d in await _hepsi())
      if (d['ad'] == dosya.ad) base64Decode(d['icerik']! as String),
  ].firstOrNull;

  @override
  Future<void> koy(String ad, List<int> icerik) =>
      _yap('POST', _yol(ad), base64Encode(icerik));

  @override
  Future<void> sil(DolapDosyasi dosya) => _yap('DELETE', _yol(dosya.ad));
}
