import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/haber_bildirimi.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  const bugun = Gun(2026, 12, 28);

  HaberIcerigi haber(
    HaberTuru tur, {
    String kim = 'Ayşe',
    Gun? tarih = bugun,
    GunSaati? saat = const GunSaati(18, 0),
  }) => (
    tur: tur,
    kim: kim,
    gorev: 'k',
    ad: 'Eczaneden ilacı al',
    tarih: tarih,
    saat: saat,
  );

  (String, String?) metin(
    HaberIcerigi h, {
    bool gizli = false,
    String? karsiAd,
  }) {
    final m = haberMetni(h, bugun: bugun, gizli: gizli, karsiAd: karsiAd);
    return (m.baslik, m.govde);
  }

  test('her haberin yazısı', () {
    expect(metin(haber(HaberTuru.verildi)), (
      'Ayşe sana iş verdi',
      'Eczaneden ilacı al, bugün 18:00',
    ));
    expect(
      metin(
        haber(
          HaberTuru.saat,
          tarih: bugun.ekle(1),
          saat: const GunSaati(10, 0),
        ),
      ),
      ('Ayşe saati değiştirdi', 'Eczaneden ilacı al, yarın 10:00'),
    );
    expect(metin(haber(HaberTuru.birakti)), (
      'Ayşe işi bıraktı',
      'Eczaneden ilacı al',
    ));
    expect(metin(haber(HaberTuru.alindi)), ('Ayşe aldı', 'Eczaneden ilacı al'));
    expect(metin(haber(HaberTuru.bitti)), (
      'Ayşe bitirdi',
      'Eczaneden ilacı al',
    ));
  });

  test('uzak gün, saatsiz ve tarihsiz iş', () {
    String? govde(HaberTuru tur, Gun? tarih, [GunSaati? saat]) =>
        metin(haber(tur, tarih: tarih, saat: saat)).$2;
    expect(
      govde(HaberTuru.verildi, bugun.ekle(5)),
      'Eczaneden ilacı al, 2 Ocak',
    );
    expect(govde(HaberTuru.verildi, bugun.ekle(-1)), 'Eczaneden ilacı al, dün');
    expect(govde(HaberTuru.verildi, null), 'Eczaneden ilacı al');
    expect(govde(HaberTuru.saat, null), 'Eczaneden ilacı al, tarihi kalktı');
  });

  test('ad gizliyse iş de zamanı da yazmaz', () {
    for (final t in HaberTuru.values) {
      expect(metin(haber(t), gizli: true).$2, isNull);
    }
  });

  test('gönderenin adı boşsa bilinen adı, o da yoksa “Öbür kişi”', () {
    final h = haber(HaberTuru.alindi, kim: ' ');
    expect(metin(h, karsiAd: 'Ayşe').$1, 'Ayşe aldı');
    expect(metin(h).$1, 'Öbür kişi aldı');
  });

  test('numaralar hatırlatmalarınkiyle ve özetlerinkiyle çakışmaz', () {
    final an = DateTime(2026, 12, 28, 12);
    for (var i = 0; i < 2000; i++) {
      final k = 'gorev-$i';
      final verildi = haberNo(k, verildi: true);
      final obur = haberNo(k, verildi: false);
      expect(verildi, isNot(obur));
      expect(haberMi(verildi) && haberMi(obur), isTrue);
      expect((verildiMi(verildi), verildiMi(obur)), (true, false));
      for (final no in [verildi, obur]) {
        expect(no, inInclusiveRange(ayrilmisBildirim, (1 << 31) - 1));
      }
    }
    final plan = planla(
      [
        for (var i = 0; i < 100; i++)
          (kimlik: 'gorev-$i', ad: 'iş', an: an.add(const Duration(hours: 1))),
      ],
      simdi: an,
      kapasite: 390,
    );
    expect(plan.kurulacak, hasLength(300));
    expect(plan.kurulacak.where((h) => haberMi(h.bildirim)), isEmpty);
    for (var no = 0; no < ayrilmisBildirim; no++) {
      expect(haberMi(no), isFalse);
    }
  });

  test(
    'yalnız verilen işte Aldım düğmesi vardır; alınan ve biten sessizdir',
    () {
      for (final t in HaberTuru.values) {
        final b = Bildirim.haber(
          haber(t),
          sira: 4,
          an: DateTime(2026, 12, 28, 12),
          gizli: false,
        );
        expect(b.tur.eylemler, [
          if (t == HaberTuru.verildi) BildirimEylemi.aldim,
        ]);
        expect(b.sessiz, t == HaberTuru.alindi || t == HaberTuru.bitti);
        expect((b.gorev, b.sira), ('k', 4));
        final y = yanitCoz(b.veri, null)!;
        expect((y.tur, y.gorev, y.eylem), (b.tur, 'k', null));
      }
    },
  );
}
