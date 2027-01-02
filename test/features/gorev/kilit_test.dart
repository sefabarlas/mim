import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/kilit.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

import '../../yardimci/deneme_telefonu.dart';

void main() {
  late DateTime simdi;
  late Veritabani acik;
  late Veritabani arka;

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 9);
    final klasor = Directory.systemTemp.createTempSync('mim_kilit');
    final dosya = File('${klasor.path}/mim.sqlite');
    acik = dosyaVeritabani(dosya);
    arka = dosyaVeritabani(dosya);
    addTearDown(() async {
      await acik.close();
      await arka.close();
      klasor.deleteSync(recursive: true);
    });
    // Açılış yavaş olabilir; beklemeler yalnız kilidi ölçsün.
    for (final vt in [acik, arka]) {
      await vt.select(vt.kilitler).get();
    }
  });

  Future<T> yap<T>(Veritabani vt, String sahip, Future<T> Function() is_) =>
      kilitliyken(
        vt,
        'esitleme',
        sahip: sahip,
        simdi: () => simdi,
        is_: is_,
        aralik: const Duration(milliseconds: 5),
      );

  test('iki bağlantı aynı işi sırayla yapar', () async {
    final sira = <String>[];
    final girdi = Completer<void>();
    final bekle = Completer<void>();
    final bir = yap(acik, 'a', () async {
      sira.add('a girdi');
      girdi.complete();
      await bekle.future;
      sira.add('a çıktı');
      return 1;
    });
    await girdi.future;
    final iki = yap(arka, 'b', () async => sira.add('b girdi'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(sira, ['a girdi']);
    bekle.complete();
    expect(await bir, 1);
    await iki;
    expect(sira, ['a girdi', 'a çıktı', 'b girdi']);
    expect(await acik.select(acik.kilitler).get(), isEmpty);
  });

  test('hata kilidi bırakır', () async {
    await expectLater(
      yap<void>(acik, 'a', () => throw StateError('x')),
      throwsStateError,
    );
    expect(await yap(arka, 'b', () async => 2), 2);
  });

  test('yarıda ölenin kilidi süresi dolunca düşer', () async {
    await acik
        .into(acik.kilitler)
        .insert(
          KilitKaydi(
            ad: 'esitleme',
            sahip: 'ölü',
            bitis: simdi.add(kilitSuresi).millisecondsSinceEpoch,
          ),
        );
    var girdi = false;
    final is_ = yap(arka, 'b', () async => girdi = true);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(girdi, isFalse);
    simdi = simdi.add(kilitSuresi);
    await is_;
    expect(girdi, isTrue);
  });

  test('saat geri alınmışsa beklenmez', () async {
    await acik
        .into(acik.kilitler)
        .insert(
          KilitKaydi(
            ad: 'esitleme',
            sahip: 'ölü',
            bitis: simdi.add(const Duration(days: 1)).millisecondsSinceEpoch,
          ),
        );
    expect(await yap(arka, 'b', () async => 3), 3);
  });
}
