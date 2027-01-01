import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:uuid/uuid.dart';

import '../../yardimci/davet_denemesi.dart';
import '../../yardimci/sahte_sunucu.dart';

void main() {
  late DateTime simdi;
  late SahteSunucu s;
  setUp(() {
    simdi = DateTime.utc(2027, 1, 2, 9);
    s = SahteSunucu(() => simdi);
  });

  Future<SahteBaglanti> gir(String kisi) async {
    final kapi = s.baglan();
    final o = await kapi.gir(
      Saglayici.google,
      belge: kisi,
      sayi: await kapi.girisBasla(),
      platform: 'ios',
    );
    return s.baglan(o.jeton);
  }

  test('davetin kuralları gerçek sunucudakiyle aynıdır', () async {
    await davetDenemesi(gir);
  });

  test('24 saat sonra geçmez; katılmış kişi yine aynı yanıtı alır', () async {
    final (ben, o) = (await gir('ben'), await gir('o'));
    final anahtar = Sifreleme.yeniAnahtar();
    final iz = (await Sifreleme.kur(anahtar)).iz;
    final d = await ornekDavet(anahtar);
    final kanit = d.gizli.kanit;
    final alan = const Uuid().v4();
    await ben.alanAc(alan, iz: iz, davet: d.istek);
    simdi = simdi.add(const Duration(hours: 24));
    s.bakim();
    await expectLater(
      o.davetBak(d.istek.no, kanit: kanit),
      throwsA(isA<DavetYok>()),
    );
    await expectLater(
      o.davetKatil(d.istek.no, kanit: kanit),
      throwsA(isA<DavetYok>()),
    );
    final yeni = await ornekDavet(anahtar);
    await ben.davetYenile(alan, yeni.istek);
    await o.davetKatil(yeni.istek.no, kanit: yeni.gizli.kanit);
    simdi = simdi.add(const Duration(days: 2));
    final yine = await o.davetKatil(yeni.istek.no, kanit: yeni.gizli.kanit);
    expect(yine.id, alan);
  });

  test('katılma yanıtı kaybolursa yinelenince tamamlanır', () async {
    final (ben, o) = (await gir('ben'), await gir('o'));
    final anahtar = Sifreleme.yeniAnahtar();
    final d = await ornekDavet(anahtar);
    final alan = const Uuid().v4();
    await ben.alanAc(
      alan,
      iz: (await Sifreleme.kur(anahtar)).iz,
      davet: d.istek,
    );
    o.kaybolacakYanit = 1;
    final kanit = d.gizli.kanit;
    await expectLater(
      o.davetKatil(d.istek.no, kanit: kanit),
      throwsA(isA<Ulasilamadi>()),
    );
    expect((await ben.ben()).ortaklar.single.uye, 2);
    expect((await o.davetKatil(d.istek.no, kanit: kanit)).id, alan);
  });

  test('ortak listesi olan kişinin eski Mim’i eşitlenmez', () async {
    final ben = await gir('ben');
    final k = (await ben.ben()).alan;
    ben.surum = 1;
    await ben.oku(k.id, nesil: k.nesil, sonra: 0);
    final anahtar = Sifreleme.yeniAnahtar();
    await ben.alanAc(
      const Uuid().v4(),
      iz: (await Sifreleme.kur(anahtar)).iz,
      davet: (await ornekDavet(anahtar)).istek,
    );
    await expectLater(
      ben.oku(k.id, nesil: k.nesil, sonra: 0),
      throwsA(isA<Guncelle>()),
    );
    ben.surum = 2;
    await ben.oku(k.id, nesil: k.nesil, sonra: 0);
  });
}
