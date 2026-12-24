import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Görevleri okur ve yazar. Ekranlar veritabanına yalnız buradan ulaşır.
///
/// Her yazma, değişen alanları aynı işlemde `degisiklik` tablosuna da yazar.
class GorevDeposu {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(this._vt, {required this._simdi, required this._kimlikUret});

  final Veritabani _vt;
  final DateTime Function() _simdi;
  final String Function() _kimlikUret;

  /// Çözülen cümleyi görev olarak ekler. Adı aynı olan etiket yeniden açılmaz.
  Future<Gorev> ekle(Cozum c) async {
    final ad = c.ad.trim();
    if (ad.isEmpty) throw ArgumentError('Görevin adı boş');
    _zamaniDenetle(c.tarih, c.saat);

    return await _islem(() async {
      final tekrar = c.tekrar;
      final tarih = c.tarih ?? tekrar?.ilk(Gun.an(_simdi()));
      final kayit = GorevKaydi(
        kimlik: _kimlikUret(),
        ad: ad,
        tarih: tarih,
        saat: c.saat,
        oncelik: c.oncelik,
        sira: await _yeniSira(),
        tekrar: tekrar,
        seri: tekrar == null ? null : _kimlikUret(),
        seriTarih: tekrar == null ? null : tarih,
        seriSaat: tekrar == null ? null : c.saat,
      );
      final etiketler = await _etiketleriBul(c.etiketler);
      await _yeniYaz(kayit, etiketler);
      return _gorev(kayit, etiketler, const {}, const {});
    });
  }

  /// Yeni görevi etiketleriyle yazar. Yalnız işlem içinden çağrılır.
  Future<void> _yeniYaz(GorevKaydi g, List<Etiket> etiketler) async {
    await _vt.into(_vt.gorevler).insert(g);
    for (final (i, e) in etiketler.indexed) {
      await _vt
          .into(_vt.gorevEtiketleri)
          .insert(
            GorevEtiketleriCompanion.insert(
              gorev: g.kimlik,
              etiket: e.kimlik,
              sira: i,
            ),
          );
    }
    await _kaydet('gorev', g.kimlik, [
      'ad',
      if (g.notMetni != null) 'not',
      'sira',
      if (g.tarih != null) 'tarih',
      if (g.saat != null) 'saat',
      if (g.tekrar != null) ...['tekrar', 'seri', 'seri_tarih'],
      if (g.seriSaat != null) 'seri_saat',
      if (g.oncelik != Oncelik.yok) 'oncelik',
      if (etiketler.isNotEmpty) 'etiketler',
    ]);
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

    await _islem(() async {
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
        sonuc = _tekrarsiz(yeni);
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
      await _degistir(eski, sonuc);
    });
  }

