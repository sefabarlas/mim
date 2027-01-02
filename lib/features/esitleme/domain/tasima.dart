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
  /// [bitti] ortak alanın olmadığını, [simdiBitti] bu eşitlemede bittiğini
  /// söyler.
  new(
    this._kb,
    this._ob, {
    required this.kisiselAlan,
    required this.simdi,
    this.bitti = false,
    this.simdiBitti = false,
  });

  final Birlestirme _kb;
  final Birlestirme _ob;

  /// Ortaktan dönen kayıtların kimliği bundan türer.
  final String kisiselAlan;

  /// UTC milisaniye.
  final int simdi;

  /// Ortak alan yok mu.
  final bool bitti;

  /// Ortak alan bu eşitlemede mi bitti.
  final bool simdiBitti;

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

  /// Silindi bilgisinin sunucuda durduğu 90 günden, saat farkları için biraz
  /// kısa.
  static final int _yakin = const Duration(days: 85).inMilliseconds;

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
      // Kişi adı yalnız ortak alandadır.
      for (final k in [...?_k.kayitlar[tur]?.keys]) {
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
          // ondan sonra yedekten geri gelen durur: bütün alanları yenidir veya
          // kişiselde yeniden açılmıştır.
          if (_enEski(_kb.izleri(k)) > zaman) continue;
          if (_kb.isaret(k)
              case (silindi: false, zaman: final acilma, bekliyor: _, hazir: _)
              when acilma > zaman) {
            continue;
          }
          _sil(_kb, k);
        }
      }
    }
  }

  /// 4: başka telefonun taşıdığı işin burada bekleyen değişiklikleri.
  void _dusenler() {
    for (final MapEntry(key: k, value: d) in _kb.dusenler.entries.toList()) {
      final bekleyenler = _bekleyenler(d.izler);
      if (d.tur == 'ek') {
        final kayit = d.alanlar['kayit']! as String;
        if (!_ortaktaVar(kayit)) _ekiKat(kayit, d.alanlar, bekleyenler);
      } else if (_o.kayitlar[d.tur]?.containsKey(k) ?? false) {
        _ortagaKat(d.tur, k, d.alanlar, bekleyenler);
      } else if (!_o.kayitlar.containsKey(d.tur)) {
        continue;
      } else if (_bul(d.tur, k) case (final b, final y)) {
        // Paylaşılıp kişisele dönmüş.
        _kat(b, d.tur, y, _donustur(d.tur, d.alanlar), bekleyenler);
      } else if (simdiBitti && d.tur == 'gorev') {
        _gorulmedenBiten(k, d);
      }
    }
    for (final b in [_kb, _ob]) {
      for (final MapEntry(key: k, value: d) in b.gecKalanlar.entries) {
        if (!_o.kayitlar.containsKey(d.tur)) continue;
        if (b == _kb && _o.kayitlar[d.tur]!.containsKey(k)) {
          _ortagaKat(d.tur, k, d.alanlar, d.izler);
        } else if (_bul(d.tur, k) case (final yeri, final y)) {
          _kat(yeri, d.tur, y, _donustur(d.tur, d.alanlar), d.izler);
        }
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
    _dusenKisisele(_ob, k, d, liste: _kopyasi(l));
  }

  /// Öbür telefon işi paylaşmış, ortaklık burada görülmeden bitmiş olabilir.
  /// Silinmesinden ayırt edilemez; çöpte değilse durur. Kimliği, paylaşan
  /// telefonun da bulacağı kimliktir.
  void _gorulmedenBiten(String k, Dusen d) {
    if (d.alanlar['silinme'] != null) return;
    final l = d.alanlar['liste'];
    _dusenKisisele(
      _kb,
      k,
      d,
      liste: switch (_kb.dusenler[l]) {
        final liste? => _kisisele(
          'liste',
          l! as String,
          liste.alanlar,
          liste.izler,
        ),
        null => null,
      },
    );
  }

  /// Düşen işi alt görevleriyle yeni kimliğine alır.
  void _dusenKisisele(
    Birlestirme b,
    String k,
    Dusen d, {
    required String? liste,
  }) {
    final y = _kisisele('gorev', k, d.alanlar, d.izler, liste: liste);
    if (y == null) return;
    for (final MapEntry(key: a, value: alt) in b.dusenler.entries) {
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
      if (_o.kayitlar['gorev']!.containsKey(g)) {
        _ortaga('alt_gorev', a);
        continue;
      }
      if (_k.kayitlar['gorev']!.containsKey(g)) continue;
      switch (_bul('gorev', g)) {
        case (final b, final y) when b == _kb:
          _kisisele('alt_gorev', a, alt, _kb.izleri(a), gorev: y);
          _sil(_kb, a);
        case (_, final y):
          _kb.duzelt(a, alt, 'gorev', y);
          _ortaga('alt_gorev', a);
        case null:
      }
    }
    for (final MapEntry(key: a, value: alt)
        in _o.kayitlar['alt_gorev']!.entries.toList()) {
      final g = alt['gorev']! as String;
      if (_o.kayitlar['gorev']!.containsKey(g)) continue;
      switch (_bul('gorev', g)) {
        case (final b, final y) when b == _kb:
          _kisisele('alt_gorev', a, alt, _ob.izleri(a), gorev: y);
          // Görev orada duruyorsa karşı taraf alt görevi daha almamış olabilir.
          _ob.isaret(g)?.silindi ?? false ? _sil(_ob, a) : _o.unut(a);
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
    var altlar = _altlar();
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
        if (_gorevKisisele(k, g, gorevAltlari, liste: yeni, hepsi: hepsi)) {
          altlar = _altlar();
        }
        // Bu listeye burada taşınmış, karşı taraf daha bilmiyorsa iş onda eski
        // listesinde durur; yeniden okununca burada da görünür.
        final bilinmiyor = _tasindigiBilinmiyor(k);
        if (bilinmiyor) _ob.eksik = true;
        // Kapanışı ilk kez gören kişi karşı taraftır: `son`u koyan, işaretini
        // ondan önce gönderir. Ortak alanı karşı taraf boşaltır.
        for (final s in [k, ...gorevAltlari]) {
          // Alt görev yeniden paylaşılmış göreve geçtiyse ortakta durur.
          final gorev = _o.kayitlar['alt_gorev']![s]?['gorev'];
          if (gorev != null && gorev != k) continue;
          ilkKez && !bitti && !bilinmiyor ? _sil(_ob, s) : _o.unut(s);
        }
      }
      for (final MapEntry(key: k, value: g) in _k.kayitlar['gorev']!.entries) {
        if (g['liste'] == l) _kb.duzelt(k, g, 'liste', yeni);
      }
      if (ilkKez) {
        final isaret = tasindiKimligi(l);
        _k.kayitlar['tasindi']![isaret] = {'an': simdi};
        _kb.izleri(isaret)['an'] = Birlestirme.bekleyen(
          max(simdi, _canlanma(l)),
        );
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

  /// [gorev] burada başka listeye taşınmış, karşı taraf daha bilmiyor mu.
  bool _tasindigiBilinmiyor(String gorev) =>
      !bitti &&
      _o.esitlenen.contains(gorev) &&
      (_ob.izleri(gorev)['liste']?.bekliyor ?? false);

  /// 9: listesi ortak alanda olmayan ortak iş. Eski kimliğindeki değişiklik
  /// yeni kaydın listesini de kaldırabilir; kalkan kalmayana kadar bakılır.
  void _kalkanlar() {
    final saklanan = _ob.saklananlar();
    bool kalkti(String k, Object? l) =>
        (l == null || !_o.kayitlar['liste']!.containsKey(l)) &&
        // Listesi veya bir alanı bu sürümde okunamıyor olabilir.
        (bitti || !saklanan.contains(k) && !saklanan.contains(l));
    while (true) {
      final kalkanlar = [
        for (final MapEntry(key: k, value: g) in _o.kayitlar['gorev']!.entries)
          if (kalkti(k, g['liste'])) k,
      ];
      if (kalkanlar.isEmpty) return;
      final altlar = _altlar();
      for (final k in kalkanlar) {
        final g = _o.kayitlar['gorev']![k]!;
        final l = g['liste'] as String?;
        final gorevAltlari = altlar[k] ?? const <String>[];
        // Kişisel listeye elle konan iş ortaktan bilerek çıkarılmıştır.
        final bilinmiyor =
            l != null &&
            _tasindigiBilinmiyor(k) &&
            (_ob.onceden.contains(k) || !_k.kayitlar['liste']!.containsKey(l));
        if (bilinmiyor) _ob.eksik = true;
        final duruyordu =
            _ob.duranlar.contains(k) ||
            _kb.duranlar.contains(k) ||
            // Listesinden burada çıkarıldı.
            (_ob.izleri(k)['liste']?.bekliyor ?? false);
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
        final silinir =
            duruyordu &&
            !bitti &&
            !bilinmiyor &&
            (l == null || !_ob.onceden.contains(k));
        for (final s in [k, ...gorevAltlari]) {
          // Alt görev yeniden paylaşılmış göreve geçtiyse ortakta durur.
          final gorev = _o.kayitlar['alt_gorev']![s]?['gorev'];
          if (gorev != null && gorev != k) continue;
          // Karşı tarafın da gördüğü iş silinmez; onu o da kişisele alır.
          silinir ? _sil(_ob, s) : _o.unut(s);
        }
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

  /// Kişi bu listeyi kişisele almış mı. Kapandıktan sonra, bunu görmeyen bir
  /// telefondan yeniden paylaşılmış liste alınmış sayılmaz.
  bool _isaretli(String liste) {
    final isaret = tasindiKimligi(liste);
    return _k.kayitlar['tasindi']!.containsKey(isaret) &&
        _canlanma(liste) <= (_k.izler[isaret]?['an']?.zaman ?? 0);
  }

  /// Ortak listenin silindikten sonra yeniden açıldığı an; hiç silinmediyse 0.
  int _canlanma(String liste) => switch (_ob.isaret(liste)) {
    (silindi: false, :final zaman, bekliyor: _, hazir: _) => zaman,
    _ => 0,
  };

  /// 7: [liste]nin burada duran işleri yeniden alınabilir mi. Kişisel kopyası
  /// da silindi bilgisi de olmayan iş, ya hiç alınmamıştır ya da silineli 90
  /// günü geçmiştir. Liste yakında alındıysa ilkidir.
  bool _hepsiAlinir(String liste) {
    final isaret = tasindiKimligi(liste);
    return !_isaretli(liste) ||
        simdi - (_k.izler[isaret]?['an']?.zaman ?? 0) < _yakin;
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

  /// Ortaktan çıkan kaydın kopyası sonradan kalıcı silinmiş mi.
  bool _kopyasiSilinmis(String kimlik) {
    var k = kimlik;
    for (var i = 0; i < 8; i++) {
      k = _yeni(k);
      if (_ob.isaret(k)?.silindi ?? false) return true;
      if (_kb.isaret(k)?.silindi ?? false) return true;
    }
    return false;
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
      if (gorev ?? a['gorev'] case final String g)
        'gorev': gorev ?? _bul('gorev', g)?.$2 ?? g,
  }..remove('son');

  bool _kapandi(String l) =>
      bitti && _o.kayitlar['liste']!.containsKey(l) ||
      _o.kayitlar['liste']![l]?['son'] != null;

  /// İş alınmış, sonra yeniden paylaşılmış: burada bekleyenler bugünkü yerine,
  /// [b] alanındaki [y] kaydına geçer.
  void _yenidenPaylasilana(
    String k,
    Alanlar g,
    List<String> altlar,
    Birlestirme b,
    String y, {
    required bool hepsi,
  }) {
    _kat(b, 'gorev', y, _donustur('gorev', g), _bekleyenler(_ob.izleri(k)));
    for (final a in altlar) {
      final alt = _o.kayitlar['alt_gorev']![a]!;
      final izler = _bekleyenler(_ob.izleri(a));
      if (_bul('alt_gorev', a) case (final yeri, final yeni)) {
        _kat(yeri, 'alt_gorev', yeni, _donustur('alt_gorev', alt), izler);
      } else if (!_kopyasiSilinmis(a) && (hepsi || !_ob.onceden.contains(a))) {
        b == _kb
            ? _kisisele('alt_gorev', a, alt, _ob.izleri(a), gorev: y)
            : _ob.duzelt(a, alt, 'gorev', y);
      }
    }
  }

  /// Ortak görevi alt görevleri ve etiketleriyle kişisele alır. Alt görevleri
  /// yeniden paylaşılmış göreve geçebildiyse `true`.
  bool _gorevKisisele(
    String k,
    Alanlar g,
    List<String> altlar, {
    required String? liste,
    bool hepsi = true,
  }) {
    if (_bul('gorev', k) case (final b, final y)
        when b == _ob || y != _yeni(k)) {
      _yenidenPaylasilana(k, g, altlar, b, y, hepsi: hepsi);
      return b == _ob;
    }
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
    return false;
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
    // Kişiselde kimin yapacağı yoktur.
    final yeni = _donustur(tur, a, liste: liste, gorev: gorev)
      ..remove('yapacak');
    final ek = _ekler[ekKimligi(k)];
    final ekIzleri = ek == null
        ? const <String, Iz>{}
        : _ekinki(tur, _kb.izleri(ekKimligi(k)));
    if (!_k.kayitlar[tur]!.containsKey(y)) {
      if (_kb.isaret(y)?.silindi ?? false) return null;
      // Baştan okunanın da alınıp alınmadığı bilinemez.
      if (!hepsi && (_ob.tamKopya ? _o.esitlenen : _ob.onceden).contains(k)) {
        return null;
      }
      if (!zorunluAlanlar(tur).every(a.containsKey)) return null;
      _k.kayitlar[tur]![y] = yeni;
      _k.izler[y] = _hepsiBekler(Yer.kisisel, tur, izler);
      // Ek varsa zamanı eşit de olsa değer ondadır.
      ekIzleri.keys.forEach(_k.izler[y]!.remove);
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
    _ekeYaz(k, {
      for (final MapEntry(key: alan, value: i) in _ekinki(tur, izler).entries)
        if (a.containsKey(alan)) alan: (a[alan], i.zaman),
    });
  }

  /// Ortaktan çıkmış [kayit]ın ekinde bekleyenler, bugünkü yerine geçer.
  void _ekiKat(String kayit, Alanlar ek, Map<String, Iz> izler) {
    for (final tur in const ['gorev', 'liste']) {
      switch (_bul(tur, kayit)) {
        case (final b, final y) when b == _kb:
          _kat(_kb, tur, y, ek, _ekinki(tur, izler));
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

  /// [izler]den, [tur] kaydın ekinde duran alanınki. Yeniden açılan ekin
  /// bütün alanları gider; işin ekindeki sıranın değeri yoktur.
  static Map<String, Iz> _ekinki(String tur, Map<String, Iz> izler) {
    final ekte = switch (tur) {
      'gorev' => 'etiketler',
      'liste' => 'sira',
      _ => null,
    };
    return {
      for (final MapEntry(key: alan, value: i) in izler.entries)
        if (alan == ekte) alan: i,
    };
  }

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
