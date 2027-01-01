import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:uuid/uuid.dart';

/// Hazır bir davet ve onu açan gizli.
typedef OrnekDavet = ({DavetGizlisi gizli, DavetIstegi istek});

/// [anahtar]ı taşıyan yeni bir davet; önizlemesinde [ad] ve [liste] yazar.
Future<OrnekDavet> ornekDavet(
  Uint8List anahtar, {
  String ad = 'Ayşe',
  String liste = 'Ev',
}) async {
  final gizli = await DavetGizlisi.yeni();
  final no = const Uuid().v4();
  final s = await gizli.sar(no, anahtar, (
    ad: ad,
    liste: liste,
    renk: 'cam',
    sayi: 3,
  ));
  return (
    gizli: gizli,
    istek: (
      no: no,
      kanitOzeti: gizli.kanitOzeti,
      sarili: s.sarili,
      onizleme: s.onizleme,
    ),
  );
}

/// Davetin kuralları. Sahte ve gerçek sunucuda aynı sonucu vermelidir; [gir]
/// her çağrıda başka bir kişidir.
Future<void> davetDenemesi(Future<Sunucu> Function(String kisi) gir) async {
  final [ben, o, baska] = [
    for (final k in ['ben', 'o', 'baska']) await gir(k),
  ];
  final anahtar = Sifreleme.yeniAnahtar();
  final iz = (await Sifreleme.kur(anahtar)).iz;
  final alan = const Uuid().v4();
  final ilk = await ornekDavet(anahtar);

  expect((await ben.ben()).ortaklar, isEmpty);
  final acilan = await ben.alanAc(alan, iz: iz, davet: ilk.istek);
  expect((acilan.id, acilan.son), (alan, 0));
  expect(acilan.iz, iz);
  final yine = await ben.alanAc(alan, iz: iz, davet: ilk.istek);
  expect(yine.nesil, acilan.nesil, reason: 'yinelenen istek aynı alandır');
  final ortak = (await ben.ben()).ortaklar.single;
  expect((ortak.alan.id, ortak.uye), (alan, 1));
  await expectLater(
    ben.alanAc(const Uuid().v4(), iz: iz, davet: ilk.istek),
    throwsA(isA<ZatenBirlikte>()),
  );

  // Yenilenen davet eskisini geçersiz kılar.
  final d = await ornekDavet(anahtar);
  await ben.davetYenile(alan, d.istek);
  final no = d.istek.no;
  final kanit = d.gizli.kanit;
  for (final (n, k) in [
    (ilk.istek.no, ilk.gizli.kanit),
    (no, ilk.gizli.kanit),
    (const Uuid().v4(), kanit),
  ]) {
    await expectLater(o.davetBak(n, kanit: k), throwsA(isA<DavetYok>()));
    await expectLater(o.davetKatil(n, kanit: k), throwsA(isA<DavetYok>()));
  }
  await expectLater(
    ben.davetBak(no, kanit: kanit),
    throwsA(isA<KendiDavetin>()),
  );
  await expectLater(
    ben.davetKatil(no, kanit: kanit),
    throwsA(isA<KendiDavetin>()),
  );

  // Bakmak daveti harcamaz.
  await o.davetBak(no, kanit: kanit);
  final bakilan = await o.davetBak(no, kanit: kanit);
  final acik = await d.gizli.coz(
    no,
    sarili: bakilan.sarili,
    onizleme: bakilan.onizleme,
  );
  expect(acik.anahtar, anahtar);
  expect(acik.onizleme.liste, 'Ev');
  expect(bakilan.bitis.isUtc, isTrue);

  final katilinan = await o.davetKatil(no, kanit: kanit);
  expect((katilinan.id, katilinan.nesil), (alan, acilan.nesil));
  expect((await o.davetKatil(no, kanit: kanit)).id, alan);
  expect((await ben.ben()).ortaklar.single.uye, 2);
  await expectLater(
    baska.davetKatil(no, kanit: kanit),
    throwsA(isA<DavetYok>()),
  );
  await expectLater(ben.davetIptal(alan), throwsA(isA<Katildi>()));
  await expectLater(
    ben.davetYenile(alan, (await ornekDavet(anahtar)).istek),
    throwsA(isA<Katildi>()),
  );

  // Birinin yazdığını öbürü okur, üçüncü kişi için alan yoktur.
  final deger = SunucuDegeri(
    kayit: Uint8List(16)..[0] = 1,
    etiket: Uint8List(16)..[0] = 2,
    zaman: 5,
    veri: Uint8List(30),
  );
  Future<Yazma> yaz(Sunucu s) => s.yaz(
    alan,
    nesil: acilan.nesil,
    iz: iz,
    sonra: 0,
    canlandir: const [],
    degerler: [deger],
  );
  await yaz(ben);
  final okunan = await o.oku(alan, nesil: acilan.nesil, sonra: 0);
  expect(okunan.degerler.single.veri, deger.veri);
  await expectLater(yaz(baska), throwsA(isA<Yok>()));
  await expectLater(
    baska.davetYenile(alan, (await ornekDavet(anahtar)).istek),
    throwsA(isA<Yok>()),
  );
  await expectLater(
    o.sifirla(alan, nesil: acilan.nesil),
    throwsA(isA<GecersizIstek>()),
  );

  // Başkası silemez; biri bırakınca ikisi için de biter.
  await baska.alanSil(alan);
  expect((await ben.ben()).ortaklar, hasLength(1));
  await o.alanSil(alan);
  await o.alanSil(alan);
  expect((await ben.ben()).ortaklar, isEmpty);
  await expectLater(yaz(ben), throwsA(isA<Yok>()));
  final kisisel = (await ben.ben()).alan.id;
  await expectLater(ben.alanSil(kisisel), throwsA(isA<GecersizIstek>()));

  // İptal alanı da kaldırır; hesap silinince ortak alan kalmaz.
  final son = await ornekDavet(anahtar);
  final alan2 = const Uuid().v4();
  await ben.alanAc(alan2, iz: iz, davet: son.istek);
  await ben.davetIptal(alan2);
  await ben.davetIptal(alan2);
  expect((await ben.ben()).ortaklar, isEmpty);
  final alan3 = const Uuid().v4();
  final ucuncu = await ornekDavet(anahtar);
  await ben.alanAc(alan3, iz: iz, davet: ucuncu.istek);
  await o.davetKatil(ucuncu.istek.no, kanit: ucuncu.gizli.kanit);
  await ben.hesapSil();
  expect((await o.ben()).ortaklar, isEmpty);
}
