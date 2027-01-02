import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gonderilen_hal.dart';
import 'package:mim/features/gorev/data/tasima.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/hatirlatma/domain/ritim.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Görevleri okur ve yazar. Ekranlar veritabanına yalnız depolardan ulaşır.
class GorevDeposu extends Depo {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(super.vt, {required super.simdi, required super.kimlikUret});

  /// Çözülen cümleyi görev olarak ekler. Adı aynı olan etiket yeniden açılmaz.
  Future<Gorev> ekle(Cozum c) async {
    final ad = c.ad.trim();
    if (ad.isEmpty) throw ArgumentError('Görevin adı boş');
    _zamaniDenetle(c.tarih, c.saat);

    return await islem(() async {
      final tekrar = c.tekrar;
      final tarih = c.tarih ?? tekrar?.ilk(Gun.an(simdi()));
      final kayit = GorevKaydi(
        kimlik: kimlikUret(),
        ad: ad,
        tarih: tarih,
        saat: c.saat,
        oncelik: c.oncelik,
        liste: await _varsa(c.liste),
        sira: await _yeniSira(),
        tekrar: tekrar,
        seri: tekrar == null ? null : kimlikUret(),
        seriTarih: tekrar == null ? null : tarih,
        seriSaat: tekrar == null ? null : c.saat,
        ortak: false,
        yapacak: await _yapacak(c.kim),
      );
      final etiketler = await _etiketleriBul(c.etiketler);
      final ortakta = await _yeniYaz((
        kayit: kayit,
        etiketler: etiketler,
        altlar: const [],
      ));
      if (ortakta) await vt.haliSakla(kayit.kimlik, null);
      return _gorev(kayit, etiketler: etiketler);
    });
  }

  /// Yeni görevi etiketleri ve alt görevleriyle yazar; ortak listedeyse
  /// `true`. Yalnız işlem içinden çağrılır.
  Future<bool> _yeniYaz(_Butun yeni) async {
    final (:kayit, :etiketler, :altlar) = yeni;
    final ortak = await vt.listeOrtakMi(kayit.liste);
    final g = kayit.copyWith(
      ortak: ortak,
      yapacak: Value(ortak ? kayit.yapacak : null),
    );
    await vt.into(vt.gorevler).insert(g);
    await _etiketleriYaz(g.kimlik, etiketler);
    await kaydet('gorev', g.kimlik, [
      'ad',
      if (g.notMetni != null) 'not_metni',
      'sira',
      if (g.tarih != null) 'tarih',
      if (g.saat != null) 'saat',
      if (g.tekrar != null) ...['tekrar', 'seri', 'seri_tarih'],
      if (g.seriSaat != null) 'seri_saat',
      if (g.oncelik != Oncelik.yok) 'oncelik',
      if (g.liste != null) 'liste',
      if (etiketler.isNotEmpty) 'etiketler',
      if (g.yapacak != null) 'yapacak',
    ]);
    for (final a in altlar) {
      await vt.into(vt.altGorevler).insert(a);
      await kaydet('alt_gorev', a.kimlik, ['gorev', 'ad', 'sira']);
    }
    return ortak;
  }

  Future<void> _etiketleriYaz(String gorev, List<Etiket> etiketler) async {
    for (final (i, e) in etiketler.indexed) {
      await vt
          .into(vt.gorevEtiketleri)
          .insert(
            GorevEtiketleriCompanion.insert(
              gorev: gorev,
              etiket: e.kimlik,
              sira: i,
            ),
          );
    }
  }

  /// Görevi listeye koyar; `null` listeden çıkarır. Liste bu arada silindiyse
  /// görev listesiz kalır.
  Future<void> listeyeTasi(String kimlik, String? liste) =>
      _alanDegistir(kimlik, (g) async {
        return g.copyWith(liste: Value(await _varsa(liste)));
      });

  /// Görevin önceliğini değiştirir.
  Future<void> oncelikVer(String kimlik, Oncelik oncelik) =>
      _alanDegistir(kimlik, (g) async => g.copyWith(oncelik: oncelik));

  /// Ortak işi kimin yapacağını seçer; `null` belli değil demektir. Kendini
  /// seçen, ona verilmiş işi almış olur. Öbür kişi daha katılmadıysa bir şey
  /// yapmaz.
  Future<void> yapacakSec(String kimlik, Kisi? kim) =>
      _alanDegistir(kimlik, (g) async {
        final yeni = await _yapacak(kim);
        if (yeni == null && kim != null) return g;
        final eski = g.yapacak;
        if (yeni?.uye != eski?.uye || yeni == null) {
          return g.copyWith(yapacak: Value(yeni));
        }
        return kim == Kisi.ben ? _alinmis(g) : g;
      });

  /// Bana verilmiş açık işe "Aldım" der; değilse bir şey yapmaz.
  Future<void> aldim(String kimlik) => _alanDegistir(kimlik, (g) async {
    final ben = (await vt.select(vt.ortakliklar).getSingleOrNull())?.uye;
    return ben != null && g.yapacak?.uye == ben && _acikMi(g) ? _alinmis(g) : g;
  });

  /// Bildirimin düğmesine basıldı. Bildirim işten önce gelmiş olabilir; o zaman
  /// basış saklanır, iş eşitlenince [bekleyenleriAl] uygular.
  Future<void> dugme(String kimlik, BildirimEylemi eylem) =>
      vt.transaction(() async {
        final geldi = eylem == BildirimEylemi.aldim
            ? (await banaVerilenler()).contains(kimlik)
            : await _oku(kimlik) != null;
        if (geldi) {
          await _uygula(kimlik, eylem);
          return;
        }
        final o = await vt.select(vt.ortakliklar).getSingleOrNull();
        if (o?.alan == null) return;
        await vt
            .into(vt.ayarlar)
            .insertOnConflictUpdate(
              AyarKaydi(
                ad: '$_bekleyenDugme${eylem.name}/$kimlik',
                deger: '${simdi().millisecondsSinceEpoch}',
              ),
            );
      });

