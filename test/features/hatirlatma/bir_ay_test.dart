import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

/// Hatırlatma gelince yapılan.
enum _Gun {
  /// Hatırlatma gelince bildirimden biter.
  tamamla,

  /// Bir saat ertelenir, yeniden hatırlatınca biter.
  birSaat,

  /// Yarına alınır.
  yarin,

  /// Dokunulmaz, uygulama da açılmaz.
  dokunma,

  /// Üç hatırlatma da kaçar, iki saat sonra uygulamadan biter.
  gec,

  /// Biter, geri alınır, yine biter.
  geriAl,

  /// Uygulamadan iki gün sonraya alınır.
  baskaZaman,

  /// Bitmez; yalnız uygulama açılır.
  ac,
}

/// Bir görevin aylarını, uygulama yalnız bildirim düğmesiyle veya elle
/// açılınca çalışacak biçimde yürütür.
class _Ay {
  new(this.tekrar, this.saat) {
    depo = testDeposu(vt, () => an);
    kurucu = HatirlatmaKurucu(vt, depo, telefon, simdi: () => an);
  }

  final Tekrar tekrar;
  final GunSaati saat;

  final vt = Veritabani(NativeDatabase.memory());
  final telefon = SahteTelefon();
  late final GorevDeposu depo;
  late final HatirlatmaKurucu kurucu;
  DateTime an = DateTime(2026, 12, 24, 8);

  /// Görevin hatırlattığı günler.
  final hatirlatan = <Gun>{};

  /// "Mim’i bir kez aç" geldi mi.
  bool acIstedi = false;

  Future<void> basla() async {
    await ritimKapat(vt);
    await depo.ekle(
      Cozum(
        ad: 'ilaç',
        tarih: tekrar.ilk(Gun.an(an)),
        saat: saat,
        tekrar: tekrar,
      ),
    );
    await kurucu.kur();
    await denetle();
  }

  Future<GorevKaydi> acik() async => [
    for (final g in await vt.select(vt.gorevler).get())
      if (g.tamamlanma == null) g,
  ].single;

  /// Kurulu ilk hatırlatmanın anı.
  DateTime? get siradaki {
    final anlar = [
      for (final b in telefon.kurulu.values)
        if (b.tur == BildirimTuru.gorev) b.an,
    ]..sort();
    return anlar.firstOrNull;
  }

  void ilerle(DateTime yeni) {
    for (final b in telefon.kurulu.values) {
      if (b.an.isAfter(yeni)) continue;
      if (b.tur == BildirimTuru.gorev) hatirlatan.add(isGunu(b.an));
      if (b.tur == BildirimTuru.uygulamayiAc) acIstedi = true;
    }
    an = yeni;
    telefon.gelsin(an);
  }

  Future<void> bas(BildirimEylemi e) async {
    final k = (await acik()).kimlik;
    await eylemiUygula(depo, (tur: BildirimTuru.gorev, gorev: k, eylem: e));
    await kurucu.kur();
  }

  Future<void> yap(_Gun ne) async {
    switch (ne) {
      case _Gun.tamamla:
        await bas(BildirimEylemi.tamamla);
      case _Gun.birSaat:
        await bas(BildirimEylemi.birSaat);
        expect(siradaki, an.add(const Duration(hours: 1)));
        ilerle(siradaki!);
        await bas(BildirimEylemi.tamamla);
      case _Gun.yarin:
        await bas(BildirimEylemi.yarin);
        // Hatırlatan zamanın saati; seri başka saate ertelenmiş olabilir.
        expect(
          siradaki,
          Gun.an(an).ekle(1).saatte(GunSaati(an.hour, an.minute)),
        );
      case _Gun.dokunma:
        return;
      case _Gun.gec:
        ilerle(an.add(const Duration(hours: 2)));
        await depo.tamamla((await acik()).kimlik);
        await kurucu.kur();
      case _Gun.geriAl:
        final once = await acik();
        final geri = await depo.tamamla(once.kimlik);
        await kurucu.kur();
        await geri!();
        await kurucu.kur();
        expect(await acik(), once);
        await bas(BildirimEylemi.tamamla);
      case _Gun.baskaZaman:
        await depo.guncelle(
          (await acik()).kimlik,
          zaman: (Gun.an(an).ekle(2), const GunSaati(12, 0)),
          erteleme: true,
        );
        await kurucu.kur();
        expect(siradaki, Gun.an(an).ekle(2).saatte(const GunSaati(12, 0)));
      case _Gun.ac:
        await kurucu.kur();
    }
    await denetle();
  }

  /// Seri her adımda sağlamdır: tek açık sefer, kendi saati, kurulu bir
  /// sonraki hatırlatma, ileri giden günler.
  Future<void> denetle() async {
    final g = await acik();
    expect(g.tekrar, tekrar);
    expect(g.seriSaat, saat);
    if (tekrar is! BitinceTekrar) {
      expect(tekrar.ilk(g.seriTarih!), g.seriTarih, reason: 'düzen bozuldu');
    }
    expect(siradaki, isNotNull, reason: '$an: sonraki hatırlatma yok');
    expect(siradaki!.isAfter(an), isTrue);

    final hepsi = await vt.select(vt.gorevler).get();
    expect({for (final g in hepsi) g.seri}, hasLength(1));
    final gunler = [for (final g in hepsi) g.seriTarih!];
    for (var i = 1; i < gunler.length; i++) {
      expect(gunler[i].compareTo(gunler[i - 1]), greaterThan(0));
    }
    // Ekranda en çok bir bildirim durur; "Mim’i bir kez aç" da kalkmıştır.
    expect(telefon.ekranda.length, lessThanOrEqualTo(1));
  }

