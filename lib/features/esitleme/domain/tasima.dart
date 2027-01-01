import 'dart:math';

import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/birlestirme.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
import 'package:mim/features/gorev/domain/seri.dart';

/// Kişisel ve ortak alanın arasındaki kurallar; `dilim-09b-ortak-liste.md`,
/// "İki alanın kuralları" 3–11. Numaralar oradakilerdir. Veritabanı bilmez.
///
/// İki alan da okunup işlendikten sonra, bağlar düzeltilmeden önce [uygula],
/// en son [bitir] çağrılır. Sonuç yalnız eldeki veriye bağlıdır: kişinin iki
/// telefonu aynı kayıtları aynı kimlik ve zamanla taşır.
class Tasima {
  /// [kisiselAlan] kişisel alanın kimliği, [simdi] telefonun saatidir.
  /// [bitti], ortak alanın artık olmadığını söyler.
  new(
    this._kb,
    this._ob, {
    required this.kisiselAlan,
    required this.simdi,
    this.bitti = false,
  });

  final Birlestirme _kb;
  final Birlestirme _ob;

  /// Ortaktan dönen kayıtların kimliği bundan türer.
  final String kisiselAlan;

  /// UTC milisaniye.
  final int simdi;

  /// Ortak alan kapandı mı.
  final bool bitti;

  Defter get _k => _kb.defter;
  Defter get _o => _ob.defter;
  Map<String, Alanlar> get _ekler => _k.kayitlar['ek']!;

  /// Kayıtları doğru alana taşır.
  void uygula() {
    _kalkanListeleriBagla();
    _ikiYerdekiler();
    _dusenler();
    _altlariGecir();
    _kapananlar();
    _kalkanlar();
    if (!bitti) _acikIsler();
  }

  /// Bağlar düzeldikten sonra: seriler, etiketler ve ekler.
  void bitir() {
    _seriler();
    _sonrakiSeferinEtiketleri();
    _ekleriDuzelt();
    if (!bitti) _siraVer();
  }

  // --- Kurallar ---

  /// Aynı adlı ortak listeler birleşince, kalkana bağlı işler kalana geçer.
  void _kalkanListeleriBagla() {
    for (final b in [_kb, _ob]) {
      for (final MapEntry(key: k, value: g)
          in b.defter.kayitlar['gorev']!.entries) {
        final l = g['liste'];
        if (l is! String || _listeVar(l)) continue;
        if (_ob.ayniAdli('liste', l) case final ayni?) {
          b.duzelt(k, g, 'liste', ayni);
        }
      }
    }
  }

  bool _listeVar(String l) =>
      _k.kayitlar['liste']!.containsKey(l) ||
      _o.kayitlar['liste']!.containsKey(l);

  /// 5: aynı kimlik iki alanda canlıysa paylaşma yarım kalmıştır.
  void _ikiYerdekiler() {
    for (final tur in _o.kayitlar.keys) {
      for (final k in _k.kayitlar[tur]!.keys.toList()) {
        if (_o.kayitlar[tur]!.containsKey(k)) {
          _ortagaKat(tur, k, _k.kayitlar[tur]![k]!, _kb.izleri(k));
          _sil(_kb, k);
        } else if (_ob.isaret(k) case (
          silindi: true,
          :final zaman,
          bekliyor: _,
          hazir: _,
        )) {
          // Paylaşılmış, sonra ortakta silinmiş veya kişisele alınmış. Yalnız
          // ondan sonra yedekten geri gelen durur: bütün alanları yenidir.
          if (_enEski(_kb.izleri(k)) > zaman) continue;
          _sil(_kb, k);
        }
      }
    }
  }

