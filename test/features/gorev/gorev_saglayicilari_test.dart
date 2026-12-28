import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

void main() {
  test('depo uygulamanın saatini ve UUID v7 kimlik kullanır', () async {
    final simdi = DateTime(2026, 12, 24, 15, 5);
    final kap = ProviderContainer.test(
      overrides: [
        saatSaglayici.overrideWithValue(() => simdi),
        veritabaniSaglayici.overrideWith((ref) {
          final vt = Veritabani(NativeDatabase.memory());
          ref.onDispose(vt.close);
          return vt;
        }),
      ],
    );

    final depo = kap.read(gorevDeposuSaglayici);
    final a = await depo.ekle(const Cozum(ad: 'a'));
    final b = await depo.ekle(const Cozum(ad: 'b'));

    final v7 = RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-');
    expect(a.kimlik, matches(v7));
    expect(b.kimlik, isNot(a.kimlik));
    final vt = kap.read(veritabaniSaglayici);
    final satir = (await vt.select(vt.degisiklikler).get()).first;
    expect(satir.zaman, simdi.millisecondsSinceEpoch);
  });
}
