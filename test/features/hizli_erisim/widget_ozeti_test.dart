import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/hizli_erisim/domain/widget_ozeti.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  final an = DateTime(2026, 12, 24, 15, 1);

  Gorev gorev(
    String ad, {
    Gun? tarih = bugun,
    GunSaati? saat,
    Oncelik oncelik = Oncelik.yok,
    bool kurulu = false,
  }) => Gorev(
    kimlik: ad,
    ad: ad,
    tarih: tarih,
    saat: saat,
    oncelik: oncelik,
    hatirlatmalar: kurulu ? const {0, 1, 2} : const {},
  );

  List<WidgetKaresi> kareler(List<Gorev> g, [DateTime? simdi]) =>
      widgetOzeti(g, simdi ?? an, adiGizle: false, ses: false).kareler;

  /// "15:00 ara", gecikende "!Dün fatura".
  List<String> satirlar(WidgetKaresi k) => [
    for (final i in k.isler) '${i.geciken ? '!' : ''}${i.zaman} ${i.ad}'.trim(),
  ];

  final tuval = [
    gorev('Market alışverişi', saat: const GunSaati(18, 30)),
    gorev('Ayşe’yi ara', saat: const GunSaati(15, 0), kurulu: true),
    gorev('Elektrik faturasını öde', tarih: bugun.ekle(-1)),
    gorev('Rapor gönder', oncelik: Oncelik.yuksek),
    gorev('Çiçekleri sula'),
  ];

  test('tuvaldeki widget: sıra ve zamanlar Bugün ekranıyla aynı', () {
    final ilk = kareler(tuval).first;
    expect(satirlar(ilk), [
      '15:00 Ayşe’yi ara',
      '!Dün Elektrik faturasını öde',
      '18:30 Market alışverişi',
    ]);
    expect(ilk.alt, '5 iş, 1 geciken');
    expect(ilk.kisaAlt, '1 geciken');
    expect(ilk.isler.first.kimlik, 'Ayşe’yi ara');
  });

  test('geciken yoksa yalnız sayı; saatsiz işte zaman yazmaz', () {
    final k = kareler([gorev('b'), gorev('a', oncelik: Oncelik.orta)]).first;
    expect(satirlar(k), ['a', 'b']);
    expect((k.alt, k.kisaAlt), ('2 iş', '2 iş'));
  });

  test('bugüne iş yoksa kare boştur', () {
    for (final g in [
      <Gorev>[],
      [gorev('tarihsiz', tarih: null)],
    ]) {
      final k = kareler(g).single;
      expect((k.alt, k.kisaAlt), ('', ''));
      expect(k.isler, isEmpty);
    }
  });

  test('saat gelince, bir saat geçince ve gün dönünce değişir', () {
    final k = kareler([
      gorev('erken', saat: const GunSaati(16, 0), kurulu: true),
      gorev('eski', tarih: bugun.ekle(-1)),
      gorev('yarın', tarih: bugun.ekle(1), saat: const GunSaati(9, 0)),
    ]);
    expect(
      [
        for (final x in k.take(5))
          '${x.an.day} ${x.an.hour}: ${satirlar(x).join(', ')}',
      ],
      [
        // İlk kare günün başından geçerlidir ki aynı içerik aynı yazılsın.
        '24 0: !Dün eski, 16:00 erken',
        '24 16: 16:00 erken, !Dün eski',
        '24 17: !Dün eski, !16:00 erken',
        '25 0: !23 Ara eski, !Dün erken, 09:00 yarın',
        '25 10: !23 Ara eski, !Dün erken, !09:00 yarın',
      ],
    );
  });

  test('aynı görünen kare yinelenmez, süre 14 gündür', () {
    final ozet = widgetOzeti([gorev('a')], an, adiGizle: false, ses: false);
    // Bugün saatsiz, sonra "Dün", sonra hep "24 Ara".
    expect(
      [for (final k in ozet.kareler) satirlar(k).single],
      ['a', '!Dün a', '!24 Ara a'],
    );
    expect(ozet.bitis, DateTime(2027, 1, 7));
  });

  test('tekrarlayan işin sonraki zamanı da hatırlatır', () {
    final g = Gorev(
      kimlik: 'ilaç',
      ad: 'ilaç',
      tarih: bugun.ekle(-1),
      saat: const GunSaati(16, 0),
      seri: Seri(
        kimlik: 's',
        tekrar: const GunlukTekrar(),
        tarih: bugun.ekle(-1),
        saat: const GunSaati(16, 0),
      ),
      sonrakiHatirlatmalar: {
        DateTime(2026, 12, 24, 16): const {0, 1, 2},
      },
    );
    final k = kareler([g, gorev('b', tarih: bugun.ekle(-2))]);
    expect(satirlar(k[0]), ['!22 Ara b', '!Dün ilaç']);
    expect(k[1].an, DateTime(2026, 12, 24, 16));
    expect(satirlar(k[1]), ['16:00 ilaç', '!22 Ara b']);
    expect(k[1].alt, '2 iş, 1 geciken');
    expect(k[2].an, DateTime(2026, 12, 24, 17));
  });

  test('adın satır sonları boşluk olur', () {
    expect(satirlar(kareler([gorev('bir\niki')]).first), ['bir iki']);
  });

  test('çok işte kare sayısı sınırlı kalır, kalan süre boş bırakılmaz', () {
    final cok = [
      for (var i = 0; i < 300; i++)
        gorev(
          'iş $i',
          tarih: bugun.ekle(i % 14),
          saat: GunSaati(i % 24, (i * 7) % 60),
          kurulu: true,
        ),
    ];
    final saat = Stopwatch()..start();
    final ozet = widgetOzeti(cok, an, adiGizle: false, ses: false);
    expect(ozet.kareler.length, enCokKare);
    // Son kareden sonra eskiyecek bilgi gösterilmez.
    expect(ozet.bitis.isAfter(ozet.kareler.last.an), isTrue);
    expect(ozet.bitis.isBefore(DateTime(2027, 1, 7)), isTrue);
    expect(saat.elapsedMilliseconds, lessThan(1000));
  });

  test('telefona giden metin', () {
    final ozet = widgetOzeti(
      [gorev('a', saat: const GunSaati(9, 0))],
      an,
      adiGizle: true,
      ses: true,
    );
    final json = ozet.json;
    expect(json, {
      'surum': 1,
      'gizli': true,
      'ses': true,
      'bitis': DateTime(2027, 1, 7).millisecondsSinceEpoch,
      'kareler': hasLength(3),
    });
    expect((json['kareler']! as List).first, {
      'an': DateTime(2026, 12, 24).millisecondsSinceEpoch,
      'alt': '1 iş, 1 geciken',
      'kisaAlt': '1 geciken',
      'isler': [
        {'kimlik': 'a', 'ad': 'a', 'zaman': '09:00', 'geciken': true},
      ],
    });
  });
}
