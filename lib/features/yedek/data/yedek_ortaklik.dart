import 'package:mim/features/gorev/data/tasima.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';

typedef _Satir = Map<String, Object?>;

/// [veri]nin bu telefona yüklenecek hâli; [eski] telefondakidir.
///
/// Şu an ortak olan liste ve işler olduğu gibi kalır, yedekteki hâlleri
/// atlanır. Yedekte ortak olup artık olmayan liste ve işler kişisel gelir.
/// Ortak bir listeye yüklemeyle iş eklenmez.
///
/// `ortaktan`, ortaklığı hiç görmemiş telefona yedekteki kimliğiyle gelen
/// ortak kayıtlardır; girilecek hesapta hâlâ ortak olabilirler.
Future<({YedekVerisi yeni, Set<String> ortaktan})> ortagaDokunmadan(
  Veritabani vt,
  YedekVerisi eski,
  YedekVerisi veri,
) async {
  final birlikteOldu =
      await vt.select(vt.ortakliklar).getSingleOrNull() != null;
  if (!birlikteOldu) {
    final ortaklar = {
      for (final tablo in ['liste', 'gorev'])
        for (final s in veri[tablo] ?? const <_Satir>[])
          if (_ortak(s)) s['kimlik']! as String,
    };
    if (ortaklar.isEmpty) return (yeni: veri, ortaktan: const <String>{});
    // Kimlikler durur: aynı hesaba girilirse ortaktakiyle iki kez görünmez.
    return (
      yeni: _Uyarlama(eski, veri, const {}, null).yap(),
      ortaktan: {
        ...ortaklar,
        for (final a in veri['alt_gorev']!)
          if (ortaklar.contains(a['gorev'])) a['kimlik']! as String,
      },
    );
  }
  // Ortak alanda bir ara durmuş kayıtlar. Kişiselde silinmiş görünen de
  // paylaşılmış olabilir: liste ortaklıktan çıkınca ortaktaki izi kalmaz.
  final izli = {
    for (final s
        in await vt
            .customSelect(
              'SELECT kayit FROM degisiklik WHERE ortak = 1 OR silindi = 1 '
              'UNION SELECT kayit FROM esitlenen WHERE ortak = 1',
            )
            .get())
      s.read<String>('kayit'),
  };
  return (
    yeni: _Uyarlama(eski, veri, izli, await vt.kisiselAlan() ?? '').yap(),
    ortaktan: const <String>{},
  );
}

bool _ortak(_Satir s) => s['ortak'] == 1;

bool _acik(_Satir gorev) =>
    gorev['tamamlanma'] == null && gorev['silinme'] == null;

class _Uyarlama {
  new(this._eski, this._veri, this._izli, this._alan)
    : _eskiGorevler = {for (final g in _eski['gorev']!) _k(g): g},
      _ortakListeler = {
        for (final l in _eski['liste']!)
          if (_alan != null && _ortak(l)) _k(l),
      };

  final YedekVerisi _eski;
  final YedekVerisi _veri;
  final Set<String> _izli;

  /// Kişisel alan; telefon hiç ortaklık görmediyse `null`.
  final String? _alan;

  final Map<String, _Satir> _eskiGorevler;
  final Set<String> _ortakListeler;

  /// Telefondaki hâliyle kalan görevler.
  final _duran = <String, _Satir>{};

  /// Yedekten gelen görevler, telefondaki kimlikleriyle.
  final _gelen = <_Satir>[];

  /// Gelen görevin yedekteki kimliğinden telefondakine.
  final _yeniKimlik = <String, String>{};

  /// Yedekten gelmeyen görevlerin yedekteki kimlikleri.
  final _atlanan = <String>{};

  static String _k(_Satir s) => s['kimlik']! as String;

  YedekVerisi yap() {
    _duran.addAll({
      for (final MapEntry(:key, value: g) in _eskiGorevler.entries)
        if (_alan != null && _ortak(g)) key: g,
    });
    final (listeler, listeKimligi) = _listeler();
    _gorevler(listeKimligi);
    final bilinen = {for (final l in listeler) _k(l)};
    final altlar = _altlar();
    final (etiketler, bagliEtiketler) = _etiketler();
    return {
      ..._veri,
      'liste': listeler,
      'etiket': etiketler,
      'gorev': [
        ..._gelen,
        for (final g in _duran.values)
          // Duran işin listesi yüklemeyle kalkmış olabilir.
          if (g['liste'] == null || bilinen.contains(g['liste']))
            g
          else
            {...g}..remove('liste'),
      ],
      'alt_gorev': altlar,
      'gorev_etiket': bagliEtiketler,
    };
  }

