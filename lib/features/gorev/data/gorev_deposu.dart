import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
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

    return await _vt.transaction(() async {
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

    await _vt.transaction(() async {
      final sorgu = _vt.select(_vt.gorevler)
        ..where((g) => g.kimlik.equals(kimlik) & g.silinme.isNull());
      final eski = await sorgu.getSingleOrNull();
      if (eski == null) return;

      final yeniAd = ad?.trim() ?? '';
      final yeniNot = not == null ? eski.notMetni : _bossaYok(not);
      final (tarih, saat) = zaman ?? (eski.tarih, eski.saat);
      final yeni = eski.copyWith(
        ad: yeniAd.isEmpty ? eski.ad : yeniAd,
        notMetni: Value(yeniNot),
        tarih: Value(tarih),
        saat: Value(saat),
      );
      final alanlar = [
        if (yeni.ad != eski.ad) 'ad',
        if (yeni.notMetni != eski.notMetni) 'not',
        if (yeni.tarih != eski.tarih) 'tarih',
        if (yeni.saat != eski.saat) 'saat',
      ];
      if (alanlar.isEmpty) return;
      await _vt.update(_vt.gorevler).replace(yeni);
      await _kaydet('gorev', kimlik, alanlar);
    });
  }

  /// [an] için Bugün ekranı; görevler değiştikçe yenilenir.
  Stream<BugunListesi> bugun(DateTime an) => _izle(
    _vt.gorevler.tarih.isSmallerOrEqualValue(Gun.an(an).iso) & _acik,
    [OrderingTerm.asc(_vt.gorevler.sira)],
  ).map((gorevler) => bugunListesi(gorevler, an));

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
          ])
          ..where(kosul)
          ..orderBy([...siralama, OrderingTerm.asc(_vt.gorevEtiketleri.sira)]);

    return sorgu.watch().map((satirlar) {
      final kayitlar = <String, (GorevKaydi, List<Etiket>)>{};
      for (final satir in satirlar) {
        final g = satir.readTable(_vt.gorevler);
        final (_, etiketler) = kayitlar.putIfAbsent(g.kimlik, () => (g, []));
        final e = satir.readTableOrNull(_vt.etiketler);
        if (e != null) etiketler.add(_etiket(e));
      }
      return [
        for (final (g, etiketler) in kayitlar.values) _gorev(g, etiketler),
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

void _zamaniDenetle(Gun? tarih, GunSaati? saat) {
  if (tarih == null && saat != null) throw ArgumentError('Tarihsiz saat');
}

String? _bossaYok(String s) => s.trim().isEmpty ? null : s.trim();

Etiket _etiket(EtiketKaydi e) =>
    Etiket(kimlik: e.kimlik, ad: e.ad, renk: e.renk);

Gorev _gorev(GorevKaydi g, List<Etiket> etiketler) => Gorev(
  kimlik: g.kimlik,
  ad: g.ad,
  not: g.notMetni,
  tarih: g.tarih,
  saat: g.saat,
  oncelik: g.oncelik,
  etiketler: List.unmodifiable(etiketler),
);
