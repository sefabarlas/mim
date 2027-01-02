import 'dart:math';

import 'package:drift/drift.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';

/// Kayıtları kişisel ve ortak alan arasında taşır; kurallar
/// `dilim-09b-ortak-liste.md`, "İki alanın kuralları". Hepsi yalnız işlem
/// içinden çağrılır.
///
/// Kimlik yalnız kişiselden ortağa geçerken korunur. Kişisele dönen kayıt yeni
/// kimlik alır ki karşı taraftaki kopyayla çakışmasın.
extension Tasima on Veritabani {
  /// Kaydın durduğu alan; alt görev göreviyle birliktedir.
  Future<Yer> yeri(String tur, String kayit) async {
    final sorgu = switch (tur) {
      'liste' => 'SELECT ortak FROM liste WHERE kimlik = ?',
      'gorev' => 'SELECT ortak FROM gorev WHERE kimlik = ?',
      'alt_gorev' =>
        'SELECT g.ortak FROM alt_gorev a JOIN gorev g ON g.kimlik = a.gorev '
            'WHERE a.kimlik = ?',
      _ => null,
    };
    if (sorgu == null) return Yer.kisisel;
    final satir = await customSelect(
      sorgu,
      variables: [Variable(kayit)],
    ).getSingleOrNull();
    return Yer.sutundan(ortak: satir?.read<bool>('ortak') ?? false);
  }

  /// [liste] birlikte kullanılıyor mu; listesiz iş için `false`.
  Future<bool> listeOrtakMi(String? liste) async =>
      liste != null && await yeri('liste', liste) == Yer.ortak;

  /// Kişisel alanın kimliği; hesaba hiç girilmediyse `null`.
  Future<String?> kisiselAlan() async =>
      (await select(ortakliklar).getSingleOrNull())?.kisisel ??
      (await select(hesaplar).getSingleOrNull())?.alan;

  /// [kimlik]teki kayıt; kişisele dönüp kimlik değiştirdiyse yenisindeki.
  Future<T?> izleyerek<T extends Object>(
    String kimlik,
    Future<T?> Function(String) oku,
  ) async {
    if (await oku(kimlik) case final kayit?) return kayit;
    final alan = await kisiselAlan();
    if (alan == null) return null;
    // İş birkaç kez gidip gelmiş olabilir.
    var k = kimlik;
    for (var i = 0; i < 8; i++) {
      k = kisiselKimlik(alan, k);
      if (await oku(k) case final kayit?) return kayit;
    }
    return null;
  }

  /// Görevi alt görevleriyle ortak alana taşır; kimlikleri durur. Etiketleri
  /// kişiselde kalır.
  Future<GorevKaydi> ortagaAl(GorevKaydi g, DateTime an) async {
    final yeni = g.copyWith(ortak: true);
    await update(gorevler).replace(yeni);
    final altlar = await _altlari(g.kimlik);
    final etiketli = (await (select(
      gorevEtiketleri,
    )..where((e) => e.gorev.equals(g.kimlik))).get()).isNotEmpty;
    await batch((b) {
      if (etiketli) {
        b.tasindi(_kisiselde('gorev', g.kimlik), _eki(g.kimlik), const [
          'kayit',
          'etiketler',
        ], an);
      }
      for (final (tur, k) in [
        ('gorev', g.kimlik),
        for (final a in altlar) ('alt_gorev', a.kimlik),
      ]) {
        b
          ..tasindi(_kisiselde(tur, k), _ortakta(tur, k), {
            ...ortakAlanlar[tur]!.values,
          }, an)
          ..kaldirildi(Yer.kisisel, tur, k, an);
      }
    });
    return yeni;
  }