  /// Değişen bir şey olduysa `true`.
  Future<bool> _uygula(String kimlik, BildirimEylemi eylem) async {
    switch (eylem) {
      case BildirimEylemi.tamamla:
        return await tamamla(kimlik) != null;
      case BildirimEylemi.birSaat:
        return await birSaatErtele(kimlik) != null;
      case BildirimEylemi.yarin:
        return await yarinaAl(kimlik) != null;
      case BildirimEylemi.aldim:
        final verildi = (await banaVerilenler()).contains(kimlik);
        await aldim(kimlik);
        return verildi;
    }
  }

  static const _bekleyenDugme = 'dugme/';

  /// Saklanan basışlar, basılma sırasıyla.
  Future<List<({String gorev, BildirimEylemi eylem, DateTime an})>>
  _bekleyenDugmeler() async => [
    for (final a in await (vt.select(
      vt.ayarlar,
    )..where((a) => a.ad.like('$_bekleyenDugme%'))).get())
      if (a.ad.split('/') case [_, final eylem, final gorev])
        (
          gorev: gorev,
          eylem: BildirimEylemi.values.byName(eylem),
          an: DateTime.fromMillisecondsSinceEpoch(int.parse(a.deger)),
        ),
  ]..sort((a, b) => a.an.compareTo(b.an));

  /// Saklanan basış var mı.
  Future<bool> bekleyenDugmeVar() async =>
      (await _bekleyenDugmeler()).isNotEmpty;

  /// Her şey okundu: saklanan basışları, basıldıkları anda yapılmış gibi
  /// uygular ve unutur. Değişen iş varsa `true`.
  Future<bool> bekleyenleriAl() => vt.transaction(() async {
    var degisti = false;
    for (final (:gorev, :eylem, :an) in await _bekleyenDugmeler()) {
      final oAn = GorevDeposu(vt, simdi: () => an, kimlikUret: kimlikUret);
      degisti = await oAn._uygula(gorev, eylem) || degisti;
    }
    await (vt.delete(
      vt.ayarlar,
    )..where((a) => a.ad.like('$_bekleyenDugme%'))).go();
    return degisti;
  });

  /// Bu telefonda bitirilen, silinen veya ertelenen, ama daha gönderilmeyen
  /// işler.
  Future<Set<String>> kararVerilenler() async {
    final sorgu = vt.select(vt.degisiklikler)
      ..where(
        (d) =>
            d.bekliyor &
            d.tur.equals('gorev') &
            d.alan.isIn(const ['tamamlanma', 'silinme', 'zaman']),
      );
    return {
      for (final d in await sorgu.get()) d.kayit,
      for (final b in await _bekleyenDugmeler())
        if (b.eylem == BildirimEylemi.tamamla) b.gorev,
    };
  }

  static GorevKaydi _alinmis(GorevKaydi g) => switch (g.yapacak) {
    Yapacak(:final uye, hal: YapacakHali.verildi) => g.copyWith(
      yapacak: Value(Yapacak(uye, YapacakHali.alindi)),
    ),
    _ => g,
  };

  /// [kim]in işi yeni üstlendiği hâli; iki kişi yoksa `null`.
  Future<Yapacak?> _yapacak(Kisi? kim) async {
    if (kim == null) return null;
    final o = await vt.select(vt.ortakliklar).getSingleOrNull();
    final ben = o?.uye ?? '';
    final karsi = o?.karsiUye ?? '';
    if (ben.isEmpty || karsi.isEmpty) return null;
    return switch (kim) {
      Kisi.ben => Yapacak(ben, YapacakHali.kendi),
      Kisi.karsi => Yapacak(karsi, YapacakHali.verildi),
    };
  }

