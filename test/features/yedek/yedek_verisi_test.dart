import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ornek_veri.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final an = DateTime(2026, 12, 25, 10);

  Veritabani ac() {
    final vt = Veritabani(NativeDatabase.memory());
    addTearDown(vt.close);
    return vt;
  }

  Future<Veritabani> ornek() async {
    final vt = ac();
    await ornekVeriYaz(vt);
    return vt;
  }

  /// Dosyaya yazılıp geri okunmuş veri.
  YedekVerisi dosyadan(YedekVerisi veri) => yedekCoz(
    utf8.encode(yedekYaz(veri, tur: YedekTuru.elle, an: an, surum: 'x')),
  ).veri;

  group('sütunlar', () {
    /// Biçim 3'teki tablolar ve sütunlar. Değişirse [yedekBicimi] artar, bu
    /// liste yenilenir ve `ornekler/` içine yeni biçimin örneği eklenir.
    const bicim3 = {
      'liste': ['kimlik', 'ad', 'renk', 'sira', 'ortak'],
      'etiket': ['kimlik', 'ad', 'renk'],
      'gorev': [
        'kimlik',
        'ad',
        'not_metni',
        'tarih',
        'saat',
        'oncelik',
        'sira',
        'tamamlanma',
        'silinme',
        'tekrar',
        'seri',
        'seri_tarih',
        'seri_saat',
        'liste',
        'ortak',
        'yapacak',
      ],
      'alt_gorev': ['kimlik', 'gorev', 'ad', 'sira', 'tamamlanma'],
      'gorev_etiket': ['gorev', 'etiket', 'sira'],
      'ayar': ['ad', 'deger'],
    };

    test('şemaya eklenen sütun ve tablo yedek biçimini değiştirir', () {
      final vt = ac();
      expect(yedekBicimi, 3);
      expect({
        for (final t in yedeklenenTablolar(vt))
          t.actualTableName: [for (final s in t.$columns) s.$name],
      }, bicim3);
      // Yedeğe girmeyen tablo bilerek dışarıda bırakılmıştır.
      expect(
        {for (final t in vt.allTables) t.actualTableName}
            .difference(bicim3.keys.toSet()),
        {
          'degisiklik',
          'hatirlatma',
          'esitlenen',
          'yabanci',
          'cihaz',
          'hesap',
          'ortaklik',
          'ortaklik_kaydi',
          'kapanan_liste',
          'gonderilen_hal',
          'ulasma',
          'kilit',
        },
      );
    });

    test(
      'örnek veri her sütunu varsayılandan farklı bir değerle doldurur',
      () async {
        final veri = await yedekVerisiOku(await ornek());
        for (final MapEntry(key: tablo, value: sutunlar) in bicim3.entries) {
          for (final s in sutunlar) {
            expect(
              {for (final satir in veri[tablo]!) satir[s]}
                  .difference({null, 'gri', 'yok', 0}),
              isNotEmpty,
              reason: '$tablo.$s',
            );
          }
        }
      },
    );
  });

  group('gidiş dönüş', () {
    test('boş telefona yüklenen yedek her satırı aynen getirir', () async {
      final eski = await ornek();
      final yeni = ac();
      await yedekVerisiYaz(yeni, dosyadan(await yedekVerisiOku(eski)), an: an);
      await eski.customStatement('UPDATE liste SET ortak = 0');
      await eski.customStatement('UPDATE gorev SET ortak = 0, yapacak = NULL');

      final giden = await butunSatirlar(eski);
      final gelen = await butunSatirlar(yeni);
      for (final t in yedeklenenTablolar(eski)) {
        final ad = t.actualTableName;
        expect(gelen[ad]!.toSet(), giden[ad]!.toSet(), reason: ad);
        expect(gelen[ad], isNotEmpty, reason: ad);
      }
      expect(await yedekVerisiOku(yeni), await yedekVerisiOku(eski));
    });

    test(
      'görev, alt görev, liste, etiket ve tekrar ekranda da aynıdır',
      () async {
        final eski = await ornek();
        final yeni = ac();
        await yedekVerisiYaz(
          yeni,
          dosyadan(await yedekVerisiOku(eski)),
          an: an,
        );
        final depo = testDeposu(yeni, () => an);
        final plan = (await depo.gorev('g-plan').first)!;
        expect(
          (plan.ad, plan.not, plan.liste!.ad),
          (
            'Haftalık “plan”ı yap',
            'Birinci satır\nikinci satır: 50% \\ "tırnak" 🌙',
            'İş',
          ),
        );
        expect(
          (plan.tarih, plan.saat, plan.seri!.tarih, plan.seri!.saat),
          (
            const Gun(2026, 12, 29),
            const GunSaati(11, 30),
            const Gun(2026, 12, 28),
            const GunSaati(9, 0),
          ),
        );
        expect(plan.tekrar, HaftalikTekrar(const [1, 3], 2));
        expect(plan.ilerleme, '1/2');
        final kira = (await depo.gorev('g-kira').first)!;
        expect([for (final e in kira.etiketler) e.ad], ['fatura', 'ısınma']);

        // Yüklenen seri kaldığı yerden sürer.
        await depo.tamamla('g-plan');
        final acik = [
          for (final g in await yeni.select(yeni.gorevler).get())
            if (g.seri == 's-plan' && g.tamamlanma == null) g,
        ];
        expect(acik.single.seriTarih, const Gun(2026, 12, 30));
      },
    );

    test('şimdiki veri kalkar, yalnız yedektekiler kalır', () async {
      final veri = await yedekVerisiOku(await ornek());
      final vt = ac();
      final depo = testDeposu(vt, () => an);
      final eskisi = await depo.ekle(
        const Cozum(
          ad: 'yalnız burada',
          tarih: Gun(2026, 12, 26),
          saat: GunSaati(9, 0),
          etiketler: ['burada'],
        ),
      );
      await telefonaOzelYaz(vt, gorev: eskisi.kimlik);
      await yedekVerisiYaz(vt, veri, an: an);
      expect(await yedekVerisiOku(vt), kisiselHali(veri));
      expect(await vt.select(vt.hatirlatmalar).get(), isEmpty);
    });

    test('duran görevin gelmiş hatırlatması unutulmaz', () async {
      final vt = await ornek();
      await telefonaOzelYaz(vt, gorev: 'g-plan');
      final once = await vt.select(vt.hatirlatmalar).get();
      await yedekVerisiYaz(vt, await yedekVerisiOku(vt), an: an);
      expect(await vt.select(vt.hatirlatmalar).get(), once);
    });

    test('boş yedek boş veri getirir', () async {
      final vt = await ornek();
      await yedekVerisiYaz(vt, dosyadan(await yedekVerisiOku(ac())), an: an);
      expect(await vt.select(vt.gorevler).get(), isEmpty);
      expect(await vt.select(vt.listeler).get(), isEmpty);
      expect((await AyarDeposu(vt).oku()).tema, TemaSecimi.telefon);
    });

    test('ekranlar yüklenen veriyi kendiliğinden görür', () async {
      final veri = await yedekVerisiOku(await ornek());
      final vt = ac();
      final adlar = testDeposu(
        vt,
        () => an,
      ).hepsi().map((g) => g.length).asBroadcastStream();
      final bekle = expectLater(adlar, emitsThrough(5));
      await yedekVerisiYaz(vt, veri, an: an);
      await bekle;
    });
  });

  group('ayarlar', () {
    test('yalnız telefondan telefona geçenler yedektedir', () async {
      final vt = await ornek();
      await telefonaOzelYaz(vt, gorev: 'g-plan');
      await vt
          .into(vt.ayarlar)
          .insert(const AyarKaydi(ad: 'yedekKlasoru', deger: 'content://x'));
      expect(
        {for (final a in (await yedekVerisiOku(vt))['ayar']!) a['ad']},
        {
          'adiGizle',
          'aksamSorusu',
          'sabahOzetiSaati',
          'aksamSaati',
          'haftalikGun',
          'haftalikBakisSaati',
          'tema',
        },
      );
      expect(AyarDeposu.yedeklenenler, {
        'adiGizle',
        'sabahOzeti',
        'aksamSorusu',
        'haftalikBakis',
        'haberler',
        'sabahOzetiSaati',
        'aksamSorusuSaati',
        'haftalikBakisSaati',
        'sabahSaati',
        'oglenSaati',
        'aksamSaati',
        'geceSaati',
        'haftalikGun',
        'tema',
      });
    });

    test('yükleme telefona özel olana dokunmaz, yedekte olmayanı varsayılana '
        'döndürür', () async {
      final vt = await ornek();
      await telefonaOzelYaz(vt, gorev: 'g-plan');
      Future<Map<String, String>> ayarlar() async => {
        for (final a in await vt.select(vt.ayarlar).get()) a.ad: a.deger,
      };
      final once = await ayarlar();
      final bos = await yedekVerisiOku(ac());
      await yedekVerisiYaz(vt, {
        ...bos,
        'ayar': [
          {'ad': 'tema', 'deger': 'acik'},
          // Kötü niyetli veya eski dosya telefona özel ayarı değiştiremez.
          {'ad': 'kontrolGoruldu', 'deger': 'hayir'},
          {'ad': 'yedekKlasoru', 'deger': 'content://baska'},
        ],
      }, an: an);
      expect(await ayarlar(), {
        for (final MapEntry(:key, :value) in once.entries)
          if (!AyarDeposu.yedeklenenler.contains(key)) key: value,
        'tema': 'acik',
      });
      expect(once, contains('kontrolGoruldu'));
    });
  });

  group('eski biçimler', () {
    test('biçim 1 örneği açılır', () async {
      final (:ozet, :veri) = yedekCoz(
        File('test/features/yedek/ornekler/bicim-1.json').readAsBytesSync(),
      );
      expect((ozet.gorev, ozet.liste, ozet.etiket), (4, 2, 2));
      await yedekVerisiDenetle(veri);
      final vt = ac();
      await yedekVerisiYaz(vt, veri, an: an);
      final depo = testDeposu(vt, () => an);
      final plan = (await depo.gorev('g-plan').first)!;
      expect(
        (plan.ad, plan.tekrar!.kod, plan.liste!.ad, plan.ilerleme),
        ('Haftalık “plan”ı yap', 'hafta/2/1,3', 'İş', '1/2'),
      );
      final kira = (await depo.gorev('g-kira').first)!;
      expect(kira.tamamlanma!.toUtc().year, 2026);
      expect([for (final e in kira.etiketler) e.ad], ['fatura', 'ısınma']);
      expect((await AyarDeposu(vt).oku()).tema, TemaSecimi.koyu);
      // O zaman ortak liste yoktu.
      expect(
        {
          for (final g in await vt.select(vt.gorevler).get()) g.ortak,
          for (final l in await vt.select(vt.listeler).get()) l.ortak,
        },
        {false},
      );
      // Dosyadaki hiçbir değer yolda kaybolmaz.
      final gelen = await yedekVerisiOku(vt);
      for (final MapEntry(key: tablo, value: satirlar) in veri.entries) {
        expect(gelen[tablo], hasLength(satirlar.length), reason: tablo);
        for (final (i, s) in satirlar.indexed) {
          expect({...gelen[tablo]![i], ...s}, gelen[tablo]![i]);
        }
      }
    });

    test('biçim 2 örneği açılır, kimin yapacağı belli değildir', () async {
      final (:ozet, :veri) = yedekCoz(
        File('test/features/yedek/ornekler/bicim-2.json').readAsBytesSync(),
      );
      expect((ozet.gorev, ozet.liste, ozet.etiket), (4, 2, 2));
      await yedekVerisiDenetle(veri);
      final beklenen = await yedekVerisiOku(await ornek());
      expect(veri, {
        ...beklenen,
        'gorev': [
          for (final g in beklenen['gorev']!) {...g}..remove('yapacak'),
        ],
      });
      final vt = ac();
      await yedekVerisiYaz(vt, veri, an: an);
      expect(
        {for (final g in await vt.select(vt.gorevler).get()) g.yapacak},
        {null},
      );
    });

    test('biçim 3 örneği örnek veriyle aynıdır', () async {
      final metin = File('test/features/yedek/ornekler/bicim-3.json')
          .readAsStringSync();
      final (:ozet, :veri) = yedekCoz(utf8.encode(metin));
      expect((ozet.gorev, ozet.liste, ozet.etiket), (4, 2, 2));
      expect(veri, await yedekVerisiOku(await ornek()));
      await yedekVerisiDenetle(veri);
      expect(
        yedekYaz(veri, tur: ozet.tur, an: ozet.an, surum: ozet.surum),
        metin,
      );
    });

    test('örnek dosyanın olmayan sütunu varsayılanını alır', () async {
      final veri = await yedekVerisiOku(await ornek());
      final eskice = {
        for (final MapEntry(:key, :value) in veri.entries)
          key: [
            for (final s in value) {...s}..remove('renk'),
          ],
      };
      final vt = ac();
      await yedekVerisiYaz(vt, eskice, an: an);
      expect(
        [for (final l in await vt.select(vt.listeler).get()) l.renk],
        ['gri', 'gri'],
      );
    });
  });

  group('bozuk veri', () {
    late YedekVerisi saglam;
    setUp(() async => saglam = await yedekVerisiOku(await ornek()));

    /// [tablo]nun [sira]. satırını değiştirir; `null` değer alanı kaldırır.
    YedekVerisi degisik(String tablo, int sira, Map<String, Object?> alanlar) =>
        {
          ...saglam,
          tablo: [
            for (final (i, s) in saglam[tablo]!.indexed)
              if (i == sira)
                {...s, ...alanlar}..removeWhere((_, d) => d == null)
              else
                s,
          ],
        };
    int gorevSirasi(String kimlik) =>
        saglam['gorev']!.indexWhere((g) => g['kimlik'] == kimlik);
    YedekVerisi gorev(String kimlik, Map<String, Object?> alanlar) =>
        degisik('gorev', gorevSirasi(kimlik), alanlar);

    Map<String, YedekVerisi> bozuklar() => {
      'adı olmayan görev': gorev('g-kitap', {'ad': null}),
      'kimliği olmayan görev': gorev('g-kitap', {'kimlik': null}),
      'aynı kimlik iki kez': gorev('g-kitap', {'kimlik': 'g-plan'}),
      'olmayan listeye bağlı görev': gorev('g-plan', {'liste': 'l-yok'}),
      'olmayan göreve bağlı alt görev': degisik('alt_gorev', 0, {
        'gorev': 'g-yok',
      }),
      'olmayan etiket': degisik('gorev_etiket', 0, {'etiket': 'e-yok'}),
      'tarihsiz saat': gorev('g-kitap', {'saat': '09:00'}),
      'olmayan gün': gorev('g-cicek', {'tarih': '2026-02-30'}),
      'olmayan saat': gorev('g-plan', {'saat': '25:70'}),
      'olmayan seri saati': gorev('g-plan', {'seri_saat': '9'}),
      'bilinmeyen öncelik': gorev('g-kitap', {'oncelik': 'acil'}),
      'bilinmeyen tekrar': gorev('g-plan', {'tekrar': 'arada/1'}),
      'serisi olmayan tekrar': gorev('g-plan', {'seri': null}),
      'günü olmayan seri': gorev('g-plan', {'seri_tarih': null}),
      'tekrarı olmayan seri': gorev('g-plan', {'tekrar': null}),
      'okunmayan an': gorev('g-kira', {'tamamlanma': 'dün akşam'}),
      'sayı yerine metin': gorev('g-kitap', {'sira': 'beş'}),
      'metin yerine sayı': gorev('g-kitap', {'ad': 5}),
      'bir seride iki açık görev': gorev('g-kira', {'tamamlanma': null}),
      'bilinmeyen sütun': gorev('g-kitap', {'konum': 'ev'}),
      'bilinmeyen tablo': {...saglam, 'dosya': const []},
      'eksik tablo': {...saglam}..remove('alt_gorev'),
      'iç içe değer': gorev('g-kitap', {
        'ad': {'a': 1},
      }),
    };

    test('denetlenince bozuk sayılır', () async {
      for (final MapEntry(key: neden, value: veri) in bozuklar().entries) {
        await expectLater(
          yedekVerisiDenetle(veri),
          throwsA(
            isA<YedekHatasi>().having(
              (h) => h.sorun,
              'sorun',
              YedekSorunu.bozuk,
            ),
          ),
          reason: neden,
        );
      }
    });

    test('kimin yapacağı okunamıyorsa bozuktur', () async {
      await expectLater(
        yedekVerisiDenetle(gorev('g-kira-2', {'yapacak': 'ayse/verildi'})),
        throwsA(isA<YedekHatasi>()),
      );
    });

    test('sağlam veri denetimden geçer', () => yedekVerisiDenetle(saglam));

    test('denetlenmeden yazılmaya kalksa da hiçbir satır değişmez', () async {
      for (final MapEntry(key: neden, value: veri) in bozuklar().entries) {
        final vt = ac();
        final g = await testDeposu(vt, () => an).ekle(
          const Cozum(
            ad: 'buradaki',
            tarih: Gun(2026, 12, 26),
            saat: GunSaati(9, 0),
            tekrar: GunlukTekrar(),
            etiketler: ['x'],
          ),
        );
        await telefonaOzelYaz(vt, gorev: g.kimlik);
        final once = await butunSatirlar(vt);
        await expectLater(
          yedekVerisiYaz(vt, veri, an: an),
          throwsA(anything),
          reason: neden,
        );
        expect(await butunSatirlar(vt), once, reason: neden);
      }
    });

    test('yazarken çıkan hata görev adını taşımaz', () async {
      try {
        await yedekVerisiYaz(ac(), gorev('g-kitap', {'saat': '09:00'}), an: an);
        fail('yazıldı');
      } on Object catch (h) {
        expect('$h', isNot(contains('Kitap')));
      }
    });
  });

  group('değişiklik kaydı', () {
    Future<Set<String>> kayitlar(Veritabani vt) async => {
      for (final d in await vt.select(vt.degisiklikler).get())
        '${d.tur} ${d.kayit} ${d.alan}',
    };

    test(
      'gelen, değişen ve kalkan kayıtlar yazılır; aynı kalan yazılmaz',
      () async {
        final vt = await ornek();
        final veri = await yedekVerisiOku(vt);
        final depo = testDeposu(vt, () => an);
        await depo.guncelle('g-plan', ad: 'başka', not: '');
        await depo.etiketle('g-kira-2', ['ısınma']);
        final fazla = await depo.ekle(const Cozum(ad: 'fazla'));
        await (vt.delete(
          vt.altGorevler,
        )..where((a) => a.kimlik.equals('a-1'))).go();
        await vt.delete(vt.degisiklikler).go();

        await yedekVerisiYaz(vt, veri, an: an);
        expect(await kayitlar(vt), {
          'gorev g-plan ad',
          'gorev g-plan not',
          'gorev g-kira-2 etiketler',
          'gorev ${fazla.kimlik} ',
          'alt_gorev a-1 gorev',
          'alt_gorev a-1 ad',
          'alt_gorev a-1 sira',
        });
        // Ortak kayıt, girilecek hesapta hâlâ ortak olabilir; yedek oradaki
        // değişikliklerden eski sayılır.
        final ortak = {
          for (final tablo in ['liste', 'gorev'])
            for (final s in veri[tablo]!)
              if (s['ortak'] == 1) s['kimlik'],
        };
        expect(ortak, isNotEmpty);
        final altlar = {
          for (final a in veri['alt_gorev']!) a['kimlik']: a['gorev'],
        };
        for (final d in await vt.select(vt.degisiklikler).get()) {
          expect(
            d.zaman,
            ortak.contains(altlar[d.kayit] ?? d.kayit)
                ? olusmaAni(d.kayit)
                : an.millisecondsSinceEpoch,
            reason: '${d.kayit} ${d.alan}',
          );
        }
      },
    );

    test('aynı veri yüklenince hiçbir şey yazılmaz', () async {
      final vt = await ornek();
      await yedekVerisiYaz(vt, await yedekVerisiOku(vt), an: an);
      expect(await kayitlar(vt), isEmpty);
    });
  });
}