  /// 4: başka telefonun taşıdığı işin burada bekleyen değişiklikleri.
  void _dusenler() {
    for (final MapEntry(key: k, value: d) in _kb.dusenler.entries) {
      final bekleyenler = _bekleyenler(d.izler);
      if (d.tur == 'ek') {
        final kayit = d.alanlar['kayit']! as String;
        if (!_ortaktaVar(kayit)) _ekiKat(kayit, d.alanlar, bekleyenler);
      } else if (_o.kayitlar[d.tur]?.containsKey(k) ?? false) {
        _ortagaKat(d.tur, k, d.alanlar, bekleyenler);
      }
    }
    for (final tur in _o.kayitlar.keys) {
      for (final MapEntry(key: k, value: d) in _ob.dusenler.entries) {
        if (d.tur != tur) continue;
        if (_bul(tur, k) case (final b, final y)) {
          _kat(b, tur, y, _donustur(tur, d.alanlar), _bekleyenler(d.izler));
        } else if (tur == 'gorev') {
          _gorulmedenKapanan(k, d);
        }
        if (_ekler[ekKimligi(k)] case final ek?) {
          _ekiKat(k, ek, _bekleyenler(_kb.izleri(ekKimligi(k))));
        }
      }
    }
  }

  /// Öbür telefon listeyi çıkarırken bu işi daha görmemiş, karşı taraf da ortak
  /// alandan silmiş olabilir; o zaman iş yalnız burada kalmıştır.
  void _gorulmedenKapanan(String k, Dusen d) {
    final l = d.alanlar['liste'];
    if (l is! String || d.alanlar['silinme'] != null) return;
    if (_o.kayitlar['liste']!.containsKey(l)) return;
    if (!_isaretli(l) || !_hepsiAlinir(l)) return;
    final y = _kisisele('gorev', k, d.alanlar, d.izler, liste: _kopyasi(l));
    if (y == null) return;
    for (final MapEntry(key: a, value: alt) in _ob.dusenler.entries) {
      if (alt.tur != 'alt_gorev' || alt.alanlar['gorev'] != k) continue;
      _kisisele('alt_gorev', a, alt.alanlar, alt.izler, gorev: y);
    }
  }

  /// Görevi öbür alana geçmiş alt görevler onun peşinden gider.
  void _altlariGecir() {
    for (final MapEntry(key: a, value: alt)
        in _k.kayitlar['alt_gorev']!.entries.toList()) {
      final g = alt['gorev']! as String;
      if (_k.kayitlar['gorev']!.containsKey(g)) continue;
      if (_o.kayitlar['gorev']!.containsKey(g)) _ortaga('alt_gorev', a);
    }
    for (final MapEntry(key: a, value: alt)
        in _o.kayitlar['alt_gorev']!.entries.toList()) {
      final g = alt['gorev']! as String;
      if (_o.kayitlar['gorev']!.containsKey(g)) continue;
      switch (_bul('gorev', g)) {
        case (final b, final y) when b == _kb:
          _kisisele('alt_gorev', a, alt, _ob.izleri(a), gorev: y);
          _sil(_ob, a);
        case (_, final y):
          _ob.duzelt(a, alt, 'gorev', y);
        case null:
      }
    }
  }

  /// 6, 7, 8: ortaklıktan çıkan liste bütün işleriyle kişisel olur.
  void _kapananlar() {
    final kapanan = [
      for (final MapEntry(key: l, value: a) in _o.kayitlar['liste']!.entries)
        if (bitti || a['son'] != null) l,
    ];
    if (kapanan.isEmpty) return;
    final altlar = _altlar();
    for (final l in kapanan) {
      final a = _o.kayitlar['liste']![l]!;
      final ilkKez = !_isaretli(l);
      final hepsi = _hepsiAlinir(l);
      String? yeni;
      if (a['son'] != 'listesiz') {
        yeni = _kisisele('liste', l, a, _ob.izleri(l), hepsi: hepsi);
      }
      for (final MapEntry(key: k, value: g)
          in _o.kayitlar['gorev']!.entries.toList()) {
        if (g['liste'] != l) continue;
        final gorevAltlari = altlar[k] ?? const [];
        _gorevKisisele(k, g, gorevAltlari, liste: yeni, hepsi: hepsi);
        // Kapanışı ilk kez gören kişi karşı taraftır: `son`u koyan, işaretini
        // ondan önce gönderir. Ortak alanı karşı taraf boşaltır.
        for (final s in [k, ...gorevAltlari]) {
          ilkKez && !bitti ? _sil(_ob, s) : _o.unut(s);
        }
      }
      for (final MapEntry(key: k, value: g) in _k.kayitlar['gorev']!.entries) {
        if (g['liste'] == l) _kb.duzelt(k, g, 'liste', yeni);
      }
      if (ilkKez) {
        final isaret = tasindiKimligi(l);
        _k.kayitlar['tasindi']![isaret] = {'an': simdi};
        _kb.izleri(isaret)['an'] = Birlestirme.bekleyen(simdi);
      }
      _ekiSil(l);
      if (bitti) {
        _o.unut(l);
      } else if (ilkKez) {
        _sil(_ob, l);
      } else {
        // Yalnız kapandığı bilinir; değerleri artık kimseyi ilgilendirmez.
        _o.kayitlar['liste']![l] = {'son': a['son']};
        _ob.izleri(l).removeWhere((alan, _) => alan != 'son');
      }
    }
  }