  /// Ortak görevi alt görevleri, etiketleri ve hatırlatmalarıyla kişisel yapar
  /// ve [liste]ye koyar. [kopya] ise ortak alandaki aslı karşı tarafa kalır,
  /// değilse silinir.
  Future<GorevKaydi> kisiseleAl(
    GorevKaydi g,
    DateTime an, {
    required String? liste,
    bool kopya = false,
  }) async {
    final alan = await kisiselAlan() ?? '';
    final yeni = g.copyWith(
      kimlik: await _bos('gorev', alan, g.kimlik),
      liste: Value(liste),
      seri: Value(switch (g.seri) {
        null => null,
        final seri => kisiselKimlik(alan, seri),
      }),
      ortak: false,
      yapacak: const Value(null),
    );
    final altlar = [
      for (final a in await _altlari(g.kimlik))
        (a.kimlik, await _bos('alt_gorev', alan, a.kimlik)),
    ];
    final ek = await _ekVar(g.kimlik);

    await into(gorevler).insert(yeni);
    for (final (eski, kimlik) in altlar) {
      await (update(altGorevler)..where((a) => a.kimlik.equals(eski))).write(
        AltGorevlerCompanion(kimlik: Value(kimlik), gorev: Value(yeni.kimlik)),
      );
    }
    await (update(gorevEtiketleri)..where((e) => e.gorev.equals(g.kimlik)))
        .write(GorevEtiketleriCompanion(gorev: Value(yeni.kimlik)));
    await (update(hatirlatmalar)..where((h) => h.gorev.equals(g.kimlik))).write(
      HatirlatmalarCompanion(gorev: Value(yeni.kimlik)),
    );
    await (delete(gorevler)..where((t) => t.kimlik.equals(g.kimlik))).go();

    await batch((b) {
      for (final (tur, eski, kimlik) in [
        ('gorev', g.kimlik, yeni.kimlik),
        for (final (eski, kimlik) in altlar) ('alt_gorev', eski, kimlik),
      ]) {
        b.tasindi(
          _ortakta(tur, eski),
          _kisiselde(tur, kimlik),
          {...esitlenenAlanlar[tur]!.values}
            ..removeAll([if (tur == 'gorev' && ek) 'etiketler']),
          an,
        );
        kopya
            ? b.unutuldu(Yer.ortak, eski)
            : b.kaldirildi(Yer.ortak, tur, eski, an);
      }
      if (ek) {
        b.tasindi(_eki(g.kimlik), _kisiselde('gorev', yeni.kimlik), const [
          'etiketler',
        ], an);
      }
    });
    await ekiKaldir(g.kimlik, an);
    return yeni;
  }

  /// Listeyi ve açık işlerini ortak alana taşır. Bitenler ve çöptekiler
  /// kişisel kalır.
  Future<void> listeyiOrtagaAl(ListeKaydi l, DateTime an) async {
    await update(listeler).replace(l.copyWith(ortak: true));
    await batch((b) {
      b
        ..tasindi(
          _kisiselde('liste', l.kimlik),
          _ortakta('liste', l.kimlik),
          const ['ad', 'renk'],
          an,
        )
        ..tasindi(_kisiselde('liste', l.kimlik), _eki(l.kimlik), const [
          'kayit',
          'sira',
        ], an)
        ..kaldirildi(Yer.kisisel, 'liste', l.kimlik, an)
        ..acildi(Yer.ortak, 'liste', l.kimlik, an)
        // Öbür telefonda paylaşılıp kapatıldığı daha bilinmiyor olabilir.
        ..degisti(Yer.ortak, 'liste', l.kimlik, const ['son'], an);
    });
    for (final g in await _listedekiler(l.kimlik)) {
      if (g.tamamlanma == null && g.silinme == null) await ortagaAl(g, an);
    }
  }