  /// Yedekteki kaydın telefonda alacağı kimlik. Ortak alanda durmuş kayıt
  /// kişisele yeni kimlikle döner; döndüyse o kopyanın üstüne gelir.
  String _kisisel(
    String kimlik, {
    required bool ortakti,
    required Set<String> telefonda,
    required Set<String> dolu,
  }) {
    final alan = _alan;
    if (alan == null || telefonda.contains(kimlik)) return kimlik;
    if (!ortakti && !_izli.contains(kimlik)) return kimlik;
    var k = kimlik;
    for (var i = 0; i < 8; i++) {
      k = kisiselKimlik(alan, k);
      // O kopya yedekte kendi satırıyla da duruyorsa kendi yerine gelir.
      if (telefonda.contains(k) && !dolu.contains(k)) return k;
    }
    k = kisiselKimlik(alan, kimlik);
    while (dolu.contains(k)) {
      k = kisiselKimlik(alan, k);
    }
    return k;
  }

  (List<_Satir>, Map<String, String>) _listeler() {
    final sonuc = <_Satir>[];
    final telefonda = <String>{};
    for (final l in _eski['liste']!) {
      _ortakListeler.contains(_k(l)) ? sonuc.add(l) : telefonda.add(_k(l));
    }
    final kimlikler = <String, String>{};
    final adlar = <String, String>{};
    final dolu = {..._ortakListeler, for (final l in _veri['liste']!) _k(l)};
    // Aynı adlı iki liste olmaz; kişisel olanı kalır.
    for (final ortakti in [false, true]) {
      for (final l in _veri['liste']!) {
        final k = _k(l);
        if (_ortak(l) != ortakti || _ortakListeler.contains(k)) continue;
        final ad = kucult('${l['ad']}'.trim());
        if (ortakti) {
          if (adlar[ad] case final ayni?) {
            kimlikler[k] = ayni;
            continue;
          }
        }
        final yeni = _kisisel(
          k,
          ortakti: ortakti,
          telefonda: telefonda,
          dolu: dolu,
        );
        kimlikler[k] = adlar[ad] = yeni;
        dolu.add(yeni);
        sonuc.add({...l, 'kimlik': yeni, 'ortak': 0});
      }
    }
    return (sonuc, kimlikler);
  }