  /// 9: listesi ortak alanda olmayan ortak iş.
  void _kalkanlar() {
    final saklanan = _ob.saklananlar();
    Map<String, List<String>>? altlar;
    for (final MapEntry(key: k, value: g)
        in _o.kayitlar['gorev']!.entries.toList()) {
      final l = g['liste'] as String?;
      if (l != null && _o.kayitlar['liste']!.containsKey(l)) continue;
      // Listesi veya bir alanı bu sürümde okunamıyor olabilir.
      if (!bitti && (saklanan.contains(k) || saklanan.contains(l))) continue;
      final gorevAltlari = (altlar ??= _altlar())[k] ?? const [];
      final duruyordu = _ob.duranlar.contains(k) || _kb.duranlar.contains(k);
      if (duruyordu) {
        _gorevKisisele(
          k,
          g,
          gorevAltlari,
          liste: l == null || _k.kayitlar['liste']!.containsKey(l)
              ? l
              : _kopyasi(l),
        );
      }
      for (final s in [k, ...gorevAltlari]) {
        duruyordu && !bitti ? _sil(_ob, s) : _o.unut(s);
      }
    }
  }

  /// 3: listesi ortak olan açık iş ortaktır.
  void _acikIsler() {
    Map<String, List<String>>? altlar;
    for (final MapEntry(key: k, value: g)
        in _k.kayitlar['gorev']!.entries.toList()) {
      if (g['tamamlanma'] != null || g['silinme'] != null) continue;
      if (!_o.kayitlar['liste']!.containsKey(g['liste'])) continue;
      for (final a in (altlar ??= _altlar(_k))[k] ?? const <String>[]) {
        _ortaga('alt_gorev', a);
      }
      _ortaga('gorev', k);
    }
  }

  /// 10: seride yalnız bir açık iş olur; iki alandakilerden ortaktaki kalır.
  void _seriler() {
    final ortak = _ob.acikSeferler();
    if (ortak.isEmpty) return;
    for (final MapEntry(key: seri, value: seferler)
        in _kb.acikSeferler().entries) {
      if (!ortak.containsKey(seri)) continue;
      for (final (_, k) in seferler) {
        _kb.tekSeferlikYap(k);
      }
    }
  }

  /// 11: karşı tarafın açtığı sefere, biten seferdeki etiketler geçer.
  void _sonrakiSeferinEtiketleri() {
    for (final MapEntry(key: e, value: ek) in _ekler.entries.toList()) {
      final biten = ek['kayit']! as String;
      final g = _o.kayitlar['gorev']![biten];
      final seri = (g?['zaman'] as Map<String, Object?>?)?['seri'];
      if (seri is! String || g!['tamamlanma'] == null) continue;
      if ((alanDegeri(ek, 'etiketler')! as List).isEmpty) continue;
      final sonraki = sonrakiKimlik(seri, biten);
      if (!_o.kayitlar['gorev']!.containsKey(sonraki)) continue;
      // İzi varsa kişi onun etiketlerine dokunmuştur.
      if (_k.izler.containsKey(ekKimligi(sonraki))) continue;
      _ekeYaz(sonraki, {
        'etiketler': (ek['etiketler'], _kb.izleri(e)['etiketler']!.zaman),
      });
    }
  }