  Future<void> _alanDegistir(
    String kimlik,
    Future<GorevKaydi> Function(GorevKaydi) uygula,
  ) => islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null || eski.silinme != null) return;
    await gorevDegistir(eski, await uygula(eski));
  });

  /// Görevin etiketlerini [adlar] yapar; kayıtlı olmayanı açar.
  Future<void> etiketle(String kimlik, List<String> adlar) => islem(() async {
    final g = await _oku(kimlik);
    if (g == null || g.silinme != null) return;
    final eski = await _etiketleri(g.kimlik);
    final yeni = await _etiketleriBul(adlar);
    if (listEquals(
      [for (final e in eski) e.kimlik],
      [for (final e in yeni) e.kimlik],
    )) {
      return;
    }
    await (vt.delete(
      vt.gorevEtiketleri,
    )..where((e) => e.gorev.equals(g.kimlik))).go();
    await _etiketleriYaz(g.kimlik, yeni);
    await kaydet('gorev', g.kimlik, ['etiketler']);
  });

  /// Görevin etiketleri, sırasıyla.
  Future<List<Etiket>> _etiketleri(String gorev) async {
    final sorgu =
        vt.select(vt.gorevEtiketleri).join([
            innerJoin(
              vt.etiketler,
              vt.etiketler.kimlik.equalsExp(vt.gorevEtiketleri.etiket),
            ),
          ])
          ..where(vt.gorevEtiketleri.gorev.equals(gorev))
          ..orderBy([OrderingTerm.asc(vt.gorevEtiketleri.sira)]);
    return [
      for (final s in await sorgu.get())
        etiketKaydindan(s.readTable(vt.etiketler)),
    ];
  }

  /// Liste duruyorsa kimliği, silindiyse `null`.
  Future<String?> _varsa(String? liste) async {
    if (liste == null) return null;
    final kayit = await (vt.select(
      vt.listeler,
    )..where((l) => l.kimlik.equals(liste))).getSingleOrNull();
    return kayit?.kimlik;
  }

  /// Verilen alanları değiştirir. Boş [ad] eski adı korur, boş [not] notu
  /// siler; [zaman] tarihi ve saati birlikte değiştirir.
  ///
  /// Tekrarlayan görevde [erteleme] yalnız bu seferi kaydırır. Değilse yeni
  /// saat serinin de saatidir; yeni gün ise aralıklı tekrarın ("3 günde bir")
  /// düzenini kaydırır, ötekilerde yalnız bu seferi. Tarih kalkınca tekrar da
  /// kalkar.
  Future<void> guncelle(
    String kimlik, {
    String? ad,
    String? not,
    (Gun?, GunSaati?)? zaman,
    bool erteleme = false,
  }) async {
    if (zaman case (final tarih, final saat)) _zamaniDenetle(tarih, saat);

    await islem(() async {
      final eski = await _oku(kimlik);
      if (eski == null || eski.silinme != null) return;

      final yeniAd = ad?.trim() ?? '';
      final yeniNot = not == null ? eski.notMetni : _bossaYok(not);
      final (tarih, saat) = zaman ?? (eski.tarih, eski.saat);
      final yeni = eski.copyWith(
        ad: yeniAd.isEmpty ? eski.ad : yeniAd,
        notMetni: Value(yeniNot),
        tarih: Value(tarih),
        saat: Value(saat),
      );
      final GorevKaydi sonuc;
      if (eski.tekrar == null || zaman == null) {
        sonuc = yeni;
      } else if (tarih == null) {
        sonuc = yeni.tekrarsiz;
      } else if (erteleme) {
        sonuc = yeni;
      } else {
        final kayar =
            eski.tekrar!.aralik > 1 && tarih.compareTo(eski.seriTarih!) > 0;
        sonuc = yeni.copyWith(
          seriTarih: Value(kayar ? tarih : eski.seriTarih),
          seriSaat: Value(saat == eski.saat ? eski.seriSaat : saat),
        );
      }
      await gorevDegistir(eski, sonuc);
    });
  }

  /// Açık görevin tekrarını değiştirir; `null` kaldırır. Görevin günü yeni
  /// kurala uymuyorsa uyan ilk güne geçer, tarihsizse bugünden başlar.
  Future<void> tekrarla(String kimlik, Tekrar? tekrar) => islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null || !_acikMi(eski) || eski.tekrar == tekrar) return;
    if (tekrar == null) {
      await gorevDegistir(eski, eski.tekrarsiz);
      return;
    }
    final vardi = eski.tekrar != null;
    final ilk = tekrar.ilk(eski.seriTarih ?? eski.tarih ?? Gun.an(simdi()));
    final saat = vardi ? eski.seriSaat : eski.saat;
    // Ertelenmiş sefer, günü değişmiyorsa ertelendiği yerde kalır.
    final yerinde = ilk == eski.seriTarih;
    await gorevDegistir(
      eski,
      eski.copyWith(
        tarih: Value(yerinde ? eski.tarih : ilk),
        saat: Value(yerinde ? eski.saat : saat),
        tekrar: Value(tekrar),
        seri: Value(eski.seri ?? kimlikUret()),
        seriTarih: Value(ilk),
        seriSaat: Value(saat),
      ),
    );
  });

  /// Açık görevi ve açık alt görevlerini tamamlar. Tekrarlıyorsa kayıt geçmişe
  /// geçer ve sıradaki sefer açılır; geri alınca o da kalkar. Görev açık
  /// değilse `null` döner.
  Future<GeriAlma?> tamamla(String kimlik) => islem(() async {
    final eski = await _butun(kimlik);
    if (eski == null || !_acikMi(eski.kayit)) return null;
    final an = simdi().toUtc();
    final yeni = eski.kayit.copyWith(tamamlanma: Value(an));
    await gorevDegistir(eski.kayit, yeni);
    await _altlariIsaretle([
      for (final a in eski.altlar)
        if (a.tamamlanma == null) a,
    ], an);
    return _geriAlma(eski.kayit, yeni, acilan: await _seferAc(eski));
  });

  /// Bitmiş görevi, onunla bitmiş alt görevleriyle yeniden açar. Görev bitmiş
  /// değilse `null` döner.
  ///
  /// Bir serinin tek açık görevi olur: görev serinin son seferiyse ve yerine
  /// açılan sefere dokunulmadıysa o sefer kalkar. Değilse açılan görev seriden
  /// ayrılır; seri kaldığı yerden sürer.
  Future<GeriAlma?> yenidenAc(String kimlik) => islem(() async {
    final once = await _butun(kimlik);
    final bitis = once?.kayit.tamamlanma;
    if (once == null || bitis == null || once.kayit.silinme != null) {
      return null;
    }
    final sonraki = await _dokunulmamisSonraki(once);
    if (sonraki != null) await gorevKaldir(sonraki.kayit.kimlik);
    final acik = once.kayit.copyWith(tamamlanma: const Value(null));
    await _altlariIsaretle([
      for (final a in once.altlar)
        if (a.tamamlanma == bitis) a,
    ], null);
    await gorevDegistir(once.kayit, sonraki == null ? acik.tekrarsiz : acik);

    final sonra = await _butun(kimlik);
    return birKez(() async {
      final simdiki = await _butun(kimlik);
      if (simdiki == null || !_ayniMi(simdiki, sonra!)) return;
      // Kalkan seferi başka telefon geri getirmiş olabilir.
      if (sonraki != null && await _oku(sonraki.kayit.kimlik) != null) return;
      final acilan = {
        for (final (i, a) in once.altlar.indexed)
          if (a.tamamlanma == bitis) i,
      };
      await _altlariIsaretle([
        for (final (i, a) in simdiki.altlar.indexed)
          if (acilan.contains(i)) a,
      ], bitis);
      await gorevDegistir(
        simdiki.kayit,
        once.kayit.copyWith(kimlik: simdiki.kayit.kimlik),
      );
      if (sonraki != null) await _yeniYaz(sonraki);
    });
  });

  /// [biten] tamamlanınca açılmış ve o günden beri hiç değişmemiş sefer.
  Future<_Butun?> _dokunulmamisSonraki(_Butun biten) async {
    final seri = _seri(biten.kayit);
    if (seri == null) return null;
    final aciklar =
        await (vt.select(vt.gorevler)..where(
              (g) =>
                  g.seri.equals(seri.kimlik) &
                  g.tamamlanma.isNull() &
                  g.silinme.isNull(),
            ))
            .get();
    if (aciklar.length != 1) return null;
    final acik = aciklar.single;
    final sonraki = (await _butun(acik.kimlik))!;
    final beklenen = _sonrakiSefer(
      biten,
      seri.sonraki(biten.kayit.tamamlanma!.toLocal()),
    );
    // Kimlikler dışında her şey aynıysa dokunulmamıştır.
    var i = 0;
    final kopya = (
      // Liste bu arada ortak olduysa açık sefer de olmuştur.
      kayit: beklenen.kayit.copyWith(kimlik: acik.kimlik, ortak: acik.ortak),
      etiketler: beklenen.etiketler,
      altlar: [
        for (final a in beklenen.altlar)
          a.copyWith(
            gorev: acik.kimlik,
            kimlik: sonraki.altlar.elementAtOrNull(i++)?.kimlik,
          ),
      ],
    );
    return _ayniMi(sonraki, kopya) ? sonraki : null;
  }

  /// [biten] görevin serisindeki sıradaki seferi açar; tekrarlamıyorsa `null`.
  Future<_Butun?> _seferAc(_Butun biten) async {
    final seri = _seri(biten.kayit);
    if (seri == null) return null;
    final taslak = _sonrakiSefer(biten, seri.sonraki(simdi()));
    final kimlik = await _bosKimlik(
      vt.gorevler,
      vt.gorevler.kimlik,
      seri.kimlik,
      biten.kayit.kimlik,
    );
    final sefer = (
      kayit: taslak.kayit.copyWith(kimlik: kimlik),
      etiketler: taslak.etiketler,
      altlar: [
        for (final a in taslak.altlar)
          a.copyWith(
            gorev: kimlik,
            kimlik: await _bosKimlik(
              vt.altGorevler,
              vt.altGorevler.kimlik,
              seri.kimlik,
              a.kimlik,
            ),
          ),
      ],
    );
    await _yeniYaz(sefer);
    return sefer;
  }

  /// [biten]den sonraki kimlik; o sefer zaten varsa ondan sonraki.
  Future<String> _bosKimlik(
    TableInfo<Table, Object?> tablo,
    GeneratedColumn<String> sutun,
    String seri,
    String biten,
  ) async {
    var kimlik = sonrakiKimlik(seri, biten);
    while (await (vt.selectOnly(tablo)
              ..addColumns([sutun])
              ..where(sutun.equals(kimlik)))
            .getSingleOrNull() !=
        null) {
      kimlik = sonrakiKimlik(seri, kimlik);
    }
    return kimlik;
  }

  /// [gun] gününün seferi, kimlikleri henüz [biten]inkiler. Görevin yeni sefere
  /// geçen her şeyi burada kopyalanır; alt görevler işaretsizdir.
  _Butun _sonrakiSefer(_Butun biten, Gun gun) => (
    kayit: biten.kayit.copyWith(
      tarih: Value(gun),
      saat: Value(biten.kayit.seriSaat),
      seriTarih: Value(gun),
      tamamlanma: const Value(null),
    ),
    etiketler: biten.etiketler,
    altlar: [
      for (final a in biten.altlar) a.copyWith(tamamlanma: const Value(null)),
    ],
  );

  Future<void> _altlariIsaretle(
    List<AltGorevKaydi> altlar,
    DateTime? tamamlanma,
  ) async {
    for (final a in altlar) {
      await vt
          .update(vt.altGorevler)
          .replace(a.copyWith(tamamlanma: Value(tamamlanma)));
      await kaydet('alt_gorev', a.kimlik, ['tamamlanma']);
    }
  }

  /// Görev, etiketleri ve alt görevleriyle.
  Future<_Butun?> _butun(String kimlik) async {
    final kayit = await _oku(kimlik);
    if (kayit == null) return null;
    return (
      kayit: kayit,
      etiketler: await _etiketleri(kayit.kimlik),
      altlar: await _altlari(kayit.kimlik),
    );
  }

  Future<List<AltGorevKaydi>> _altlari(String gorev) =>
      (vt.select(vt.altGorevler)
            ..where((a) => a.gorev.equals(gorev))
            ..orderBy([
              (a) => OrderingTerm.asc(a.sira),
              (a) => OrderingTerm.asc(a.kimlik),
            ]))
          .get();

  /// Açık görevi şu andan bir saat sonraya alır; görevin eski saatine bakmaz.
  Future<GeriAlma?> birSaatErtele(String kimlik) => _eylem(kimlik, (g) {
    if (!_acikMi(g)) return null;
    final an = simdi().add(const Duration(hours: 1));
    return g.copyWith(
      tarih: Value(Gun.an(an)),
      saat: Value(GunSaati(an.hour, an.minute)),
    );
  });

  /// Açık görevi bugünün ertesine alır, saatini korur. Görev zaten yarınsa
  /// `null` döner.
  Future<GeriAlma?> yarinaAl(String kimlik) => _eylem(kimlik, (g) {
    if (!_acikMi(g)) return null;
    final an = simdi();
    return g.copyWith(
      tarih: Value(Gun.an(an).ekle(1)),
      saat: Value(_gorev(g).yarinSaati(an)),
    );
  });

  /// Görevi çöp kutusuna atar; kayıt veritabanında kalır. Tekrarlıyorsa seri
  /// de durur: yeni sefer açılmaz.
  Future<GeriAlma?> sil(String kimlik) => _eylem(
    kimlik,
    (g) =>
        g.silinme == null ? g.copyWith(silinme: Value(simdi().toUtc())) : null,
  );

  /// [an] için Bugün ekranı; görevler değiştikçe yenilenir.
  Stream<BugunListesi> bugun(DateTime an) => _izle(
    vt.gorevler.tarih.isSmallerOrEqualValue(Gun.an(an).iso) & _acik & _banaAit,
    _eklenme,
  ).map((gorevler) => bugunListesi(gorevler, an));

  /// [bugun]den sonraki günlerin açık görevleri, eklenme sırasıyla.
  Stream<List<Gorev>> yaklasan(Gun bugun) => _izle(
    vt.gorevler.tarih.isBiggerThanValue(bugun.iso) & _acik & _banaAit,
    _eklenme,
  );

  /// Listenin açık görevleri, eklenme sırasıyla.
  Stream<List<Gorev>> listedekiler(String liste) =>
      _izle(vt.gorevler.liste.equals(liste) & _acik, _eklenme);

  /// Etiketin açık görevleri, eklenme sırasıyla. Görevlerin öteki etiketleri de
  /// okunur.
  Stream<List<Gorev>> etikettekiler(String etiket) => _izle(
    vt.gorevler.kimlik.isInQuery(
          vt.selectOnly(vt.gorevEtiketleri)
            ..addColumns([vt.gorevEtiketleri.gorev])
            ..where(vt.gorevEtiketleri.etiket.equals(etiket)),
        ) &
        _acik,
    _eklenme,
  );

  /// Silinmemiş bütün görevler, eklenme sırasıyla.
  Stream<List<Gorev>> hepsi() => _izle(vt.gorevler.silinme.isNull(), _eklenme);

  /// Bitmiş görevler, yeni bitenden eskiye.
  Stream<List<Gorev>> tamamlananlar() => _izle(
    vt.gorevler.tamamlanma.isNotNull() & vt.gorevler.silinme.isNull(),
    [OrderingTerm.desc(vt.gorevler.tamamlanma), ..._yeniUstte],
  );

  /// [an]'ın gününde biten işler ve yarının açık işleri.
  Stream<GunOzeti> gunOzeti(DateTime an) {
    final g = vt.gorevler;
    final bas = DateTime(an.year, an.month, an.day).toUtc();
    final son = DateTime(an.year, an.month, an.day + 1).toUtc();
    final hepsi = g.kimlik.count();
    final biten = g.kimlik.count(
      filter:
          g.silinme.isNull() &
          _banaAit &
          g.tamamlanma.isBiggerOrEqualValue(bas) &
          g.tamamlanma.isSmallerThanValue(son),
    );
    final yarin = g.kimlik.count(
      filter: _acik & _banaAit & g.tarih.equalsValue(Gun.an(an).ekle(1)),
    );
    return (vt.selectOnly(
      g,
    )..addColumns([hepsi, biten, yarin])).watchSingle().map(
      (s) => (
        ilk: s.read(hepsi) == 0,
        biten: s.read(biten)!,
        yarin: s.read(yarin)!,
      ),
    );
  }

  /// Ne tarihi ne de listesi olan açık görevler, yeni eklenen üstte.
  Stream<List<Gorev>> gelenKutusu() => _izle(
    vt.gorevler.tarih.isNull() & vt.gorevler.liste.isNull() & _acik,
    _yeniUstte,
  );

  /// Bütün tarihsiz açık görevler: önce listesizler, sonra liste sırasıyla;
  /// içlerinde yeni eklenen üstte.
  Stream<List<Gorev>> tarihsizler() =>
      _izle(vt.gorevler.tarih.isNull() & _acik & _banaAit, [
        OrderingTerm.asc(vt.listeler.sira),
        OrderingTerm.asc(vt.listeler.kimlik),
        ..._yeniUstte,
      ]);

  /// Tek görev; yoksa veya silindiyse `null`. Kişisele dönüp kimlik değiştiren
  /// iş eski kimliğiyle de izlenir.
  Stream<Gorev?> gorev(String kimlik) => _izle(
    _gosterilen(kimlik),
    const [],
  ).asyncMap((gorevler) => gorevler.firstOrNull ?? _donmus(kimlik));

  Expression<bool> _gosterilen(String kimlik) =>
      vt.gorevler.kimlik.equals(kimlik) & vt.gorevler.silinme.isNull();

  Future<Gorev?> _donmus(String kimlik) async {
    final yeni = await guncelKimlik(kimlik);
    if (yeni == null || yeni == kimlik) return null;
    return _topla(await _sorgu(_gosterilen(yeni), const []).get()).firstOrNull;
  }

  /// [kimlik]teki işin bugünkü kimliği; iş yoksa `null`.
  Future<String?> guncelKimlik(String kimlik) async =>
      (await _oku(kimlik))?.kimlik;

  /// Görev duruyor mu; çöp kutusundaki sayılmaz.
  Future<bool> varMi(String kimlik) async {
    final g = await _oku(kimlik);
    return g != null && g.silinme == null;
  }

  /// Açık görev sayısı; tekrarlayan görev bir kez sayılır.
  Stream<int> acikSayisi() {
    final sayi = vt.gorevler.kimlik.count(filter: _acik);
    return (vt.selectOnly(
      vt.gorevler,
    )..addColumns([sayi])).watchSingle().map((s) => s.read(sayi)!);
  }

  /// Bugüne kadar yazılan görev sayısı: biten ve silinen de sayılır,
  /// tekrarlayan görev bir kez.
  Stream<int> yazilanSayisi() {
    final sayi = coalesce([vt.gorevler.seri, vt.gorevler.kimlik])
        .count(distinct: true);
    return (vt.selectOnly(
      vt.gorevler,
    )..addColumns([sayi])).watchSingle().map((s) => s.read(sayi)!);
  }

  /// Saati olan açık görev var mı.
  Stream<bool> saatliVar() {
    final sayi = vt.gorevler.kimlik.count(
      filter:
          _acik &
          (vt.gorevler.saat.isNotNull() | vt.gorevler.seriSaat.isNotNull()),
    );
    return (vt.selectOnly(
      vt.gorevler,
    )..addColumns([sayi])).watchSingle().map((s) => s.read(sayi)! > 0);
  }

  /// Saatli açık görevler; tekrarlayan görev her zamanı için bir kez. Dünden
  /// eskilerin hatırlatması çoktan bitmiştir. Tekrarlayanda gelecek zamanların
  /// kurulacak üçünden sonra biri daha verilir ki planlayıcı devamı olduğunu
  /// bilsin.
  Future<List<Hatirlatilacak>> hatirlatilacaklar() async {
    final an = simdi();
    final dun = Gun.an(an).ekle(-1);
    final enErken = DateTime(dun.yil, dun.ay, dun.gun);
    final sorgu = vt.select(vt.gorevler)
      ..where(
        (g) =>
            _acik &
            _banaAit &
            (g.saat.isNotNull() & g.tarih.isBiggerOrEqualValue(dun.iso) |
                g.seriSaat.isNotNull()),
      )
      ..orderBy([for (final o in _eklenme) (_) => o]);
    return [
      for (final g in await sorgu.get())
        for (final zaman in _zamanlar(g, enErken, an))
          (kimlik: g.kimlik, ad: g.ad, an: zaman),
    ];
  }

  /// Karşıdakinin bana verdiği, daha "Aldım" demediğim açık işler.
  Future<Set<String>> banaVerilenler() async {
    final uye = (await vt.select(vt.ortakliklar).getSingleOrNull())?.uye;
    if (uye == null) return const {};
    final verildi = Yapacak(uye, YapacakHali.verildi);
    final sorgu = vt.select(vt.gorevler)
      ..where((g) => _acik & g.yapacak.equalsValue(verildi));
    return {for (final g in await sorgu.get()) g.kimlik};
  }

  /// İş açık mı ve bu telefonda hatırlatır mı.
  Future<bool> bende(String kimlik) async =>
      (await (vt.select(
            vt.gorevler,
          )..where((g) => g.kimlik.equals(kimlik) & _acik & _banaAit)).get())
          .isNotEmpty;

  /// Günü [once]den önce olan açık görevler, eklenme sırasıyla; widget'ın özeti
  /// bunlardan hesaplanır.
  Future<List<Gorev>> tarihliler({required Gun once}) async => _topla(
    await _sorgu(
      vt.gorevler.tarih.isSmallerThanValue(once.iso) & _acik & _banaAit,
      _eklenme,
    ).get(),
  );

  /// Bütün açık işler; günlük bildirimler bunlardan hesaplanır.
  Future<List<AcikIs>> acikIsler() async => [
    for (final g in await (vt.select(
      vt.gorevler,
    )..where((_) => _acik & _banaAit)).get())
      (ad: g.ad, tarih: g.tarih, saat: g.saat, seri: _seri(g)),
  ];

  /// Sırası eşit olanlarda kimliğe bakılır; iki telefon aynı sırayı gösterir.
  List<OrderingTerm> get _eklenme => [
    OrderingTerm.asc(vt.gorevler.sira),
    OrderingTerm.asc(vt.gorevler.kimlik),
  ];

  List<OrderingTerm> get _yeniUstte => [
    OrderingTerm.desc(vt.gorevler.sira),
    OrderingTerm.desc(vt.gorevler.kimlik),
  ];

  Expression<bool> get _acik =>
      vt.gorevler.tamamlanma.isNull() & vt.gorevler.silinme.isNull();

  /// Karşıdakinin yapacağı belli olmayan işler. Kimde olduğu bilinemeyen iş
  /// ikisine de görünür.
  Expression<bool> get _banaAit => CustomExpression<bool>(
    '("gorev"."yapacak" IS NULL OR NOT EXISTS (SELECT 1 FROM ortaklik o '
    "WHERE o.karsi_uye <> '' "
    "AND \"gorev\".\"yapacak\" LIKE o.karsi_uye || '/%'))",
    watchedTables: [vt.ortakliklar],
  );

  /// Son hâli karşıdakinin telefonuna daha ulaşmadı mı.
  late final Expression<bool> _ulasmadi = CustomExpression<bool>(
    'CASE WHEN "gorev"."yapacak" IS NULL THEN 0 ELSE '
    'EXISTS (SELECT 1 FROM ulasma u WHERE u.gorev = "gorev"."kimlik") '
    'OR EXISTS (SELECT 1 FROM degisiklik d WHERE d.ortak = 1 '
    'AND d.kayit = "gorev"."kimlik" AND d.bekliyor = 1 '
    "AND d.alan IN ('yapacak', 'zaman')) END",
    watchedTables: [vt.ulasmalar, vt.degisiklikler],
  );

  /// Koşula uyan görevler; listesi, etiketleri ve alt görevleriyle.
  Stream<List<Gorev>> _izle(
    Expression<bool> kosul,
    List<OrderingTerm> siralama,
  ) => _sorgu(kosul, siralama).watch().map(_topla);

  Selectable<TypedResult> _sorgu(
    Expression<bool> kosul,
    List<OrderingTerm> siralama,
  ) =>
      vt.select(vt.gorevler).join([
          leftOuterJoin(
            vt.listeler,
            vt.listeler.kimlik.equalsExp(vt.gorevler.liste),
          ),
          leftOuterJoin(
            vt.gorevEtiketleri,
            vt.gorevEtiketleri.gorev.equalsExp(vt.gorevler.kimlik),
          ),
          leftOuterJoin(
            vt.etiketler,
            vt.etiketler.kimlik.equalsExp(vt.gorevEtiketleri.etiket),
          ),
          leftOuterJoin(
            vt.altGorevler,
            vt.altGorevler.gorev.equalsExp(vt.gorevler.kimlik),
          ),
          leftOuterJoin(
            vt.hatirlatmalar,
            vt.hatirlatmalar.gorev.equalsExp(vt.gorevler.kimlik),
          ),
          leftOuterJoin(vt.ortakliklar, vt.gorevler.yapacak.isNotNull()),
        ])
        ..addColumns([_ulasmadi])
        ..where(kosul)
        ..orderBy([
          ...siralama,
          OrderingTerm.asc(vt.gorevEtiketleri.sira),
          OrderingTerm.asc(vt.altGorevler.sira),
          OrderingTerm.asc(vt.altGorevler.kimlik),
        ]);

  /// Satırları görev başına birleştirir.
  List<Gorev> _topla(List<TypedResult> satirlar) {
    final gorevler = <String, _Okunan>{};
    for (final satir in satirlar) {
      final g = satir.readTable(vt.gorevler);
      final o = gorevler.putIfAbsent(
        g.kimlik,
        () => _Okunan(
          g,
          satir.readTableOrNull(vt.listeler),
          _kimde(
            g,
            satir.readTableOrNull(vt.ortakliklar),
            ulasmadi: satir.read(_ulasmadi)!,
          ),
        ),
      );
      final e = satir.readTableOrNull(vt.etiketler);
      if (e != null) o.etiketler[e.kimlik] ??= etiketKaydindan(e);
      final a = satir.readTableOrNull(vt.altGorevler);
      if (a != null) {
        o.altlar[a.kimlik] ??= AltGorev(
          kimlik: a.kimlik,
          ad: a.ad,
          tamam: a.tamamlanma != null,
        );
      }
      final h = satir.readTableOrNull(vt.hatirlatmalar);
      if (h != null) {
        (o.kurulular[h.gorevAni.toLocal()] ??= {}).add(h.sira);
      }
    }
    return [for (final o in gorevler.values) o.gorev];
  }

  /// Adları verilen etiketler, aynı sırayla; olmayanı açar.
  Future<List<Etiket>> _etiketleriBul(List<String> adlar) async {
    if (adlar.isEmpty) return const [];
    // SQLite "İ" ile "i"yi eşleştiremez; karşılaştırma Türkçe kurallarla.
    final bilinen = {
      for (final e in await vt.select(vt.etiketler).get())
        kucult(e.ad): etiketKaydindan(e),
    };
    final sonuc = <String, Etiket>{};
    for (final ad in adlar) {
      final anahtar = kucult(ad);
      sonuc[anahtar] ??= bilinen[anahtar] ?? await _etiketAc(ad);
    }
    return sonuc.values.toList();
  }

  Future<Etiket> _etiketAc(String ad) async {
    final kayit = await vt
        .into(vt.etiketler)
        .insertReturning(
          EtiketlerCompanion.insert(kimlik: kimlikUret(), ad: ad),
        );
    await kaydet('etiket', kayit.kimlik, ['ad']);
    return etiketKaydindan(kayit);
  }

  Future<int> _yeniSira() async {
    final enBuyuk = vt.gorevler.sira.max();
    final sorgu = vt.selectOnly(vt.gorevler)..addColumns([enBuyuk]);
    return ((await sorgu.getSingle()).read(enBuyuk) ?? 0) + 1;
  }

  /// Görevi [uygula] ile değiştirir ve geri alma işlevini verir. [uygula]
  /// `null` dönerse veya hiçbir alan değişmezse sonuç `null` olur; böylece art
  /// arda iki dokunuş bir kez sayılır.
  Future<GeriAlma?> _eylem(
    String kimlik,
    GorevKaydi? Function(GorevKaydi) uygula,
  ) => islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null) return null;
    final istenen = uygula(eski);
    if (istenen == null) return null;
    final yeni = await gorevDegistir(eski, istenen);
    return yeni == null ? null : _geriAlma(eski, yeni);
  });

  /// [yeni] hâlini [eski] hâline döndüren, bir kez çalışan işlev; bu sırada
  /// açılmış sefer varsa ([acilan]) onu kaldırır. Görevin durumu bu arada başka
  /// yoldan değiştiyse veya açılan sefere dokunulduysa hiçbir şey yapmaz.
  GeriAlma _geriAlma(GorevKaydi eski, GorevKaydi yeni, {_Butun? acilan}) =>
      birKez(() async {
        final simdiki = await _oku(yeni.kimlik);
        if (simdiki == null || _durum(simdiki) != _durum(yeni)) return;
        if (acilan != null) {
          final duran = await _butun(acilan.kayit.kimlik);
          if (duran == null || !_ayniMi(duran, acilan)) return;
          await gorevKaldir(acilan.kayit.kimlik);
        }
        await gorevDegistir(
          simdiki,
          simdiki.copyWith(
            tarih: Value(eski.tarih),
            saat: Value(eski.saat),
            tamamlanma: Value(eski.tamamlanma),
            silinme: Value(eski.silinme),
          ),
        );
        if (eski.tamamlanma == yeni.tamamlanma) return;
        // Görevle aynı anda biten alt görevler yeniden açılır.
        await _altlariIsaretle([
          for (final a in await _altlari(yeni.kimlik))
            if (a.tamamlanma == yeni.tamamlanma) a,
        ], null);
      });

  Future<GorevKaydi?> _oku(String kimlik) => gorevBul(kimlik);
}

