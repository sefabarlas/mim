import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/oncelik.dart';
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
      final kimlik = _kimlikUret();
      await _vt
          .into(_vt.gorevler)
          .insert(
            GorevlerCompanion.insert(
              kimlik: kimlik,
              ad: ad,
              tarih: Value(c.tarih),
              saat: Value(c.saat),
              oncelik: c.oncelik,
              sira: await _yeniSira(),
            ),
          );
      final etiketler = await _etiketleriBul(c.etiketler);
      for (final (i, e) in etiketler.indexed) {
        await _vt
            .into(_vt.gorevEtiketleri)
            .insert(
              GorevEtiketleriCompanion.insert(
                gorev: kimlik,
                etiket: e.kimlik,
                sira: i,
              ),
            );
      }
      await _kaydet('gorev', kimlik, [
        'ad',
        'sira',
        if (c.tarih != null) 'tarih',
        if (c.saat != null) 'saat',
        if (c.oncelik != Oncelik.yok) 'oncelik',
        if (etiketler.isNotEmpty) 'etiketler',
      ]);
      return Gorev(
        kimlik: kimlik,
        ad: ad,
        tarih: c.tarih,
        saat: c.saat,
        oncelik: c.oncelik,
        etiketler: etiketler,
      );
    });
  }

  /// Verilen alanları değiştirir. Boş [ad] eski adı korur, boş [not] notu
  /// siler; [zaman] tarihi ve saati birlikte değiştirir.
  Future<void> guncelle(
    String kimlik, {
    String? ad,
    String? not,
    (Gun?, GunSaati?)? zaman,
  }) async {
    if (zaman case (final tarih, final saat)) _zamaniDenetle(tarih, saat);

    await _islem(() async {
      final eski = await _oku(kimlik);
      if (eski == null || eski.silinme != null) return;

      final yeniAd = ad?.trim() ?? '';
      final yeniNot = not == null ? eski.notMetni : _bossaYok(not);
      final (tarih, saat) = zaman ?? (eski.tarih, eski.saat);
      await _degistir(
        eski,
        eski.copyWith(
          ad: yeniAd.isEmpty ? eski.ad : yeniAd,
          notMetni: Value(yeniNot),
          tarih: Value(tarih),
          saat: Value(saat),
        ),
      );
    });
  }

  /// Açık görevi tamamlar. Görev açık değilse `null` döner.
  Future<GeriAlma?> tamamla(String kimlik) => _eylem(
    kimlik,
    (g) => _acikMi(g) ? g.copyWith(tamamlanma: Value(_simdi().toUtc())) : null,
  );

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
  Future<GeriAlma?> yarinaAl(String kimlik) => _eylem(
    kimlik,
    (g) =>
        _acikMi(g) ? g.copyWith(tarih: Value(Gun.an(_simdi()).ekle(1))) : null,
  );

  /// Görevi çöp kutusuna atar; kayıt veritabanında kalır.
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
      filter: _acik & _vt.gorevler.saat.isNotNull(),
    );
    return (_vt.selectOnly(
      _vt.gorevler,
    )..addColumns([sayi])).watchSingle().map((s) => s.read(sayi)! > 0);
  }

  /// Saatli açık görevler. Dünden eskilerin hatırlatması çoktan bitmiştir.
  Future<List<Hatirlatilacak>> hatirlatilacaklar() async {
    final dun = Gun.an(_simdi()).ekle(-1);
    final sorgu = _vt.select(_vt.gorevler)
      ..where(
        (g) =>
            _acik & g.saat.isNotNull() & g.tarih.isBiggerOrEqualValue(dun.iso),
      )
      ..orderBy([(g) => OrderingTerm.asc(g.sira)]);
    return [
      for (final g in await sorgu.get())
        (kimlik: g.kimlik, ad: g.ad, an: _an(g)!),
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
      final kayitlar = <String, (GorevKaydi, Map<String, Etiket>, Set<int>)>{};
      for (final satir in satirlar) {
        final g = satir.readTable(_vt.gorevler);
        final (_, etiketler, hatirlatmalar) = kayitlar.putIfAbsent(
          g.kimlik,
          () => (g, {}, {}),
        );
        final e = satir.readTableOrNull(_vt.etiketler);
        if (e != null) etiketler[e.kimlik] ??= _etiket(e);
        final h = satir.readTableOrNull(_vt.hatirlatmalar);
        final an = _an(g);
        if (h != null && an != null && h.gorevAni.isAtSameMomentAs(an)) {
          hatirlatmalar.add(h.sira);
        }
      }
      return [
        for (final (g, etiketler, hatirlatmalar) in kayitlar.values)
          _gorev(g, [...etiketler.values], hatirlatmalar),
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

  /// [yeni] hâlini [eski] hâline döndüren, bir kez çalışan işlev. Görevin
  /// durumu bu arada başka yoldan değiştiyse dokunmaz.
  GeriAlma _geriAlma(GorevKaydi eski, GorevKaydi yeni) {
    var alindi = false;
    return () async {
      if (alindi) return;
      alindi = true;
      try {
        await _islem(() async {
          final simdiki = await _oku(yeni.kimlik);
          if (simdiki == null || _durum(simdiki) != _durum(yeni)) return;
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

  /// [yap] işlevini tek işlemde çalıştırır. Bildirim düğmesi arka planda ayrı
  /// bir bağlantıyla yazar; o an kilitliyse baştan denenir. Veritabanının
  /// hatası yazılan değerleri de taşır; görev metni günlüğe düşmesin diye
  /// yerine [KayitHatasi] atılır.
  Future<T> _islem<T>(Future<T> Function() yap) async {
    for (var kalan = _kilitDenemesi; ; kalan--) {
      try {
        return await _vt.transaction(yap);
      } on Object catch (e, iz) {
        final hata = KayitHatasi._(e);
        if (kalan == 0 || !hata.kilitli) Error.throwWithStackTrace(hata, iz);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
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

/// Kilitli veritabanında ilk denemeden sonra kaç kez daha denenir.
const _kilitDenemesi = 20;

/// Tarih ve saat birlikte; saatsiz görevde `null`.
DateTime? _an(GorevKaydi g) => g.saat == null ? null : g.tarih!.saatte(g.saat!);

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

Gorev _gorev(GorevKaydi g, List<Etiket> etiketler, Set<int> hatirlatmalar) =>
    Gorev(
      kimlik: g.kimlik,
      ad: g.ad,
      not: g.notMetni,
      tarih: g.tarih,
      saat: g.saat,
      oncelik: g.oncelik,
      etiketler: List.unmodifiable(etiketler),
      hatirlatmalar: Set.unmodifiable(hatirlatmalar),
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

  /// Başka bir bağlantı yazıyordu (`SQLITE_BUSY`).
  bool get kilitli => (int.tryParse(kod ?? '') ?? 0) & 0xff == 5;

  @override
  String toString() => 'KayitHatasi($tur, ${kod ?? 'kodsuz'})';
}