  /// Kaydı kalkan ekler silinir, kaydı daha gelmemiş olanlar bekletilir.
  void _ekleriDuzelt() {
    for (final MapEntry(key: e, value: ek) in _ekler.entries.toList()) {
      final kayit = ek['kayit']! as String;
      if (_ortaktaVar(kayit)) continue;
      if (bitti || (_ob.isaret(kayit)?.silindi ?? false)) {
        _sil(_kb, e);
      } else {
        _kb.butunuSakla('ek', e);
      }
    }
  }

  /// Yeni gelen ortak liste, kişinin listelerinin sonunda durur.
  void _siraVer() {
    final yeniler = [
      for (final MapEntry(key: l, value: a) in _o.kayitlar['liste']!.entries)
        if (a['son'] == null && !_k.izler.containsKey(ekKimligi(l))) l,
    ]..sort();
    if (yeniler.isEmpty) return;
    var son = [
      for (final a in [..._k.kayitlar['liste']!.values, ..._ekler.values])
        alanDegeri(a, 'sira')! as int,
    ].fold(0, max);
    for (final l in yeniler) {
      _ekeYaz(l, {'sira': (++son, olusmaAni(l))});
    }
  }

  // --- Taşıma ---

  String _yeni(String k) => kisiselKimlik(kisiselAlan, k);

  /// Ortaktan çıkan listenin kişiseldeki kopyası, duruyorsa.
  String? _kopyasi(String liste) =>
      _k.kayitlar['liste']!.containsKey(_yeni(liste)) ? _yeni(liste) : null;

  /// Kişi bu listeyi kişisele almış mı.
  bool _isaretli(String liste) =>
      _k.kayitlar['tasindi']!.containsKey(tasindiKimligi(liste));

  /// 7: [liste]nin burada duran işleri yeniden alınabilir mi. Önceden alınmış
  /// listede eksik iş, silinmiş iştir. Yalnız taşıyan telefon ve taşındığını
  /// şimdi, arada hiçbir şey kaçırmadan öğrenen telefon, orada olmayan işin
  /// hiç alınmadığını bilir.
  bool _hepsiAlinir(String liste) {
    final isaret = tasindiKimligi(liste);
    return !_isaretli(liste) ||
        (_kb.izleri(isaret)['an']?.bekliyor ?? false) ||
        !_kb.tamKopya && !_kb.duranlar.contains(isaret);
  }

  /// Ortaktan çıkmış kaydın bugünkü yeri: kişisele dönmüş, oradan yeniden
  /// paylaşılmış olabilir.
  (Birlestirme, String)? _bul(String tur, String kimlik) {
    var k = kimlik;
    for (var i = 0; i < 8; i++) {
      k = _yeni(k);
      if (_k.kayitlar[tur]!.containsKey(k)) return (_kb, k);
      if (_o.kayitlar[tur]!.containsKey(k)) return (_ob, k);
    }
    return null;
  }

  /// Ortak kaydın kişiseldeki değerleri; [liste] ve [gorev] yeni bağıdır.
  Alanlar _donustur(String tur, Alanlar a, {String? liste, String? gorev}) => {
    ...a,
    if (tur == 'gorev' && liste != null) 'liste': liste,
    if (tur == 'gorev' && liste == null)
      'liste': switch (a['liste']) {
        final String l when _listeVar(l) && !_kapandi(l) => l,
        final String l => _kopyasi(l),
        _ => null,
      },
    if (a['zaman'] case final Map<String, Object?> z)
      'zaman': {
        ...z,
        'seri': switch (z['seri']) {
          final String s => _yeni(s),
          _ => null,
        },
      },
    if (tur == 'alt_gorev')
      'gorev': gorev ?? _bul('gorev', a['gorev']! as String)?.$2 ?? a['gorev'],
  }..remove('son');

  bool _kapandi(String l) =>
      bitti && _o.kayitlar['liste']!.containsKey(l) ||
      _o.kayitlar['liste']![l]?['son'] != null;