/// Tarih ve saat birlikte; saatsiz görevde `null`.
DateTime? _an(GorevKaydi g) => g.saat == null ? null : g.tarih!.saatte(g.saat!);

Seri? _seri(GorevKaydi g) => switch (g) {
  GorevKaydi(:final tekrar?, :final seri?, :final seriTarih?) => Seri(
    kimlik: seri,
    tekrar: tekrar,
    tarih: seriTarih,
    saat: g.seriSaat,
  ),
  _ => null,
};

/// [an], görevin serisinde bu seferden sonraki bir zaman mı. Kuralı veya saati
/// değişen serinin eski zamanları sayılmaz.
bool _sonrakiMi(GorevKaydi g, DateTime an) =>
    _seri(g)
        ?.sonrakiler(sonra: _seferAni(g), enErken: an)
        .firstOrNull
        ?.isAtSameMomentAs(an) ??
    false;

/// Görevin ve serisinin [enErken] anından önce olmayan zamanları; gelecekte en
/// çok [tekrarZamani] ve bir tane daha.
Iterable<DateTime> _zamanlar(
  GorevKaydi g,
  DateTime enErken,
  DateTime simdi,
) sync* {
  final an = _an(g);
  final sonrakiler = _seri(g)
      ?.sonrakiler(sonra: _seferAni(g), enErken: enErken);
  var gelecek = 0;
  for (final z in [?an].followedBy(sonrakiler ?? const [])) {
    if (z.isBefore(enErken)) continue;
    yield z;
    if (z.isAfter(simdi) && ++gelecek > tekrarZamani) return;
  }
}