  /// Açık görevin tekrarını değiştirir; `null` kaldırır. Görevin günü yeni
  /// kurala uymuyorsa uyan ilk güne geçer, tarihsizse bugünden başlar.
  Future<void> tekrarla(String kimlik, Tekrar? tekrar) => _islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null || !_acikMi(eski) || eski.tekrar == tekrar) return;
    if (tekrar == null) {
      await _degistir(eski, _tekrarsiz(eski));
      return;
    }
    final vardi = eski.tekrar != null;
    final ilk = tekrar.ilk(eski.seriTarih ?? eski.tarih ?? Gun.an(_simdi()));
    final saat = vardi ? eski.seriSaat : eski.saat;
    // Ertelenmiş sefer, günü değişmiyorsa ertelendiği yerde kalır.
    final yerinde = ilk == eski.seriTarih;
    await _degistir(
      eski,
      eski.copyWith(
        tarih: Value(yerinde ? eski.tarih : ilk),
        saat: Value(yerinde ? eski.saat : saat),
        tekrar: Value(tekrar),
        seri: Value(eski.seri ?? _kimlikUret()),
        seriTarih: Value(ilk),
        seriSaat: Value(saat),
      ),
    );
  });

  /// Açık görevi tamamlar. Tekrarlıyorsa kayıt geçmişe geçer ve sıradaki sefer
  /// açılır; geri alınca o da kalkar. Görev açık değilse `null` döner.
  Future<GeriAlma?> tamamla(String kimlik) => _islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null || !_acikMi(eski)) return null;
    final yeni = eski.copyWith(tamamlanma: Value(_simdi().toUtc()));
    await _degistir(eski, yeni);
    return _geriAlma(eski, yeni, acilan: await _seferAc(eski));
  });

  /// [biten] görevin serisindeki sıradaki seferi açar; tekrarlamıyorsa `null`.
  /// Görevin yeni sefere geçen her şeyi burada kopyalanır.
  Future<GorevKaydi?> _seferAc(GorevKaydi biten) async {
    final seri = _seri(biten);
    if (seri == null) return null;
    final gun = seri.sonraki(_simdi());
    final sefer = biten.copyWith(
      kimlik: _kimlikUret(),
      tarih: Value(gun),
      saat: Value(seri.saat),
      seriTarih: Value(gun),
    );
    final sorgu =
        _vt.select(_vt.gorevEtiketleri).join([
            innerJoin(
              _vt.etiketler,
              _vt.etiketler.kimlik.equalsExp(_vt.gorevEtiketleri.etiket),
            ),
          ])
          ..where(_vt.gorevEtiketleri.gorev.equals(biten.kimlik))
          ..orderBy([OrderingTerm.asc(_vt.gorevEtiketleri.sira)]);
    await _yeniYaz(sefer, [
      for (final s in await sorgu.get()) _etiket(s.readTable(_vt.etiketler)),
    ]);
    return sefer;
  }

  /// Hiç başlanmamış seferi bütünüyle kaldırır; geriye yalnız silindi bilgisi
  /// kalır, çöp kutusuna düşmez.
  Future<void> _seferiKaldir(String kimlik) async {
    await (_vt.delete(
      _vt.hatirlatmalar,
    )..where((h) => h.gorev.equals(kimlik))).go();
    await (_vt.delete(
      _vt.gorevEtiketleri,
    )..where((e) => e.gorev.equals(kimlik))).go();
    await (_vt.delete(
      _vt.gorevler,
    )..where((g) => g.kimlik.equals(kimlik))).go();
    await _kaydet('gorev', kimlik, ['silinme']);
  }

  /// Açık görevi şu andan bir saat sonraya alır; görevin eski saatine bakmaz.
  Future<GeriAlma?> birSaatErtele(String kimlik) => _eylem(kimlik, (g) {
    if (!_acikMi(g)) return null;
    final an = _simdi().add(const Duration(hours: 1));
    return g.copyWith(
      tarih: Value(Gun.an(an)),
      saat: Value(GunSaati(an.hour, an.minute)),
    );
  });

  /// Açık görevi bugünün ertesine alır, saatini korur. Görev zaten yarınsa
  /// `null` döner.
  Future<GeriAlma?> yarinaAl(String kimlik) => _eylem(kimlik, (g) {
    if (!_acikMi(g)) return null;
    final simdi = _simdi();
    return g.copyWith(
      tarih: Value(Gun.an(simdi).ekle(1)),
      saat: Value(_gorev(g, const [], const {}, const {}).yarinSaati(simdi)),
    );
  });

  /// Görevi çöp kutusuna atar; kayıt veritabanında kalır. Tekrarlıyorsa seri
  /// de durur: yeni sefer açılmaz.
  Future<GeriAlma?> sil(String kimlik) => _eylem(
    kimlik,
    (g) =>
        g.silinme == null ? g.copyWith(silinme: Value(_simdi().toUtc())) : null,
  );

  /// [an] için Bugün ekranı; görevler değiştikçe yenilenir.
  Stream<BugunListesi> bugun(DateTime an) => _izle(
    _vt.gorevler.tarih.isSmallerOrEqualValue(Gun.an(an).iso) & _acik,
    [OrderingTerm.asc(_vt.gorevler.sira)],
  ).map((gorevler) => bugunListesi(gorevler, an));

  /// [an]'ın gününde biten işler ve yarının açık işleri.
  Stream<GunOzeti> gunOzeti(DateTime an) {
    final g = _vt.gorevler;
    final bas = DateTime(an.year, an.month, an.day).toUtc();
    final son = DateTime(an.year, an.month, an.day + 1).toUtc();
    final hepsi = g.kimlik.count();
    final biten = g.kimlik.count(
      filter:
          g.silinme.isNull() &
          g.tamamlanma.isBiggerOrEqualValue(bas) &
          g.tamamlanma.isSmallerThanValue(son),
    );
    final yarin = g.kimlik.count(
      filter: _acik & g.tarih.equalsValue(Gun.an(an).ekle(1)),
    );
    return (_vt.selectOnly(
      g,
    )..addColumns([hepsi, biten, yarin])).watchSingle().map(
      (s) => (
        ilk: s.read(hepsi) == 0,
        biten: s.read(biten)!,
        yarin: s.read(yarin)!,
      ),
    );
  }

  /// Tarihi olmayan açık görevler, yeni eklenen üstte.
  Stream<List<Gorev>> gelenKutusu() => _izle(
    _vt.gorevler.tarih.isNull() & _acik,
    [OrderingTerm.desc(_vt.gorevler.sira)],
  );

  /// Tek görev; yoksa veya silindiyse `null`.
  Stream<Gorev?> gorev(String kimlik) => _izle(
    _vt.gorevler.kimlik.equals(kimlik) & _vt.gorevler.silinme.isNull(),
    const [],
  ).map((gorevler) => gorevler.firstOrNull);

  /// Görev duruyor mu; çöp kutusundaki sayılmaz.
  Future<bool> varMi(String kimlik) async {
    final g = await _oku(kimlik);
    return g != null && g.silinme == null;
  }

  /// Saati olan açık görev var mı.
  Stream<bool> saatliVar() {
    final sayi = _vt.gorevler.kimlik.count(
      filter:
          _acik &
          (_vt.gorevler.saat.isNotNull() | _vt.gorevler.seriSaat.isNotNull()),
    );
    return (_vt.selectOnly(
      _vt.gorevler,
    )..addColumns([sayi])).watchSingle().map((s) => s.read(sayi)! > 0);
  }

  /// Saatli açık görevler; tekrarlayan görev her zamanı için bir kez. Dünden
  /// eskilerin hatırlatması çoktan bitmiştir. Tekrarlayanda gelecek zamanların
  /// kurulacak üçünden sonra biri daha verilir ki planlayıcı devamı olduğunu
  /// bilsin.
  Future<List<Hatirlatilacak>> hatirlatilacaklar() async {
    final simdi = _simdi();
    final dun = Gun.an(simdi).ekle(-1);
    final enErken = DateTime(dun.yil, dun.ay, dun.gun);
    final sorgu = _vt.select(_vt.gorevler)
      ..where(
        (g) =>
            _acik &
            (g.saat.isNotNull() & g.tarih.isBiggerOrEqualValue(dun.iso) |
                g.seriSaat.isNotNull()),
      )
      ..orderBy([(g) => OrderingTerm.asc(g.sira)]);
    return [
      for (final g in await sorgu.get())
        for (final an in _zamanlar(g, enErken, simdi))
          (kimlik: g.kimlik, ad: g.ad, an: an),
    ];
  }

  /// Bütün etiketler, Türkçe alfabe sırasıyla.
  Stream<List<Etiket>> etiketler() => _vt
      .select(_vt.etiketler)
      .watch()
      .map(
        (kayitlar) =>
            [for (final e in kayitlar) _etiket(e)]
              ..sort((a, b) => turkceSirala(a.ad, b.ad)),
      );

  Expression<bool> get _acik =>
      _vt.gorevler.tamamlanma.isNull() & _vt.gorevler.silinme.isNull();

  /// Koşula uyan görevler, etiketleriyle birlikte.
  Stream<List<Gorev>> _izle(
    Expression<bool> kosul,
    List<OrderingTerm> siralama,
  ) {
    final sorgu =
        _vt.select(_vt.gorevler).join([
            leftOuterJoin(
              _vt.gorevEtiketleri,
              _vt.gorevEtiketleri.gorev.equalsExp(_vt.gorevler.kimlik),
            ),
            leftOuterJoin(
              _vt.etiketler,
              _vt.etiketler.kimlik.equalsExp(_vt.gorevEtiketleri.etiket),
            ),
            leftOuterJoin(
              _vt.hatirlatmalar,
              _vt.hatirlatmalar.gorev.equalsExp(_vt.gorevler.kimlik),
            ),
          ])
          ..where(kosul)
          ..orderBy([...siralama, OrderingTerm.asc(_vt.gorevEtiketleri.sira)]);

    return sorgu.watch().map((satirlar) {
      final kayitlar =
          <
            String,
            (GorevKaydi, Map<String, Etiket>, Map<DateTime, Set<int>>)
          >{};
      for (final satir in satirlar) {
        final g = satir.readTable(_vt.gorevler);
        final (_, etiketler, kurulular) = kayitlar.putIfAbsent(
          g.kimlik,
          () => (g, {}, {}),
        );
        final e = satir.readTableOrNull(_vt.etiketler);
        if (e != null) etiketler[e.kimlik] ??= _etiket(e);
        final h = satir.readTableOrNull(_vt.hatirlatmalar);
        if (h != null) {
          (kurulular[h.gorevAni.toLocal()] ??= {}).add(h.sira);
        }
      }
      return [
        for (final (g, etiketler, kurulular) in kayitlar.values)
          _gorev(
            g,
            [...etiketler.values],
            kurulular[_an(g)] ?? const {},
            {
              for (final MapEntry(key: an, value: siralar) in kurulular.entries)
                if (_sonrakiMi(g, an)) an: siralar,
            },
          ),
      ];
    });
  }

  /// Adları verilen etiketler, aynı sırayla; olmayanı açar.
  Future<List<Etiket>> _etiketleriBul(List<String> adlar) async {
    if (adlar.isEmpty) return const [];
    // SQLite "İ" ile "i"yi eşleştiremez; karşılaştırma Türkçe kurallarla.
    final bilinen = {
      for (final e in await _vt.select(_vt.etiketler).get())
        kucult(e.ad): _etiket(e),
    };
    final sonuc = <String, Etiket>{};
    for (final ad in adlar) {
      final anahtar = kucult(ad);
      sonuc[anahtar] ??= bilinen[anahtar] ?? await _etiketAc(ad);
    }
    return sonuc.values.toList();
  }

  Future<Etiket> _etiketAc(String ad) async {
    final kayit = await _vt
        .into(_vt.etiketler)
        .insertReturning(
          EtiketlerCompanion.insert(kimlik: _kimlikUret(), ad: ad),
        );
    await _kaydet('etiket', kayit.kimlik, ['ad']);
    return _etiket(kayit);
  }

  Future<int> _yeniSira() async {
    final enBuyuk = _vt.gorevler.sira.max();
    final sorgu = _vt.selectOnly(_vt.gorevler)..addColumns([enBuyuk]);
    return ((await sorgu.getSingle()).read(enBuyuk) ?? 0) + 1;
  }

  /// Görevi [uygula] ile değiştirir ve geri alma işlevini verir. [uygula]
  /// `null` dönerse veya hiçbir alan değişmezse sonuç `null` olur; böylece art
  /// arda iki dokunuş bir kez sayılır.
  Future<GeriAlma?> _eylem(
    String kimlik,
    GorevKaydi? Function(GorevKaydi) uygula,
  ) => _islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null) return null;
    final yeni = uygula(eski);
    if (yeni == null || !await _degistir(eski, yeni)) return null;
    return _geriAlma(eski, yeni);
  });

  /// [yeni] hâlini [eski] hâline döndüren, bir kez çalışan işlev; bu sırada
  /// açılmış sefer varsa ([acilan]) onu kaldırır. Görevin durumu bu arada başka
  /// yoldan değiştiyse veya açılan sefere dokunulduysa hiçbir şey yapmaz.
  GeriAlma _geriAlma(GorevKaydi eski, GorevKaydi yeni, {GorevKaydi? acilan}) {
    var alindi = false;
    return () async {
      if (alindi) return;
      alindi = true;
      try {
        await _islem(() async {
          final simdiki = await _oku(yeni.kimlik);
          if (simdiki == null || _durum(simdiki) != _durum(yeni)) return;
          if (acilan != null) {
            if (await _oku(acilan.kimlik) != acilan) return;
            await _seferiKaldir(acilan.kimlik);
          }
          await _degistir(
            simdiki,
            simdiki.copyWith(
              tarih: Value(eski.tarih),
              saat: Value(eski.saat),
              tamamlanma: Value(eski.tamamlanma),
              silinme: Value(eski.silinme),
            ),
          );
        });
      } on Object {
        alindi = false;
        rethrow;
      }
    };
  }

  Future<GorevKaydi?> _oku(String kimlik) => (_vt.select(
    _vt.gorevler,
  )..where((g) => g.kimlik.equals(kimlik))).getSingleOrNull();

  /// [yap] işlevini tek işlemde çalıştırır. Veritabanının hatası yazılan
  /// değerleri de taşır; görev metni günlüğe düşmesin diye yerine
  /// [KayitHatasi] atılır.
  Future<T> _islem<T>(Future<T> Function() yap) async {
    try {
      return await _vt.transaction(yap);
    } on Object catch (e, iz) {
      Error.throwWithStackTrace(KayitHatasi._(e), iz);
    }
  }

  /// Farklı alanları yazar ve kaydeder; hiç fark yoksa `false` döner. Yalnız
  /// işlem içinden çağrılır.
  Future<bool> _degistir(GorevKaydi eski, GorevKaydi yeni) async {
    final alanlar = [
      if (yeni.ad != eski.ad) 'ad',
      if (yeni.notMetni != eski.notMetni) 'not',
      if (yeni.tarih != eski.tarih) 'tarih',
      if (yeni.saat != eski.saat) 'saat',
      if (yeni.tamamlanma != eski.tamamlanma) 'tamamlanma',
      if (yeni.silinme != eski.silinme) 'silinme',
      if (yeni.tekrar != eski.tekrar) 'tekrar',
      if (yeni.seri != eski.seri) 'seri',
      if (yeni.seriTarih != eski.seriTarih) 'seri_tarih',
      if (yeni.seriSaat != eski.seriSaat) 'seri_saat',
    ];
    if (alanlar.isEmpty) return false;
    await _vt.update(_vt.gorevler).replace(yeni);
    await _kaydet('gorev', eski.kimlik, alanlar);
    return true;
  }

  /// Yalnız işlem içinden çağrılır.
  Future<void> _kaydet(String tur, String kayit, List<String> alanlar) async {
    final an = _simdi().toUtc();
    for (final alan in alanlar) {
      await _vt
          .into(_vt.degisiklikler)
          .insert(
            DegisikliklerCompanion.insert(
              tur: tur,
              kayit: kayit,
              alan: alan,
              an: an,
            ),
          );
    }
  }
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