  /// Ortak görevi alt görevleri ve etiketleriyle kişisele alır.
  void _gorevKisisele(
    String k,
    Alanlar g,
    List<String> altlar, {
    required String? liste,
    bool hepsi = true,
  }) {
    final y = _kisisele(
      'gorev',
      k,
      g,
      _ob.izleri(k),
      liste: liste,
      hepsi: hepsi,
    );
    if (y != null) {
      for (final a in altlar) {
        _kisisele(
          'alt_gorev',
          a,
          _o.kayitlar['alt_gorev']![a]!,
          _ob.izleri(a),
          gorev: y,
          hepsi: hepsi,
        );
      }
    }
    _ekiSil(k);
  }

  /// Ortak kaydın kişisel kopyasını açar; varsa yeni değerlerini alır. Kopya
  /// kalıcı silinmişse geri gelmez. [hepsi] kapalıysa yalnız hiç
  /// gönderilmemiş kaydın kopyası açılır.
  String? _kisisele(
    String tur,
    String k,
    Alanlar a,
    Map<String, Iz> izler, {
    String? liste,
    String? gorev,
    bool hepsi = true,
  }) {
    final y = _yeni(k);
    final yeni = _donustur(tur, a, liste: liste, gorev: gorev);
    final ek = _ekler[ekKimligi(k)];
    final ekIzleri = ek == null
        ? const <String, Iz>{}
        : _kb.izleri(ekKimligi(k));
    if (!_k.kayitlar[tur]!.containsKey(y)) {
      if (_kb.isaret(y)?.silindi ?? false) return null;
      if (!hepsi && _ob.onceden.contains(k)) return null;
      if (!zorunluAlanlar(tur).every(a.containsKey)) return null;
      _k.kayitlar[tur]![y] = yeni;
      _k.izler[y] = _hepsiBekler(Yer.kisisel, tur, izler);
      // Ek varsa zamanı eşit de olsa değer ondadır.
      for (final alan in const ['etiketler', 'sira']) {
        if (ekIzleri.containsKey(alan)) _k.izler[y]!.remove(alan);
      }
    } else {
      _kat(_kb, tur, y, yeni, izler);
    }
    if (ek != null) _kat(_kb, tur, y, ek, ekIzleri);
    return y;
  }

  /// Kişisel kaydı ortak alana, aynı kimlikle taşır.
  void _ortaga(String tur, String k) {
    final a = _k.kayitlar[tur]![k]!;
    final izler = _kb.izleri(k);
    if (_o.kayitlar[tur]!.containsKey(k)) {
      _ortagaKat(tur, k, a, izler);
    } else {
      final silinmis = _ob.isaret(k);
      _o.kayitlar[tur]![k] = {
        for (final alan in _o.yer.alanlar(tur).values)
          if (a.containsKey(alan)) alan: a[alan],
      };
      _o.izler[k] = {
        ..._hepsiBekler(Yer.ortak, tur, izler),
        if (silinmis?.silindi ?? false)
          isaretAlani: (
            zaman: max(simdi, silinmis!.zaman + 1),
            bekliyor: true,
            silindi: false,
            hazir: null,
          ),
      };
      if (tur == 'gorev' && (alanDegeri(a, 'etiketler')! as List).isNotEmpty) {
        _ekeYaz(k, {
          'etiketler': (
            a['etiketler'],
            izler['etiketler']?.zaman ?? _enEski(izler),
          ),
        });
      }
    }
    _sil(_kb, k);
  }

  /// Kaydın bütün alanları, değiştikleri anla gönderilir. Hiç değişmemiş alan
  /// kaydın ilk anını alır.
  Map<String, Iz> _hepsiBekler(Yer yer, String tur, Map<String, Iz> izler) => {
    for (final alan in yer.alanlar(tur).values)
      if (alan != 'son')
        alan: Birlestirme.bekleyen(izler[alan]?.zaman ?? _enEski(izler)),
  };

  int _enEski(Map<String, Iz> izler) => [
    for (final MapEntry(key: alan, value: i) in izler.entries)
      if (alan != isaretAlani) i.zaman,
  ].fold(simdi, min);

