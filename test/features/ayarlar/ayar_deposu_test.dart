import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  late Veritabani vt;
  late AyarDeposu depo;

  setUp(() {
    vt = bellekVeritabani();
    depo = AyarDeposu(vt);
  });
  tearDown(() => vt.close());

  List<Object> ozet(Tercihler t) => [
    for (final b in [t.sabahOzeti, t.aksamSorusu, t.haftalikBakis])
      '${b.acik} ${b.saat}',
    t.haftalikGun,
    for (final b in GunBolumu.values) '${t.bolumler.saati(b)}',
    t.adiGizle,
    t.tema,
  ];
  const varsayilan = <Object>[
    'true 08:30',
    'true 21:00',
    'true 19:00',
    DateTime.sunday,
    '09:00',
    '12:30',
    '19:00',
    '22:00',
    false,
    TemaSecimi.telefon,
  ];

  Future<void> hamYaz(String ad, String deger) => vt
      .into(vt.ayarlar)
      .insertOnConflictUpdate(AyarKaydi(ad: ad, deger: deger));

  test('yazılmamış ayarlar belgedeki varsayılanlardır', () async {
    expect(ozet(await depo.oku()), varsayilan);
    expect(ozet(const Tercihler()), varsayilan);
    expect(await depo.acik(Ayar.sabahOzeti), isTrue);
    expect(await depo.acik(Ayar.odaktaGoster), isFalse);
  });

  test('yazılan okunur', () async {
    await depo.yaz(Ayar.aksamSorusu, acik: false);
    await depo.yaz(Ayar.adiGizle, acik: true);
    await depo.saatYaz(SaatAyari.sabahOzeti, const GunSaati(7, 5));
    await depo.saatYaz(SaatAyari.gece, const GunSaati(23, 45));
    await depo.haftalikYaz(DateTime.friday, const GunSaati(18, 0));
    await depo.temaYaz(TemaSecimi.koyu);
    expect(ozet(await depo.oku()), [
      'true 07:05',
      'false 21:00',
      'true 18:00',
      DateTime.friday,
      '09:00',
      '12:30',
      '19:00',
      '23:45',
      true,
      TemaSecimi.koyu,
    ]);
  });

  test('ayar değişince akış yenilenir', () async {
    final temalar = depo.tercihler().map((t) => t.tema);
    final beklenen = expectLater(
      temalar,
      emitsInOrder([TemaSecimi.telefon, TemaSecimi.acik]),
    );
    await pumpEventQueue();
    await depo.temaYaz(TemaSecimi.acik);
    await beklenen;
  });

  test('tanınmayan değer varsayılana döner', () async {
    for (final (ad, deger) in [
      ('sabahOzetiSaati', '25:00'),
      ('aksamSorusuSaati', 'akşam'),
      ('haftalikBakisSaati', '7'),
      ('haftalikGun', '8'),
      ('geceSaati', ''),
      ('tema', 'mor'),
      ('sabahOzeti', 'belki'),
    ]) {
      await hamYaz(ad, deger);
    }
    expect(ozet(await depo.oku()), varsayilan);
  });
}