/// Seferin anı; saatsizse gününün sonu.
DateTime _seferAni(GorevKaydi g) =>
    _an(g) ?? g.tarih!.saatte(const GunSaati(23, 59));

Kimde? _kimde(GorevKaydi g, OrtaklikKaydi? o, {required bool ulasmadi}) {
  final y = g.yapacak;
  if (y == null || o == null) return null;
  if (y.uye == o.uye) {
    return y.hal == YapacakHali.verildi ? Kimde.sendeVerildi : Kimde.sende;
  }
  if (y.uye != o.karsiUye) return null;
  if (ulasmadi) return Kimde.ondaUlasmadi;
  return y.hal == YapacakHali.verildi ? Kimde.onda : Kimde.ondaAldi;
}

bool _acikMi(GorevKaydi g) => g.tamamlanma == null && g.silinme == null;

/// Eylemlerin değiştirdiği alanlar.
(Gun?, GunSaati?, DateTime?, DateTime?) _durum(GorevKaydi g) =>
    (g.tarih, g.saat, g.tamamlanma, g.silinme);

void _zamaniDenetle(Gun? tarih, GunSaati? saat) {
  if (tarih == null && saat != null) throw ArgumentError('Tarihsiz saat');
}

String? _bossaYok(String s) => s.trim().isEmpty ? null : s.trim();