  static Map<String, Iz> _bekleyenler(Map<String, Iz> izler) => {
    for (final MapEntry(key: alan, value: i) in izler.entries)
      if (alan != isaretAlani && i.bekliyor) alan: i,
  };

  /// [y] kaydı, [izler]deki daha yeni değerleri alır.
  void _kat(
    Birlestirme b,
    String tur,
    String y,
    Alanlar a,
    Map<String, Iz> izler,
  ) {
    final kayit = b.defter.kayitlar[tur]![y]!;
    final eski = b.izleri(y);
    for (final alan in {...b.defter.yer.alanlar(tur).values}) {
      final zaman = izler[alan]?.zaman;
      if (zaman == null || !a.containsKey(alan)) continue;
      if (zaman <= (eski[alan]?.zaman ?? 0)) continue;
      kayit[alan] = a[alan];
      eski[alan] = Birlestirme.bekleyen(zaman);
    }
  }

  /// [_kat], ortak kayda; yalnız kişinin gördüğü alanlar ekine gider.
  void _ortagaKat(String tur, String k, Alanlar a, Map<String, Iz> izler) {
    _kat(_ob, tur, k, a, izler);
    final alan = switch (tur) {
      'gorev' => 'etiketler',
      'liste' => 'sira',
      _ => null,
    };
    if (izler[alan] case final i? when a.containsKey(alan)) {
      _ekeYaz(k, {alan!: (a[alan], i.zaman)});
    }
  }

  /// Ortaktan çıkmış [kayit]ın ekinde bekleyenler, bugünkü yerine geçer.
  void _ekiKat(String kayit, Alanlar ek, Map<String, Iz> izler) {
    for (final tur in const ['gorev', 'liste']) {
      switch (_bul(tur, kayit)) {
        case (final b, final y) when b == _kb:
          _kat(_kb, tur, y, ek, izler);
        case (_, final y):
          _ekeYaz(y, {
            for (final alan in const ['etiketler', 'sira'])
              if (izler[alan] case final i?) alan: (ek[alan], i.zaman),
          });
        case null:
      }
    }
  }

  // --- Ekler ---

  bool _ortaktaVar(String kayit) =>
      _o.kayitlar['gorev']!.containsKey(kayit) ||
      _o.kayitlar['liste']![kayit] != null && !_kapandi(kayit);

  /// Ortak kaydın ekine daha yeni [degerler]i yazar; ek yoksa açar.
  void _ekeYaz(String kayit, Map<String, (Object?, int)> degerler) {
    if (degerler.isEmpty) return;
    final e = ekKimligi(kayit);
    final izler = _kb.izleri(e);
    final ek = _ekler[e] ??= {'kayit': kayit};
    final ilk = degerler.values.map((d) => d.$2).reduce(min);
    izler['kayit'] ??= Birlestirme.bekleyen(ilk);
    if (izler[isaretAlani] case (
      silindi: true,
      :final zaman,
      bekliyor: _,
      hazir: _,
    )) {
      izler[isaretAlani] = (
        zaman: max(simdi, zaman + 1),
        bekliyor: true,
        silindi: false,
        hazir: null,
      );
    }
    for (final MapEntry(key: alan, value: (deger, zaman)) in degerler.entries) {
      if (zaman <= (izler[alan]?.zaman ?? 0)) continue;
      ek[alan] = deger;
      izler[alan] = Birlestirme.bekleyen(zaman);
    }
  }

  void _ekiSil(String kayit) {
    if (_ekler.containsKey(ekKimligi(kayit))) _sil(_kb, ekKimligi(kayit));
  }

  // --- Yardımcılar ---

  void _sil(Birlestirme b, String k) =>
      b.birak(k, max(simdi, b.enYeni(k) + 1), bekliyor: true);

  /// Görev → alt görevleri.
  Map<String, List<String>> _altlar([Defter? d]) {
    final altlar = <String, List<String>>{};
    for (final MapEntry(key: a, value: alt)
        in (d ?? _o).kayitlar['alt_gorev']!.entries) {
      (altlar[alt['gorev']! as String] ??= []).add(a);
    }
    return altlar;
  }
}
