import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';

void main() {
  final baglayici = TestWidgetsFlutterBinding.ensureInitialized();
  const kanal = MethodChannel('mim/ses');
  late List<MethodCall> cagrilar;
  late Object? Function(MethodCall) yanit;

  setUp(() {
    cagrilar = [];
    yanit = (_) => null;
    baglayici.defaultBinaryMessenger.setMockMethodCallHandler(kanal, (c) async {
      cagrilar.add(c);
      return yanit(c);
    });
  });
  tearDown(
    () =>
        baglayici.defaultBinaryMessenger.setMockMethodCallHandler(kanal, null),
  );

  Future<void> telefondan(String ad, Object? veri) =>
      baglayici.defaultBinaryMessenger.handlePlatformMessage(
        'mim/ses',
        const StandardMethodCodec().encodeMethodCall(MethodCall(ad, veri)),
        (_) {},
      );

  test('durum telefondan okunur; hata “yok” değildir', () async {
    final d = TelefonSesDinleyicisi();
    for (final (gelen, beklenen) in [
      ('hazir', SesDurumu.hazir),
      ('paketYok', SesDurumu.paketYok),
      ('yok', SesDurumu.yok),
      ('bilinmiyor', SesDurumu.bilinmiyor),
      ('baska', SesDurumu.yok),
      (null, SesDurumu.yok),
    ]) {
      yanit = (_) => gelen;
      expect(await d.durum(), beklenen, reason: '$gelen');
    }
    yanit = (_) => throw PlatformException(code: 'x');
    expect(await d.durum(), SesDurumu.bilinmiyor);
    baglayici.defaultBinaryMessenger.setMockMethodCallHandler(kanal, null);
    expect(await d.durum(), SesDurumu.yok);
  });

  testWidgets('yanıt gelmezse iki saniyede bilinmiyor denir', (tester) async {
    yanit = (_) => Completer<Object?>().future;
    SesDurumu? durum;
    unawaited(TelefonSesDinleyicisi().durum().then((d) => durum = d));
    await tester.pump(const Duration(milliseconds: 1900));
    expect(durum, isNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(durum, SesDurumu.bilinmiyor);
  });

  test('olaylar sırayla gelir, bitince akış kapanır', () async {
    final olaylar = <SesOlayi>[];
    var kapandi = false;
    TelefonSesDinleyicisi().dinle().listen(
      olaylar.add,
      onDone: () => kapandi = true,
    );
    await pumpEventQueue();
    final no = cagrilar.single.arguments;
    expect(cagrilar.single.method, 'dinle');

    await telefondan('hazir', {'no': no});
    await telefondan('metin', {'no': no, 'metin': 'yarın'});
    await telefondan('duzey', {'no': no, 'duzey': 0.5});
    await telefondan('baska', {'no': no});
    await telefondan('metin', {'no': no, 'metin': 'yarın sekizde'});
    await telefondan('bitti', {'no': no, 'sonu': 'tamam'});
    await pumpEventQueue();

    expect(olaylar, [
      isA<SesHazir>(),
      isA<SesMetni>().having((o) => o.metin, 'metin', 'yarın'),
      isA<SesDuzeyi>().having((o) => o.duzey, 'düzey', 0.5),
      isA<SesMetni>().having((o) => o.metin, 'metin', 'yarın sekizde'),
      isA<SesBitti>().having((o) => o.sonu, 'sonu', SesSonu.tamam),
    ]);
    expect(kapandi, isTrue);
    // Kendi bitene ayrıca bırak denmez.
    expect(cagrilar.map((c) => c.method), ['dinle']);
  });

  test('eski dinlemenin geç gelen olayı yenisine karışmaz', () async {
    final d = TelefonSesDinleyicisi();
    await d.dinle().listen((_) {}).cancel();
    final eski = cagrilar.first.arguments;
    final olaylar = <SesOlayi>[];
    d.dinle().listen(olaylar.add);
    await pumpEventQueue();

    await telefondan('metin', {'no': eski, 'metin': 'eski'});
    await telefondan('bitti', {'no': eski, 'sonu': 'hata'});
    await pumpEventQueue();
    expect(olaylar, isEmpty);
  });

  test('abonelik bitince telefon bırakır', () async {
    final abonelik = TelefonSesDinleyicisi().dinle().listen((_) {});
    await pumpEventQueue();
    await abonelik.cancel();
    expect(cagrilar.map((c) => c.method), ['dinle', 'birak']);
  });

  test('başlatılamazsa hata ile biter', () async {
    yanit = (_) => throw PlatformException(code: 'x');
    final olaylar = await TelefonSesDinleyicisi().dinle().toList();
    expect((olaylar.single as SesBitti).sonu, SesSonu.hata);
  });

  test('bilinmeyen bitiş hatadır', () async {
    final gelen = TelefonSesDinleyicisi().dinle().toList();
    await pumpEventQueue();
    await telefondan('bitti', {
      'no': cagrilar.single.arguments,
      'sonu': 'baska',
    });
    expect(((await gelen).single as SesBitti).sonu, SesSonu.hata);
  });

  test('paket inmediyse ve hata olursa inmedi denir', () async {
    final d = TelefonSesDinleyicisi();
    yanit = (_) => true;
    expect(await d.paketIndir(), isTrue);
    yanit = (_) => null;
    expect(await d.paketIndir(), isFalse);
    yanit = (_) => throw PlatformException(code: 'x');
    expect(await d.paketIndir(), isFalse);
  });
}
