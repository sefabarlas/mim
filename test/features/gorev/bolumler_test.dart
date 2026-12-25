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

  group('Liste ve Etiket', () {
    final an = DateTime(2026, 12, 24, 15, 5);

    test('Geciken, Tarihli ve Tarihsiz; tarihsizde zaman sütunu yok', () {
      expect(
        yazili(
          listeBolumleri([
            gorev('eski tarihsiz'),
            gorev('kira', tarih: const Gun(2027, 1, 1)),
            gorev('market', tarih: bugun, saat: const GunSaati(18, 30)),
            gorev('fatura', tarih: const Gun(2026, 12, 23)),
            gorev('rapor', tarih: bugun),
            gorev('öğleki', tarih: bugun, saat: const GunSaati(13, 0)),
            gorev('önemli tarihsiz', oncelik: Oncelik.dusuk),
            gorev('dişçi', tarih: yarin, saat: const GunSaati(10, 30)),
            gorev('yeni tarihsiz'),
          ], an),
        ),
        [
          '!Geciken (2)',
          '!Dün | fatura',
          '!Bugün 13:00 | öğleki',
          'Tarihli (4)',
          'Bugün 18:30 | market',
          'Bugün | rapor',
          'Yarın 10:30 | dişçi',
          '1 Oca | kira',
          'Tarihsiz (3)',
          'null | önemli tarihsiz',
          'null | yeni tarihsiz',
          'null | eski tarihsiz',
        ],
      );
    });

    test('boş bölümün başlığı yoktur', () {
      expect(yazili(listeBolumleri([gorev('a')], an)), [
        'Tarihsiz (1)',
        'null | a',
      ]);
    });

    test('yanıt bekleyen iş gecikmiş sayılmaz', () {
      const bekleyen = Gorev(
        kimlik: 'x',
        ad: 'ilaç',
        tarih: bugun,
        saat: GunSaati(15, 0),
        hatirlatmalar: {0, 1, 2},
      );
      final bolum = listeBolumleri([bekleyen], an).single;
      expect(bolum.ad, 'Tarihli');
      expect(bolum.satirlar.single.bekliyor, isTrue);
    });
  });

  test('Tamamlananlar: gün gün, yenisi üstte, solda bittiği saat', () {
    Gorev biten(String ad, DateTime an) =>
        Gorev(kimlik: ad, ad: ad, tarih: yarin, tamamlanma: an);
    expect(
      yazili(
        tamamlananBolumleri([
          biten('not', DateTime(2026, 12, 24, 11, 5)),
          biten('çöp', DateTime(2026, 12, 24, 8, 40)),
          biten('gece', DateTime(2026, 12, 23, 23, 59)),
          biten('su', DateTime(2026, 12, 21, 20, 10)),
          biten('eski', DateTime(2025, 12, 21, 20, 10)),
        ], bugun: bugun),
      ),
      [
        'Bugün (2)',
        '11:05 | not',
        '08:40 | çöp',
        'Dün (1)',
        '23:59 | gece',
        '21 Aralık Pazartesi (1)',
        '20:10 | su',
        '21 Aralık 2025 Pazar (1)',
        '20:10 | eski',
      ],
    );
  });

  group('Arama', () {
    final an = DateTime(2026, 12, 24, 15, 5);
    List<String> bulunan(String aranan, List<Gorev> gorevler) =>
        yazili(aramaBolumleri(gorevler, aranan, an));
    bool bulur(String aranan, String ad) =>
        aramaBolumleri([gorev(ad)], aranan, an).isNotEmpty;

    test('ad, not ve alt görev adında arar', () {
      const gorevler = [
        Gorev(kimlik: '1', ad: 'Vergi öde'),
        Gorev(kimlik: '2', ad: 'Bankaya git', not: 'Emlak vergisi dekontu'),
        Gorev(
          kimlik: '3',
          ad: 'Evrak',
          altGorevler: [AltGorev(kimlik: 'a', ad: 'vergi levhası')],
        ),
        Gorev(kimlik: '4', ad: 'Market'),
      ];
      expect(bulunan('vergi', gorevler), [
        'Açık (3)',
        ' | Evrak',
        ' | Bankaya git',
        ' | Vergi öde',
      ]);
    });

    for (final (aranan, ad, sonuc) in const [
      ('IŞIK', 'ışıkları kapat', true),
      ('ışık', 'IŞIKLARI KAPAT', true),
      ('iğne', 'İĞNE AL', true),
      ('İğne', 'iğne al', true),
      ('ığne', 'iğne al', true),
      ('ÇÖPÜ', 'çöpü çıkar', true),
      // Türkçe işaretsiz yazınca da bulur, iki yönde de.
      ('cop', 'çöpü çıkar', true),
      ('çöp', 'cop kutusu', true),
      ('isik', 'ışıkları kapat', true),
      ('ISIK', 'ışıkları kapat', true),
      ('ışık', 'isiklari kapat', true),
      ('agac', 'AĞAÇ dik', true),
      ('ode FATURASINI', 'Elektrik faturasını öde', true),
      ('uc', 'Üç yumurta', true),
      ('cop', 'çap ölç', false),
      ('  öde   fatura ', 'Elektrik faturasını öde', true),
      ('fatura kira', 'Elektrik faturasını öde', false),
      ("ayşe'yi", 'Ayşe’yi ara', true),
      ('Ayşe’yi', "ayşe'yi ara", true),
    ]) {
      test('“$aranan” ile “$ad”: ${sonuc ? 'bulur' : 'bulmaz'}', () {
        expect(bulur(aranan, ad), sonuc);
      });
    }

    test('işaretsiz arama notta ve alt görevde de bulur', () {
      expect(
        bulunan('sut dolap', const [
          Gorev(kimlik: '1', ad: 'Market', not: 'süt, dolapta yok'),
          Gorev(
            kimlik: '2',
            ad: 'Dolap',
            altGorevler: [AltGorev(kimlik: 'a', ad: 'süt')],
          ),
        ]),
        ['Açık (2)', ' | Dolap', ' | Market'],
      );
    });

    test('doğru harfle yazılan öne geçmez, sıra aynıdır', () {
      expect(
        bulunan('çöp', [
          gorev('çöp kutusu'),
          gorev('cop at', tarih: bugun),
          gorev('cop poşeti'),
        ]),
        ['Açık (3)', 'Bugün | cop at', ' | cop poşeti', ' | çöp kutusu'],
      );
    });

    test('açıklar zamana göre, tamamlananlar yeniden eskiye', () {
      expect(
        bulunan('fatura', [
          Gorev(
            kimlik: '1',
            ad: 'su faturası',
            tamamlanma: DateTime(2026, 12, 21, 20, 10),
          ),
          gorev('eski fatura'),
          gorev('telefon faturası', tarih: const Gun(2027, 1, 5)),
          gorev('market faturası', tarih: bugun, saat: const GunSaati(18, 30)),
          gorev('elektrik faturası', tarih: const Gun(2026, 12, 23)),
          Gorev(
            kimlik: '2',
            ad: 'gaz faturası',
            tamamlanma: DateTime(2026, 12, 24, 8),
          ),
          gorev('yeni fatura'),
        ]),
        [
          'Açık (5)',
          '!Dün | elektrik faturası',
          'Bugün 18:30 | market faturası',
          '5 Oca | telefon faturası',
          ' | yeni fatura',
          ' | eski fatura',
          'Tamamlanan (2)',
          'Bugün | gaz faturası',
          '21 Ara | su faturası',
        ],
      );
    });

    test('boş aramada bölüm yoktur', () {
      expect(bulunan('  ', [gorev('a')]), isEmpty);
    });
  });
}
