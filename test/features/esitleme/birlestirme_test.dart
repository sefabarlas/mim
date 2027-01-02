import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/birlestirme.dart';

void main() {
  test('saklanan değerin yenisi yazılmışsa eskisi artık saklanmaz', () {
    const liste = '01a2bbe0-c680-72a4-8f73-05c4ff30707b';
    final ham = (
      kayit: Uint8List(16),
      etiket: Uint8List(16),
      zaman: 1,
      veri: Uint8List(1),
    );
    GelenAlan ad(String deger, int zaman, {bool saklanan = false}) => GelenAlan(
      liste,
      zaman,
      tur: 'liste',
      alan: 'ad',
      deger: deger,
      ham: ham,
      saklanan: saklanan,
    );
    final d = Defter(Yer.kisisel);
    Birlestirme al(List<Gelen> gelenler) =>
        Birlestirme(d, simdi: 10, butun: true)..al(gelenler);

    al([ad('Ev', 1)]).butunuSakla('liste', liste);
    expect(d.yabancilar, hasLength(1));
    al([ad('Evimiz', 2)]);
    expect(d.yabancilar, isEmpty);

    d.yabancilar[(liste, 'AAAAAAAAAAAAAAAAAAAAAA==')] = ham;
    al([ad('Ev', 1, saklanan: true)]);
    expect(d.kayitlar['liste']![liste]!['ad'], 'Evimiz');
    expect(d.yabancilar, isEmpty);
  });

  test('bekletilen değer silinmiş kaydı geri getirmez, kaydıyla kalkar', () {
    const gorev = '01a2bbe0-c680-72a4-8f73-05c4ff30707b';
    final ham = (
      kayit: Uint8List(16),
      etiket: Uint8List(16),
      zaman: 1,
      veri: Uint8List(1),
    );
    for (final bekliyor in [true, false]) {
      final d = Defter(Yer.kisisel)
        ..yabancilar[(gorev, 'AAAAAAAAAAAAAAAAAAAAAA==')] = ham
        ..izler[gorev] = {
          isaretAlani: (
            zaman: 5,
            bekliyor: bekliyor,
            silindi: true,
            hazir: null,
          ),
        };
      Birlestirme(d, simdi: 10, butun: true).al([
        GelenAlan(
          gorev,
          1,
          tur: 'gorev',
          alan: 'liste',
          deger: '01a2bbe0-c680-72a4-8f73-05c4ff30707c',
          ham: ham,
          saklanan: true,
        ),
      ]);
      expect(d.yabancilar, isEmpty, reason: '$bekliyor');
      expect(d.esitlenen, isEmpty, reason: '$bekliyor');
      expect(d.izler[gorev]![isaretAlani], (
        zaman: 5,
        bekliyor: bekliyor,
        silindi: true,
        hazir: null,
      ));
    }
  });

  test('görevi bilinmeyen ortak alt görev silinmez, baştan okunur', () {
    const alt = '01a2bbe0-c680-72a4-8f73-05c4ff30707b';
    const gorev = '01a2bbe0-c680-72a4-8f73-05c4ff30707c';
    Birlestirme al({required bool tamKopya}) {
      final d = Defter(Yer.ortak)
        ..kayitlar['alt_gorev']![alt] = {'ad': 'sade', 'gorev': gorev}
        ..izler[alt] = {
          for (final a in ['ad', 'gorev'])
            a: (zaman: 1, bekliyor: false, silindi: null, hazir: null),
        };
      return Birlestirme(d, simdi: 10, butun: true, tamKopya: tamKopya)
        ..baglariDuzelt();
    }

    final parca = al(tamKopya: false);
    expect(parca.eksik, isTrue);
    expect(parca.isaret(alt), isNull);
    expect(al(tamKopya: true).isaret(alt)!.silindi, isTrue);
  });
}
