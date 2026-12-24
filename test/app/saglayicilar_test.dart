import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/saglayicilar.dart';

void main() {
  test('saatSaglayici şu anki zamanı verir', () {
    final kap = ProviderContainer.test();
    final once = DateTime.now();

    final an = kap.read(saatSaglayici)();

    expect(an.isBefore(once), isFalse);
    expect(an.isAfter(DateTime.now()), isFalse);
  });

  test('saatSaglayici her çağrıda saati yeniden okur', () async {
    final simdi = ProviderContainer.test().read(saatSaglayici);
    final ilk = simdi();

    await Future<void>.delayed(const Duration(milliseconds: 5));

    expect(simdi().isAfter(ilk), isTrue);
  });
}
