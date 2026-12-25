import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/hatirlatma/domain/ritim.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 07:00.
  final sabah = DateTime(2026, 12, 24, 7);
  const bugun = Gun(2026, 12, 24);

  AcikIs is_(String ad, {Gun? tarih, GunSaati? saat, Tekrar? tekrar}) => (
    ad: ad,
    tarih: tarih,
    saat: saat,
    seri: tekrar == null
        ? null
        : Seri(kimlik: 's', tekrar: tekrar, tarih: tarih!, saat: saat),
  );

  RitimPlani plan(
    List<AcikIs> isler, {
    DateTime? an,
    Tercihler tercihler = const Tercihler(),
  }) => ritimPlanla(isler, simdi: an ?? sabah, tercihler: tercihler);

  (String, String?) metin(SabahOzeti o, {bool gizli = false}) {
    final b = Bildirim.sabahOzeti(o, kesin: true, gizli: gizli);
    return (b.baslik, b.govde);
  }

  /// Özetlerin gün, iş ve geciken sayısı: "24 2/1".
  List<String> ozetler(RitimPlani p) => [
    for (final o in p.ozetler) '${o.an.day} ${o.sayi}/${o.geciken}',
  ];

  group('sabah özeti', () {
    test('o günün işlerini ve gecikenleri söyler', () {
      final p = plan([
        is_('Rapor gönder', tarih: bugun),
        is_('Ayşe’yi ara', tarih: bugun, saat: const GunSaati(15, 0)),
        is_('Elektrik', tarih: const Gun(2026, 12, 23)),
        is_('Çiçekler', tarih: bugun, saat: const GunSaati(20, 0)),
        is_('tarihsiz'),
        is_('yarınki', tarih: const Gun(2026, 12, 25)),
      ]);
      final ilk = p.ozetler.first;
      expect(ilk.an, DateTime(2026, 12, 24, 8, 30));
      expect(metin(ilk), (
        'Bugün 4 işin var',
        'İlk saatli iş 15:00’te: Ayşe’yi ara. 1 geciken var.',
      ));
      expect(metin(ilk, gizli: true), (
        'Bugün 4 işin var',
        'İlk saatli iş 15:00’te. 1 geciken var.',
      ));
    });

    test('olmayanı söylemez', () {
      SabahOzeti ilk(List<AcikIs> isler) => plan(isler).ozetler.first;
      expect(metin(ilk([is_('a', tarih: bugun)])), ('Bugün 1 işin var', null));
      expect(metin(ilk([is_('a', tarih: const Gun(2026, 12, 20))])), (
        'Bugün 1 işin var',
        '1 geciken var.',
      ));
      // Adı noktalama ile biten iş ikinci bir nokta almaz.
      for (final ad in ['Dr. Can’ı ara.', 'Fatura ödendi mi?']) {
        final o = ilk([is_(ad, tarih: bugun, saat: const GunSaati(9, 0))]);
        expect(metin(o).$2, 'İlk saatli iş 09:00’da: $ad');
      }
    });

    test('saati özetten önce olan ilk iş sayılmaz', () {
      final o = plan([
        is_('yedi', tarih: bugun, saat: const GunSaati(7, 30)),
        is_('sekiz', tarih: bugun, saat: const GunSaati(8, 0)),
        is_('sekiz buçuk', tarih: bugun, saat: const GunSaati(8, 30)),
      ]).ozetler.first;
      expect((o.sayi, o.geciken, o.ilk?.ad), (3, 1, 'sekiz buçuk'));
    });

    test('7 gün; bitmeyen iş sonraki günlerin gecikenidir', () {
      final isler = [
        is_('a', tarih: bugun),
        is_('b', tarih: const Gun(2026, 12, 27)),
      ];
      expect(ozetler(plan(isler)), [
        '24 1/0',
        '25 1/1',
        '26 1/1',
        '27 2/1',
        '28 2/2',
        '29 2/2',
        '30 2/2',
      ]);
      // Saati geçtiyse yarından başlar.
      final p = plan(isler, an: DateTime(2026, 12, 24, 8, 30));
      expect(ozetler(p).first, '25 1/1');
      expect(ozetler(p).last, '31 2/2');
    });

    test('gösterecek işi olmayan güne özet yok', () {
      expect(plan([is_('tarihsiz')]).ozetler, isEmpty);
      expect(ozetler(plan([is_('a', tarih: const Gun(2026, 12, 29))])), [
        '29 1/0',
        '30 1/1',
      ]);
    });

    test('tekrarlayan iş bir kez sayılır, o günün saatiyle', () {
      final p = plan([
        is_(
          'ilaç',
          tarih: bugun,
          saat: const GunSaati(9, 0),
          tekrar: const GunlukTekrar(),
        ),
        is_(
          'çiçek',
          tarih: bugun,
          saat: const GunSaati(8, 45),
          tekrar: const BitinceTekrar(TekrarBirimi.gun),
        ),
      ]);
      expect(ozetler(p).take(2), ['24 2/0', '25 2/2']);
      expect(p.ozetler.first.ilk?.ad, 'çiçek');
      // "Bitince" işinin sonraki zamanı daha belli değildir.
      expect(p.ozetler[1].ilk, (saat: const GunSaati(9, 0), ad: 'ilaç'));
    });

    test('seçilen saatte gelir', () {
      final p = plan(
        [is_('a', tarih: bugun)],
        tercihler: const Tercihler(
          sabahOzeti: (acik: true, saat: GunSaati(6, 45)),
        ),
      );
      expect(p.ozetler.first.an, DateTime(2026, 12, 25, 6, 45));
    });
  });

  test('akşam sorusu iş olmasa da gelir', () {
    expect(plan([]).aksam, DateTime(2026, 12, 24, 21));
    expect(
      plan([], an: DateTime(2026, 12, 24, 21)).aksam,
      DateTime(2026, 12, 25, 21),
    );
    final b = Bildirim.aksamSorusu(DateTime(2026, 12, 24, 21), kesin: true);
    expect(
      (b.baslik, b.govde),
      ('Aklında kalan bir şey var mı?', 'Dokun ve yaz.'),
    );
  });

  test('haftalık bakış, seçilen günde ve tarihsiz iş varsa', () {
    final isler = [is_('a'), is_('b'), is_('c', tarih: bugun)];
    final h = plan(isler).haftalik!;
    expect((h.an, h.sayi), (DateTime(2026, 12, 27, 19), 2));
    final b = Bildirim.haftalikBakis(h, kesin: true);
    expect(
      (b.baslik, b.govde),
      ('2 işin tarihi yok', 'Haftaya başlamadan bir göz at.'),
    );
    expect(plan([is_('c', tarih: bugun)]).haftalik, isNull);

    const persembe = Tercihler(
      haftalikGun: DateTime.thursday,
      haftalikBakis: (acik: true, saat: GunSaati(18, 0)),
    );
    expect(
      plan(isler, tercihler: persembe).haftalik?.an,
      DateTime(2026, 12, 24, 18),
    );
    expect(
      plan(
        isler,
        tercihler: persembe,
        an: DateTime(2026, 12, 24, 18),
      ).haftalik?.an,
      DateTime(2026, 12, 31, 18),
    );
  });

  test('kapatılan bildirim planda yoktur', () {
    const saat = GunSaati(8, 30);
    final p = plan(
      [is_('a'), is_('b', tarih: bugun)],
      tercihler: const Tercihler(
        sabahOzeti: (acik: false, saat: saat),
        aksamSorusu: (acik: false, saat: saat),
        haftalikBakis: (acik: false, saat: saat),
      ),
    );
    expect(p.ozetler, isEmpty);
    expect((p.kurulmayanOzet, p.aksam, p.haftalik), (null, null, null));
  });

  group('“uygulamayı aç”', () {
    DateTime? uyari(
      List<AcikIs> isler, [
      List<Hatirlatilacak> ekle = const [],
    ]) => planla(
      ekle,
      simdi: sabah,
      kapasite: 1,
      kurulmayanOzet: plan(isler).kurulmayanOzet,
    ).uygulamayiAc;

    test('son özet gelince, sekizinciden önceki öğlen', () {
      expect(
        plan([is_('a', tarih: bugun)]).kurulmayanOzet,
        DateTime(2026, 12, 31, 8, 30),
      );
      expect(uyari([is_('a', tarih: bugun)]), DateTime(2026, 12, 30, 12));
    });

    test('sıradaki tarihli iş uzaktaysa onun özetinden önce', () {
      expect(
        uyari([is_('a', tarih: const Gun(2027, 1, 20))]),
        DateTime(2027, 1, 19, 12),
      );
    });

    test('tarihli iş yoksa gelmez', () {
      expect(uyari([is_('tarihsiz')]), isNull);
    });

    test('sığmayan hatırlatma daha erkense ona göre', () {
      expect(
        uyari(
          [is_('a', tarih: bugun)],
          [(kimlik: 'a', ad: 'a', an: DateTime(2026, 12, 28, 9))],
        ),
        DateTime(2026, 12, 27, 12),
      );
    });
  });
}