  void _gorevler(Map<String, String> listeKimligi) {
    final telefonda = {
      for (final MapEntry(:key, value: g) in _eskiGorevler.entries)
        if (!_ortak(g)) key,
    };
    final dolu = {..._duran.keys, for (final g in _veri['gorev']!) _k(g)};
    final gelecek = <(_Satir, String)>[];
    for (final g in _veri['gorev']!) {
      final k = _k(g);
      if (_duran.containsKey(k)) {
        _atlanan.add(k);
        continue;
      }
      final yeni = _kisisel(
        k,
        ortakti: _ortak(g),
        telefonda: telefonda,
        dolu: dolu,
      );
      // Listesi hâlâ ortak: iş oradan kalkmıştır. Kişiselde kopyası varsa o
      // kalır, yoksa ortak listeye geri konmaz.
      if (_ortak(g) && _ortakListeler.contains(g['liste'])) {
        if (_eskiGorevler[yeni] case final kopya?) _duran[yeni] = kopya;
        _atlanan.add(k);
        continue;
      }
      dolu.add(yeni);
      gelecek.add((g, yeni));
    }

    final ortakSeriler = <Object>{};
    final acikSeriler = <Object>{};
    for (final g in _duran.values) {
      final seri = g['seri'];
      if (seri == null) continue;
      if (_ortak(g)) ortakSeriler.add(seri);
      if (_acik(g)) acikSeriler.add(seri);
    }
    // Yeni kimlik alan seri, açık duran veya gelen başka seriyle karışmaz.
    final gelenSeriler = {
      ...acikSeriler,
      for (final (g, _) in gelecek)
        if (_acik(g)) ?g['seri'],
    };
    for (final (g, kimlik) in gelecek) {
      var seri = g['seri'] as String?;
      if (seri != null) {
        // Seri ortak listede sürüyor; eski seferi yeniden açılmaz.
        if (_acik(g) && acikSeriler.contains(seri)) {
          if (_eskiGorevler[kimlik] case final sefer?) _duran[kimlik] = sefer;
          _atlanan.add(_k(g));
          continue;
        }
        if (_alan case final alan?
            when _ortak(g) || ortakSeriler.contains(seri)) {
          seri = kisiselKimlik(alan, seri);
          while (_acik(g) && !gelenSeriler.add(seri!)) {
            seri = kisiselKimlik(alan, seri);
          }
        }
      }
      final liste = g['liste'];
      _yeniKimlik[_k(g)] = kimlik;
      final yeniListe = !_ortakListeler.contains(liste)
          // Yedekte olmayan listeye bağlı iş bozuktur; yazılırken yakalanır.
          ? listeKimligi[liste] ?? liste
          // Açık iş ortak listede kişisel duramaz; biten durur.
          : _acik(g)
          ? null
          : liste;
      _gelen.add({
        for (final MapEntry(:key, :value) in g.entries)
          if (key != 'liste' && key != 'yapacak') key: value,
        'kimlik': kimlik,
        'ortak': 0,
        'seri': ?seri,
        'liste': ?yeniListe,
      });
    }
  }

  List<_Satir> _altlar() {
    final sonuc = [
      for (final a in _eski['alt_gorev']!)
        if (_duran.containsKey(a['gorev'])) a,
    ];
    final dolu = {
      for (final a in [...sonuc, ..._veri['alt_gorev']!]) _k(a),
    };
    final duran = {for (final a in sonuc) _k(a)};
    final telefonda = {
      for (final a in _eski['alt_gorev']!)
        if (!duran.contains(_k(a))) _k(a),
    };
    final ortakti = {
      for (final g in _veri['gorev']!)
        if (_ortak(g)) _k(g),
    };
    for (final a in _veri['alt_gorev']!) {
      if (_atlanan.contains(a['gorev'])) continue;
      final gorev = _yeniKimlik[a['gorev']] ?? a['gorev'];
      final kimlik = _kisisel(
        _k(a),
        ortakti: ortakti.contains(a['gorev']),
        telefonda: telefonda,
        dolu: dolu,
      );
      dolu.add(kimlik);
      sonuc.add({...a, 'kimlik': kimlik, 'gorev': gorev});
    }
    return sonuc;
  }

  /// Duran işlerin etiketleri de durur; yedekte aynı adlısı varsa ona bağlanır.
  (List<_Satir>, List<_Satir>) _etiketler() {
    final etiketler = [..._veri['etiket']!];
    final bilinen = {for (final e in etiketler) _k(e)};
    final adlar = {
      for (final e in etiketler) kucult('${e['ad']}'.trim()): _k(e),
    };
    final eskiler = {for (final e in _eski['etiket']!) _k(e): e};
    final baglar = <(Object?, String), _Satir>{};
    for (final b in _eski['gorev_etiket']!) {
      if (!_duran.containsKey(b['gorev'])) continue;
      var etiket = b['etiket']! as String;
      if (!bilinen.contains(etiket)) {
        final e = eskiler[etiket]!;
        final ayni = adlar[kucult('${e['ad']}'.trim())];
        if (ayni == null) {
          etiketler.add(e);
          bilinen.add(etiket);
        } else {
          etiket = ayni;
        }
      }
      baglar.putIfAbsent((b['gorev'], etiket), () => {...b, 'etiket': etiket});
    }
    for (final b in _veri['gorev_etiket']!) {
      if (_atlanan.contains(b['gorev'])) continue;
      final gorev = _yeniKimlik[b['gorev']] ?? b['gorev'];
      baglar[(gorev, b['etiket']! as String)] = {...b, 'gorev': gorev};
    }
    return (etiketler, [...baglar.values]);
  }
}
