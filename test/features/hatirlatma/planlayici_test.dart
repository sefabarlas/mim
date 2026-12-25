import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 15:05.
  final simdi = DateTime(2026, 12, 24, 15, 5);
  const dakika = Duration(minutes: 1);

  Hatirlatilacak is_(String kimlik, Duration sonra) =>
      (kimlik: kimlik, ad: 'iş $kimlik', an: simdi.add(sonra));

  /// Şu andan başlayarak birer dakika arayla [sayi] iş.
  List<Hatirlatilacak> isler(int sayi) => [
    for (var i = 1; i <= sayi; i++) is_('$i', dakika * i),
  ];

  HatirlatmaPlani plan(Iterable<Hatirlatilacak> isler, {int kapasite = 390}) =>
      planla(isler, simdi: simdi, kapasite: kapasite);

  List<(String, int)> sira(HatirlatmaPlani p) => [
    for (final h in p.kurulacak) (h.kimlik, h.sira),
  ];

  test('görev zamanında, 10 dakika ve 1 saat sonra hatırlatır', () {
    final p = plan([is_('a', const Duration(hours: 1))]);
    expect(
      [for (final h in p.kurulacak) h.an],
      [
        DateTime(2026, 12, 24, 16, 5),
        DateTime(2026, 12, 24, 16, 15),
        DateTime(2026, 12, 24, 17, 5),
      ],
    );
    expect(p.kurulacak.first.ad, 'iş a');
    expect(p.kurulacak.first.gorevAni, DateTime(2026, 12, 24, 16, 5));
    expect(p.uygulamayiAc, isNull);
  });

  group('kapasite', () {
    Map<String, int> kacar(HatirlatmaPlani p) {
      final sonuc = <String, int>{};
      for (final h in p.kurulacak) {
        sonuc.update(h.kimlik, (n) => n + 1, ifAbsent: () => 1);
      }
      return sonuc;
    }

    test('iPhone’da 18 görevin hepsi üçer kez hatırlatır', () {
      final p = plan(isler(18), kapasite: 54);
      expect(kacar(p).values, everyElement(3));
      expect(kacar(p), hasLength(18));
      expect(p.uygulamayiAc, isNull);
    });

    test('Android’de 200 görevin hepsi en az bir kez hatırlatır', () {
      final p = plan(isler(200));
      expect(p.kurulacak, hasLength(390));
      expect({
        for (final h in p.kurulacak)
          if (h.sira == 0) h.kimlik,
      }, hasLength(200));
      expect(p.uygulamayiAc, isNotNull);
    });

    test('iPhone’da 200 görevin en yakın 54’ü birer kez hatırlatır', () {
      final p = plan(isler(200).reversed, kapasite: 54);
      expect(sira(p), [for (var i = 1; i <= 54; i++) ('$i', 0)]);
    });
  });

  test(
    'sıra: yakın ilkler, yakın sonrakiler, uzak ilkler, uzak sonrakiler',
    () {
      final p = plan([
        is_('uzak', const Duration(hours: 48, minutes: 1)),
        is_('sınır', const Duration(hours: 48)),
        is_('b', const Duration(minutes: 5)),
        is_('a', const Duration(minutes: 1)),
      ]);
      expect(sira(p), [
        ('a', 0),
        ('b', 0),
        ('sınır', 0),
        ('a', 1),
        ('b', 1),
        ('a', 2),
        ('b', 2),
        ('sınır', 1),
        ('sınır', 2),
        ('uzak', 0),
        ('uzak', 1),
        ('uzak', 2),
      ]);
    },
  );

  test('saati geçen görevin yalnız kalan hatırlatmaları kurulur', () {
    final p = plan([
      is_('şimdi', Duration.zero),
      is_('yarım saat', dakika * -30),
      is_('bir saat', dakika * -60),
      is_('dün', const Duration(days: -1)),
    ]);
    expect(sira(p), [('şimdi', 1), ('yarım saat', 2), ('şimdi', 2)]);
  });

  test('sonraki, yalnız kurulan bir sonraki hatırlatmadır', () {
    final p = plan([is_('a', dakika), is_('b', dakika * 2)], kapasite: 4);
    expect(sira(p), [('a', 0), ('b', 0), ('a', 1), ('b', 1)]);
    expect(
      [for (final h in p.kurulacak) h.sonraki],
      [simdi.add(dakika * 11), simdi.add(dakika * 12), null, null],
    );
  });

  group('uygulamayı aç', () {
    DateTime? uyari(DateTime sigmayan, {DateTime? an}) => planla(
      [(kimlik: 'a', ad: 'a', an: sigmayan)],
      simdi: an ?? simdi,
      kapasite: 0,
    ).uygulamayiAc;

    test('sığmayandan önceki gün 12:00’de gelir', () {
      expect(uyari(DateTime(2026, 12, 28, 9)), DateTime(2026, 12, 27, 12));
    });

    test('o geçtiyse aynı günün 12:00’sinde', () {
      expect(uyari(DateTime(2026, 12, 25, 18)), DateTime(2026, 12, 25, 12));
    });

    test('o da olmuyorsa bir saat öncesinde', () {
      expect(uyari(DateTime(2026, 12, 25, 9)), DateTime(2026, 12, 25, 8));
    });

    test('bir saatten az kaldıysa gelmez', () {
      expect(uyari(simdi.add(dakika * 30)), isNull);
    });

    test('en erken sığmayana göredir', () {
      final p = plan([
        is_('a', const Duration(days: 9)),
        is_('b', const Duration(days: 5)),
      ], kapasite: 1);
      expect(sira(p), [('b', 0)]);
      // Sığmayan ilk hatırlatma b'nin ikincisidir, 29 Aralık 15:15.
      expect(p.uygulamayiAc, DateTime(2026, 12, 28, 12));
    });
  });

  group('bildirim numarası', () {
    test('çakışmaz, ayrılmış aralığa girmez ve Android’e sığar', () {
      // 30 bin işte birkaç çakışma beklenir. Aynı görevin birden çok zamanı da
      // olabilir (üçüncü dilim).
      final p = planla(
        [for (final i in isler(30000)) i, is_('1', const Duration(days: 9))],
        simdi: simdi,
        kapasite: 100000,
      );
      final numaralar = {for (final h in p.kurulacak) h.bildirim};
      expect(numaralar, hasLength(p.kurulacak.length));
      expect(numaralar, everyElement(greaterThanOrEqualTo(ayrilmisBildirim)));
      // Bildirim düğmelerinin numarası 16 katıdır; 32 bite sığmalı.
      expect(numaralar, everyElement(lessThan(1 << 28)));
    });

    test('aynı görev ve saat için hep aynıdır, saat değişince değişir', () {
      int ilk(Iterable<Hatirlatilacak> i) =>
          plan(i).kurulacak
              .firstWhere((h) => h.kimlik == 'a' && h.sira == 0)
              .bildirim;
      final a = is_('a', dakika);
      expect(ilk([a, ...isler(50)]), ilk([a]));
      expect(ilk([is_('a', dakika * 2)]), isNot(ilk([a])));
    });
  });

  group('tekrarlayan görev', () {
    const gun = Duration(days: 1);
    const saat = Duration(hours: 1);

    test('gelecekteki üç zamanı kurulur, dördüncüsü uygulamayı açtırır', () {
      final p = plan([for (var i = 0; i < 5; i++) is_('a', gun * i + saat)]);
      expect(p.kurulacak, hasLength(9));
      expect({for (final h in p.kurulacak) h.gorevAni.day}, {24, 25, 26});
      expect(p.uygulamayiAc, DateTime(2026, 12, 26, 12));
    });

    test('hatırlatmakta olan zamanı üçten sayılmaz', () {
      final p = plan([
        is_('a', dakika * -5),
        for (var i = 1; i <= 3; i++) is_('a', gun * i),
      ]);
      expect(p.kurulacak, hasLength(2 + 9));
      expect(p.uygulamayiAc, isNull);
    });

    test('son hatırlatması, sonraki zamanı gelince kalkar', () {
      final p = plan([is_('a', saat), is_('b', saat * 2), is_('a', gun)]);
      final son = p.kurulacak.where((h) => h.sira == 2).toList();
      expect(
        [for (final h in son) (h.kimlik, h.sonraki)],
        [('a', simdi.add(gun)), ('b', null), ('a', null)],
      );
    });
  });
}
