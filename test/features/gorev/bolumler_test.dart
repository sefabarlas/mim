import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

  Gorev gorev(
    String ad, {
    Gun? tarih,
    GunSaati? saat,
    Oncelik oncelik = Oncelik.yok,
  }) => Gorev(kimlik: ad, ad: ad, tarih: tarih, saat: saat, oncelik: oncelik);

  /// "Başlık (sayı)" ve altında "zaman | ad"; geciken satırın önünde `!`.
  List<String> yazili(List<Bolum> bolumler) => [
    for (final b in bolumler) ...[
      '${b.geciken ? '!' : ''}${b.ad} (${b.satirlar.length})',
      for (final s in b.satirlar)
        '${s.geciken ? '!' : ''}${s.zaman} | ${s.gorev.ad}',
    ],
  ];

  group('Yaklaşan', () {
    test('gün gün; saatliler, sonra önceliğe göre saatsizler', () {
      expect(
        yazili(
          yaklasanBolumleri([
            gorev('ilk saatsiz', tarih: yarin),
            gorev('kira', tarih: const Gun(2027, 1, 1)),
            gorev('yüksek', tarih: yarin, oncelik: Oncelik.yuksek),
            gorev('akşam', tarih: yarin, saat: const GunSaati(18, 0)),
            gorev('kahvaltı', tarih: const Gun(2026, 12, 26)),
            gorev('sabah', tarih: yarin, saat: const GunSaati(9, 5)),
            gorev('ikinci saatsiz', tarih: yarin),
          ], bugun: bugun),
        ),
        [
          'Yarın, 25 Aralık Cuma (5)',
          '09:05 | sabah',
          '18:00 | akşam',
          'Saatsiz | yüksek',
          ' | ilk saatsiz',
          ' | ikinci saatsiz',
          '26 Aralık Cumartesi (1)',
          'Saatsiz | kahvaltı',
          '1 Ocak Cuma (1)',
          'Saatsiz | kira',
        ],
      );
    });

    test('uzak günün yılı yazar', () {
      expect(
        [
          for (final b in yaklasanBolumleri([
            gorev('a', tarih: const Gun(2027, 9, 1)),
            gorev('b', tarih: const Gun(2027, 12, 25)),
          ], bugun: bugun))
            b.ad,
        ],
        ['1 Eylül Çarşamba', '25 Aralık 2027 Cumartesi'],
      );
    });

    test('görev yoksa bölüm yoktur', () {
      expect(yaklasanBolumleri([], bugun: bugun), isEmpty);
    });
  });
}