/// Kayıttan etiket.
Etiket etiketKaydindan(EtiketKaydi e) =>
    Etiket(kimlik: e.kimlik, ad: e.ad, renk: Renk.adla(e.renk));

/// Kayıttan liste.
Liste listeKaydindan(ListeKaydi l) =>
    Liste(kimlik: l.kimlik, ad: l.ad, renk: Renk.adla(l.renk), ortak: l.ortak);

/// Görev, etiketleri ve alt görevleriyle; ikisi de sırasındadır.
typedef _Butun = ({
  GorevKaydi kayit,
  List<Etiket> etiketler,
  List<AltGorevKaydi> altlar,
});

bool _ayniMi(_Butun a, _Butun b) =>
    a.kayit == b.kayit &&
    listEquals(
      [for (final e in a.etiketler) e.kimlik],
      [for (final e in b.etiketler) e.kimlik],
    ) &&
    listEquals(a.altlar, b.altlar);

/// Satır satır okunan görev; bir görevin etiketi, alt görevi ve hatırlatması
/// çoksa satırı da çoktur.
class _Okunan {
  new(this.kayit, this.liste, this.kimde);

  final GorevKaydi kayit;
  final ListeKaydi? liste;
  final Kimde? kimde;
  final etiketler = <String, Etiket>{};
  final altlar = <String, AltGorev>{};
  final kurulular = <DateTime, Set<int>>{};