  /// Kurulu hatırlatmalar geldikçe [plan]'ı sırayla uygular.
  Future<void> yuru(Iterable<_Gun> plan) async {
    for (final ne in plan) {
      final ilk = siradaki;
      if (ilk == null) fail('$an: $ne öncesinde hatırlatma kalmadı');
      ilerle(ilk);
      await yap(ne);
      // Dokunulmayan günün öteki iki hatırlatması da gelip geçer.
      if (ne == _Gun.dokunma || ne == _Gun.ac) {
        ilerle(ilk.add(const Duration(hours: 3)));
      }
    }
  }
}

void main() {
  const dokuz = GunSaati(9, 0);
  const gece = GunSaati(23, 50);

  Future<_Ay> ay(Tekrar tekrar, GunSaati saat) async {
    final a = _Ay(tekrar, saat);
    addTearDown(a.vt.close);
    await a.basla();
    return a;
  }

  for (final saat in [dokuz, gece]) {
    test('günlük ${saat.metin}: ertelenen, kaçan ve biten bir ay', () async {
      final a = await ay(const GunlukTekrar(), saat);
      await a.yuru(const [
        _Gun.tamamla, // 24
        _Gun.birSaat, // 25
        _Gun.yarin, // 26
        _Gun.tamamla, // 27
        _Gun.dokunma, // 28
        _Gun.dokunma, // 29
        _Gun.tamamla, // 30
        _Gun.gec, // 31
        _Gun.geriAl, // 1
        _Gun.dokunma, // 2
        _Gun.birSaat, // 3
        _Gun.yarin, // 4
        _Gun.yarin, // 5
        _Gun.dokunma, // 6
        _Gun.gec, // 7
        _Gun.ac, // 8
        _Gun.dokunma, // 9
        _Gun.yarin, // 10
        _Gun.birSaat, // 11
        _Gun.geriAl, // 12
        _Gun.dokunma, // 13
        _Gun.dokunma, // 14
        _Gun.ac, // 15
        _Gun.dokunma, // 16
        _Gun.tamamla, // 17
        _Gun.gec, // 18
        _Gun.yarin, // 19
        _Gun.gec, // 20
        _Gun.dokunma, // 21
        _Gun.geriAl, // 22
        _Gun.tamamla, // 23
      ]);

      // Her gün hatırlattı; hiçbir gün atlanmadı, hiçbiri yinelenmedi.
      const ilk = Gun(2026, 12, 24);
      expect(a.hatirlatan, {for (var i = 0; i < 31; i++) ilk.ekle(i)});
      final son = await a.acik();
      expect((son.tarih, son.saat), (const Gun(2027, 1, 24), saat));
      // Biten 15 sefer geçmiştedir; kaçanlar birikmedi.
      expect(await a.vt.select(a.vt.gorevler).get(), hasLength(16));
    });
  }

  test('üç gün dokunulmazsa dördüncüden önce uygulamayı açtırır', () async {
    final a = await ay(const GunlukTekrar(), dokuz);
    await a.yuru([_Gun.dokunma, _Gun.dokunma, _Gun.dokunma]);
    expect(a.siradaki, isNull);
    expect(a.acIstedi, isTrue);
    // Açılınca kaldığı yerden sürer.
    await a.yap(_Gun.ac);
    expect(a.siradaki, DateTime(2026, 12, 27, 9));
    expect(a.hatirlatan, hasLength(3));
  });

  for (final (ad, tekrar) in [
    ('haftalık', HaftalikTekrar(const [1])),
    ('iki günlü', HaftalikTekrar(const [2, 5], 2)),
    ('ayın 31’i', const AylikTekrar(31)),
    ('ayın son günü', const AylikTekrar.sonGun()),
    ('üç günde bir', const GunlukTekrar(3)),
    ('bitince 3 gün sonra', const BitinceTekrar(TekrarBirimi.gun, 3)),
  ]) {
    test('$ad: aynı işler, seri kopmaz', () async {
      final a = await ay(tekrar, dokuz);
      await a.yuru(const [
        _Gun.tamamla,
        _Gun.birSaat,
        _Gun.yarin,
        _Gun.tamamla,
        _Gun.gec,
        _Gun.geriAl,
        _Gun.baskaZaman,
        _Gun.birSaat,
        _Gun.yarin,
        _Gun.yarin,
        _Gun.gec,
        _Gun.tamamla,
      ]);
      final son = await a.acik();
      expect(son.tarih, son.seriTarih);
    });
  }

  test('rastgele iki yüz günde hiçbir kural kopmaz', () async {
    // "Bitince" seferi bitmeden yeniden hatırlatmaz; açılmayan iş bekler.
    for (final (tohum, tekrar) in const [
      GunlukTekrar(),
      GunlukTekrar(3),
      HaftalikTekrar.isGunu,
      AylikTekrar(31),
    ].indexed) {
      for (final saat in [dokuz, gece, const GunSaati(0, 30)]) {
        final a = await ay(tekrar, saat);
        final rastgele = Random(tohum * 100 + saat.saat);
        var susma = 0;
        await a.yuru([
          for (var i = 0; i < 200; i++)
            () {
              var ne = _Gun.values[rastgele.nextInt(_Gun.values.length)];
              susma = ne == _Gun.dokunma ? susma + 1 : 0;
              if (susma == 3) {
                susma = 0;
                ne = _Gun.ac;
              }
              return ne;
            }(),
        ]);
      }
    }
  });
}