  /// Ortak listeyi bütün işleriyle kişisel yapar; [listesiz] ise liste kalkar,
  /// işleri durur. Yeni listenin kimliğini verir.
  ///
  /// Alanda başkası varsa liste ve işleri ortak alanda, kapandığı yazılı
  /// durur; karşı taraf kendi kopyasını alınca siler. Davete katılan olup
  /// olmadığı sorulamadıysa [belkiBirlikte] verilir.
  Future<String?> listeyiKisiseleAl(
    ListeKaydi l,
    DateTime an, {
    required bool listesiz,
    bool belkiBirlikte = false,
  }) async {
    final birlikte =
        belkiBirlikte ||
        (await select(ortakliklar).getSingleOrNull())?.karsiUye != null;
    String? yeni;
    if (!listesiz) {
      yeni = await _bos('liste', await kisiselAlan() ?? '', l.kimlik);
      await into(listeler).insert(l.copyWith(kimlik: yeni, ortak: false));
    }
    if (birlikte && await _tasindigiBilinmeyenVar(l.kimlik)) {
      await update(ortakliklar)
          .write(const OrtakliklarCompanion(sira: Value(0)));
    }
    for (final g in await _listedekiler(l.kimlik)) {
      if (g.ortak) {
        await kisiseleAl(g, an, liste: yeni, kopya: birlikte);
      } else {
        await update(gorevler).replace(g.copyWith(liste: Value(yeni)));
        await batch(
          (b) => b.degisti(Yer.kisisel, 'gorev', g.kimlik, ['liste'], an),
        );
      }
    }
    await (delete(listeler)..where((t) => t.kimlik.equals(l.kimlik))).go();
    if (birlikte) {
      await into(kapananListeler).insertOnConflictUpdate(
        KapananListeKaydi(
          kimlik: l.kimlik,
          son: listesiz ? 'listesiz' : 'kisisel',
        ),
      );
    }
    // Saat geride olsa da işaret ve `son`, listenin son açılışından yenidir.
    final acilis = await customSelect(
      'SELECT max(zaman) AS zaman FROM degisiklik '
      "WHERE ortak = 1 AND kayit = ? AND alan IN ('$isaretAlani', 'son')",
      variables: [Variable(l.kimlik)],
    ).getSingle();
    final kapanis = DateTime.fromMillisecondsSinceEpoch(
      max(
        an.millisecondsSinceEpoch,
        (acilis.readNullable<int>('zaman') ?? 0) + 1,
      ),
    );
    await batch((b) {
      if (yeni != null) {
        b
          ..tasindi(
            _ortakta('liste', l.kimlik),
            _kisiselde('liste', yeni),
            const ['ad', 'renk'],
            an,
          )
          ..tasindi(_eki(l.kimlik), _kisiselde('liste', yeni), const [
            'sira',
          ], an);
      }
      if (birlikte) {
        b
          ..unutuldu(Yer.ortak, l.kimlik)
          ..degisti(Yer.ortak, 'liste', l.kimlik, const ['son'], kapanis);
      } else {
        b.kaldirildi(Yer.ortak, 'liste', l.kimlik, an);
      }
      b.degisti(Yer.kisisel, 'tasindi', tasindiKimligi(l.kimlik), const [
        'an',
      ], kapanis);
    });
    await ekiKaldir(l.kimlik, an);
    return yeni;
  }

  /// [liste]ye burada taşınmış, karşı tarafta hâlâ eski ortak listesinde duran
  /// iş var mı. Alan baştan okununca o iş burada da yeniden görünür.
  Future<bool> _tasindigiBilinmeyenVar(String liste) async =>
      (await customSelect(
        'SELECT 1 FROM gorev g '
        'JOIN degisiklik d ON d.ortak = 1 AND d.kayit = g.kimlik '
        "AND d.alan = 'liste' AND d.bekliyor = 1 "
        'JOIN esitlenen e ON e.ortak = 1 AND e.kayit = g.kimlik '
        'WHERE g.liste = ? LIMIT 1',
        variables: [Variable(liste)],
      ).get()).isNotEmpty;

  /// Ortak kaydın kişisel eki varsa kaldırır.
  Future<void> ekiKaldir(String kayit, DateTime an) async {
    if (!await _ekVar(kayit)) return;
    await batch((b) => b.kaldirildi(Yer.kisisel, 'ek', ekKimligi(kayit), an));
  }

  Future<bool> _ekVar(String kayit) async =>
      (await (select(degisiklikler)
                ..where(
                  (d) =>
                      d.ortak.equals(false) &
                      d.kayit.equals(ekKimligi(kayit)) &
                      d.alan.equals('kayit'),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<List<AltGorevKaydi>> _altlari(String gorev) =>
      (select(altGorevler)..where((a) => a.gorev.equals(gorev))).get();

  Future<List<GorevKaydi>> _listedekiler(String liste) =>
      (select(gorevler)..where((g) => g.liste.equals(liste))).get();

  /// Kişisele dönen [eski] kaydın kimliği; o kimlik doluysa sıradaki.
  Future<String> _bos(String tablo, String alan, String eski) async {
    var k = kisiselKimlik(alan, eski);
    while ((await customSelect(
      'SELECT 1 FROM $tablo WHERE kimlik = ?',
      variables: [Variable(k)],
    ).get()).isNotEmpty) {
      k = kisiselKimlik(alan, k);
    }
    return k;
  }
}

KayitYeri _kisiselde(String tur, String kimlik) =>
    (yer: Yer.kisisel, tur: tur, kimlik: kimlik);
KayitYeri _ortakta(String tur, String kimlik) =>
    (yer: Yer.ortak, tur: tur, kimlik: kimlik);
KayitYeri _eki(String kayit) => _kisiselde('ek', ekKimligi(kayit));