GorevKaydi _tekrarsiz(GorevKaydi g) => g.copyWith(
  tekrar: const Value(null),
  seri: const Value(null),
  seriTarih: const Value(null),
  seriSaat: const Value(null),
);

bool _acikMi(GorevKaydi g) => g.tamamlanma == null && g.silinme == null;

/// Eylemlerin değiştirdiği alanlar.
(Gun?, GunSaati?, DateTime?, DateTime?) _durum(GorevKaydi g) =>
    (g.tarih, g.saat, g.tamamlanma, g.silinme);

void _zamaniDenetle(Gun? tarih, GunSaati? saat) {
  if (tarih == null && saat != null) throw ArgumentError('Tarihsiz saat');
}

String? _bossaYok(String s) => s.trim().isEmpty ? null : s.trim();

Etiket _etiket(EtiketKaydi e) =>
    Etiket(kimlik: e.kimlik, ad: e.ad, renk: e.renk);

Gorev _gorev(
  GorevKaydi g,
  List<Etiket> etiketler,
  Set<int> hatirlatmalar,
  Map<DateTime, Set<int>> sonrakiHatirlatmalar,
) => Gorev(
  kimlik: g.kimlik,
  ad: g.ad,
  not: g.notMetni,
  tarih: g.tarih,
  saat: g.saat,
  oncelik: g.oncelik,
  etiketler: List.unmodifiable(etiketler),
  hatirlatmalar: Set.unmodifiable(hatirlatmalar),
  seri: _seri(g),
  sonrakiHatirlatmalar: Map.unmodifiable(sonrakiHatirlatmalar),
);

/// Yazma başarısız oldu. Yalnız hatanın türünü ve SQLite kodunu taşır.
final class KayitHatasi implements Exception {
  new _(Object neden)
    : tur = '${neden.runtimeType}',
      kod = RegExp(r'SqliteException\((\d+)\)').firstMatch('$neden')?[1];

  /// Asıl hatanın türü.
  final String tur;

  /// SQLite'ın genişletilmiş hata kodu.
  final String? kod;

  @override
  String toString() => 'KayitHatasi($tur, ${kod ?? 'kodsuz'})';
}