  Gorev get gorev => _gorev(
    kayit,
    liste: liste,
    etiketler: [...etiketler.values],
    altGorevler: [...altlar.values],
    hatirlatmalar: kurulular[_an(kayit)] ?? const {},
    sonrakiHatirlatmalar: {
      for (final MapEntry(key: an, value: siralar) in kurulular.entries)
        if (_sonrakiMi(kayit, an)) an: siralar,
    },
    kimde: kimde,
  );
}

Gorev _gorev(
  GorevKaydi g, {
  ListeKaydi? liste,
  List<Etiket> etiketler = const [],
  List<AltGorev> altGorevler = const [],
  Set<int> hatirlatmalar = const {},
  Map<DateTime, Set<int>> sonrakiHatirlatmalar = const {},
  Kimde? kimde,
}) => Gorev(
  kimlik: g.kimlik,
  ad: g.ad,
  not: g.notMetni,
  tarih: g.tarih,
  saat: g.saat,
  oncelik: g.oncelik,
  liste: liste == null ? null : listeKaydindan(liste),
  etiketler: List.unmodifiable(etiketler),
  altGorevler: List.unmodifiable(altGorevler),
  tamamlanma: g.tamamlanma?.toLocal(),
  hatirlatmalar: Set.unmodifiable(hatirlatmalar),
  seri: _seri(g),
  sonrakiHatirlatmalar: Map.unmodifiable(sonrakiHatirlatmalar),
  kimde: kimde,
);
