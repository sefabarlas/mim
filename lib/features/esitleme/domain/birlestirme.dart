import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/yazma/domain/turkce.dart';

/// Bir alanın veya kaydın eşitleme durumu; `degisiklik` satırı.
typedef Iz = ({int zaman, bool bekliyor, bool? silindi, Uint8List? hazir});

/// Bu sürümün yazamadığı şifreli değer; `yabanci` satırı.
typedef Yabanci = ({
  Uint8List kayit,
  Uint8List etiket,
  int zaman,
  Uint8List veri,
});

/// Eşitlenen her şeyin bellekteki hâli.
class Defter {
  /// Tür → kimlik → alanlar.
  final Map<String, Map<String, Alanlar>> kayitlar = {
    for (final t in esitlenenTurler) t: {},
  };

  /// Kimlik → alan → durum; [isaretAlani] kaydın kendisidir.
  final Map<String, Map<String, Iz>> izler = {};

  /// Sunucuya ulaştığı bilinen kayıtlar.
  final Set<String> esitlenen = {};

  /// (Kimlik, etiket) → değer.
  final Map<(String, String), Yabanci> yabancilar = {};

  /// Kaydın türü; telefonda yoksa `null`.
  String? turu(String kimlik) {
    for (final MapEntry(key: tur, value: k) in kayitlar.entries) {
      if (k.containsKey(kimlik)) return tur;
    }
    return null;
  }
}

/// Sunucudan gelen, açılmış tek bilgi.
sealed class Gelen {
  const new(this.kimlik, this.zaman);

  /// Kaydın telefondaki kimliği.
  final String kimlik;

  /// Değişiklik anı.
  final int zaman;
}

/// Kayıt kalıcı silinmiş.
final class GelenSilindi extends Gelen {
  /// Bilgi.
  const new(super.kimlik, super.zaman);
}

/// Silinmiş kayıt geri gelmiş; bütün alanları arkasından gelir.
final class GelenCanlandi extends Gelen {
  /// Bilgi.
  const new(super.kimlik, super.zaman);
}

/// Bir alanın değeri. [saklanan], daha önce yazılamayıp bekletilmiş demektir.
final class GelenAlan extends Gelen {
  /// Bilgi.
  const new(
    super.kimlik,
    super.zaman, {
    required this.tur,
    required this.alan,
    required this.deger,
    required this.ham,
    this.saklanan = false,
  });

  /// Kaydın türü.
  final String tur;

  /// Eşitlenen alan.
  final String alan;

  /// Açılmış değer.
  final Object? deger;

  /// Şifreli hâli; yazılamazsa saklanır.
  final Yabanci ham;

  /// `yabanci` tablosundan mı.
  final bool saklanan;
}

/// Açılamayan veya bu sürümün tanımadığı değer.
final class GelenYabanci extends Gelen {
  /// Bilgi.
  new(String kimlik, this.ham) : super(kimlik, ham.zaman);

  /// Şifreli hâli.
  final Yabanci ham;
}

/// Gelenleri [Defter]e işler.
///
/// Sonuç yalnız eldeki veriye bağlıdır: aynı değerleri alan iki telefon aynı
/// düzeltmeleri aynı zamanla yazar, birbirini sonsuza kadar düzeltmez.
class Birlestirme {
  /// [tamKopya] sunucudaki her şeyin geldiğini, [butun] sunucuda görülmemiş
  /// bir şey kalmadığını söyler; [ayarAl] yalnız girişten sonraki ilk okumada
  /// açıktır.
  new(
    this._d, {
    required this.simdi,
    required this.butun,
    this.tamKopya = false,
    this.ayarAl = false,
    Set<String>? vazgecilen,
  }) : vazgecilen = vazgecilen ?? {},
       _onceden = {..._d.esitlenen};

  final Defter _d;

  /// Telefonun saati, UTC milisaniye.
  final int simdi;

  /// Sunucudaki her şey geldi mi.
  final bool tamKopya;

  /// Eksik görünen kayıt gerçekten yok mu.
  final bool butun;

  /// Gelen ayarlar alınsın mı.
  final bool ayarAl;

  /// Silinmesinden vazgeçilen bir kaydın eski alanları eksik: her şey
  /// sıfırdan okunmalı.
  bool eksik = false;

  /// Silinmesinden vazgeçilen kayıtlar. [eksik] yüzünden yeniden okununca alt
  /// görevleri tanımak için sonraki [Birlestirme]ye verilir.
  final Set<String> vazgecilen;

  final Set<String> _onceden;
  var _geriGetirilen = const <String>{};
  final _ham = <(String, String), Yabanci>{};
  final _dokunulan = <String>{};

  /// Yeniden okunurken bırakılan, kaydın onsuz yazılamadığı değerler.
  final _birakilan = <(String, String), (Object?, Iz?)>{};

  /// Bu sırada kalkan liste ve etiketlerin adları: onlara bağlı kalan iş, aynı
  /// adlı olana geçer.
  final _kalkanAdlar = <String, String>{};

  /// [gelenler]i sırasıyla işler, sonra kuralları uygular.
  void isle(List<Gelen> gelenler) {
    _silmedenVazgec(gelenler);
    _geriGetirilen = _geriGetirilenler(gelenler);
    if (tamKopya) {
      _d.esitlenen.clear();
      _d.yabancilar.clear();
    }
    for (final g in gelenler) {
      // Silinen kaydın başka değeri gelmez; geri dönerse eldekiyle döner.
      if (_dokunulan.add(g.kimlik) && tamKopya && g is! GelenSilindi) {
        _beklemeyenleriBirak(g.kimlik);
      }
      switch (g) {
        case GelenSilindi():
          _silindi(g);
        case GelenCanlandi():
          _canlandi(g);
        case GelenAlan():
          _alan(g);
        case GelenYabanci():
          _canliSay(g.kimlik);
          _sakla(g.kimlik, g.ham);
      }
    }
    if (tamKopya) _gelmeyenleriBirak();
    _eksikleriSakla();
    if (butun) {
      _ayniAdlilariBirlestir('liste');
      _ayniAdlilariBirlestir('etiket');
    }
    _baglariDuzelt();
    if (butun) _serileriDuzelt();
  }

  /// Bu telefonun bekleyen silmesi, ondan sonra yeniden açılmış veya geri
  /// getirilmiş kaydı silmesin; silmeden vazgeçilir:
  ///
  /// - Sunucuda canlanmış kayıt.
  /// - Çöpten geri getirilmiş görev.
  /// - Hesaplanan kimlikli sonraki sefer: burada “Tamamla, geri al” yapılmış,
  ///   öbür telefon habersizce aynısını açmış. Silinseydi seri sessizce
  ///   biterdi. Yeniden açılan kaydın adı ve bağı birlikte yazılır, düzenlenen
  ///   kayıttan böyle ayrılır.
  void _silmedenVazgec(List<Gelen> gelenler) {
    final yeniler = <String, Set<String>>{};
    for (final g in gelenler) {
      final k = g.kimlik;
      if (!_silmesiBekliyor(k) || g.zaman <= _isaret(k)!.zaman) continue;
      switch (g) {
        case GelenCanlandi():
          // Bütün alanları arkasından gelir.
          _d.izler.remove(k);
        case GelenAlan(tur: 'gorev', alan: 'silinme', deger: null):
          _vazgec(k);
        case GelenAlan(:final alan) when hesaplanmisKimlik(k):
          final gelen = (yeniler[k] ??= {})..add(alan);
          if (gelen.contains('ad') &&
              (gelen.contains('zaman') || gelen.contains('gorev'))) {
            _vazgec(k);
          }
        case _:
      }
    }
    // Görevle birlikte silinmiş alt görevler onunla döner.
    for (final g in gelenler) {
      if (g is GelenAlan &&
          g.tur == 'alt_gorev' &&
          g.alan == 'gorev' &&
          vazgecilen.contains(g.deger) &&
          _silmesiBekliyor(g.kimlik)) {
        _vazgec(g.kimlik);
      }
    }
  }

  void _vazgec(String kimlik) {
    _d.izler.remove(kimlik);
    vazgecilen.add(kimlik);
    eksik = eksik || !tamKopya;
  }

  /// Çöpten geri getirilmiş ama daha gönderilmemiş görevler; öbür telefonun
  /// daha eski silmesi onları ve alt görevlerini silmez.
  Set<String> _geriGetirilenler(List<Gelen> gelenler) {
    final silinenler = {
      for (final g in gelenler)
        if (g is GelenSilindi) g.kimlik: g.zaman,
      if (tamKopya)
        for (final k in _onceden.difference({
          for (final g in gelenler) g.kimlik,
        }))
          k: 0,
    };
    return {
      for (final MapEntry(key: k, value: silme) in silinenler.entries)
        if (_d.kayitlar['gorev']![k] case final gorev?
            when gorev['silinme'] == null)
          if (_d.izler[k]?['silinme'] case final i?
              when i.bekliyor && i.zaman > silme)
            k,
    };
  }

  bool _geriGetirildi(String tur, String kimlik) =>
      _geriGetirilen.contains(kimlik) ||
      tur == 'alt_gorev' &&
          _geriGetirilen.contains(_d.kayitlar[tur]![kimlik]!['gorev']);

  Map<String, Iz> _izleri(String kimlik) => _d.izler[kimlik] ??= {};

  Iz? _isaret(String kimlik) => _d.izler[kimlik]?[isaretAlani];

  bool _silmesiBekliyor(String kimlik) => switch (_isaret(kimlik)) {
    (bekliyor: true, silindi: true, zaman: _, hazir: _) => true,
    _ => false,
  };

  bool _canlanmasiBekliyor(String kimlik) => switch (_isaret(kimlik)) {
    (bekliyor: true, silindi: false, zaman: _, hazir: _) => true,
    _ => false,
  };

  void _silindi(GelenSilindi g) {
    final k = g.kimlik;
    if (_silmesiBekliyor(k)) return;
    // Bu telefonun sunucuya ulaştığını bilmediği iş, başka telefonda silinmiş
    // olsa da durur.
    final tur = _d.turu(k);
    final hicGitmedi =
        !_onceden.contains(k) && _izleri(k).values.any((i) => i.bekliyor);
    if (tur != null && (hicGitmedi || _geriGetirildi(tur, k))) {
      _canlandir(tur, k, g.zaman);
      return;
    }
    if (_canlanmasiBekliyor(k) && _isaret(k)!.zaman > g.zaman) return;
    _birak(k, g.zaman);
  }

  void _canlandir(String tur, String kimlik, int silme) {
    final izler = _izleri(kimlik);
    final alanlar = _d.kayitlar[tur]![kimlik]!;
    for (final alan in {...alanlar.keys, ...izler.keys}) {
      if (alan == isaretAlani) continue;
      izler[alan] = _bekleyen(izler[alan]?.zaman ?? olusmaAni(kimlik));
    }
    izler[isaretAlani] = (
      zaman: max(simdi, silme + 1),
      bekliyor: true,
      silindi: false,
      hazir: null,
    );
  }

  void _canlandi(GelenCanlandi g) {
    final k = g.kimlik;
    _d.esitlenen.add(k);
    if (_isaret(k)?.bekliyor ?? false) return;
    _izleri(k)[isaretAlani] = (
      zaman: max(g.zaman, _isaret(k)?.zaman ?? 0),
      bekliyor: false,
      silindi: false,
      hazir: null,
    );
    _beklemeyenleriBirak(k);
  }

  /// Sunucuda değeri olan kayıt silinmiş değildir.
  void _canliSay(String kimlik) {
    _d.esitlenen.add(kimlik);
    final i = _isaret(kimlik);
    if (i != null && !i.bekliyor && i.silindi!) {
      _izleri(kimlik)[isaretAlani] = (
        zaman: i.zaman,
        bekliyor: false,
        silindi: false,
        hazir: null,
      );
    }
  }

  void _alan(GelenAlan g) {
    final k = g.kimlik;
    _canliSay(k);
    if (_silmesiBekliyor(k)) return;
    final izler = _izleri(k);
    final eski = izler[g.alan];
    if (g.saklanan && eski != null && g.zaman <= eski.zaman) return;
    if (eski != null && eski.bekliyor) {
      final ayni = g.zaman == eski.zaman && _ayni(_d.kayitlar[g.tur]![k], g);
      // Bekleyen daha yeniyse veya eşitlik sunucuda bozulacaksa o durur.
      if (g.zaman <= eski.zaman && !ayni) return;
    }
    if (g.tur == 'ayar') {
      if (ayarAl) _ayarlariAl(g.deger! as Map<String, Object?>);
    } else {
      (_d.kayitlar[g.tur]![k] ??= {})[g.alan] = g.deger;
    }
    izler[g.alan] = (
      zaman: g.zaman,
      // Canlanan kaydın bütün alanları aynı istekte gider.
      bekliyor: _canlanmasiBekliyor(k),
      silindi: null,
      hazir: null,
    );
    _ham[(k, g.alan)] = g.ham;
    _d.yabancilar.remove(_anahtar(k, g.ham));
  }

  static bool _ayni(Alanlar? kayit, GelenAlan g) =>
      kayit != null &&
      jsonEncode(alanDegeri(kayit, g.alan)) == jsonEncode(g.deger);

  void _ayarlariAl(Map<String, Object?> gelen) {
    final ayar = _d.kayitlar['ayar']!;
    final duran = ayar[ayarKaydi]?['tercihler'] as Map<String, Object?>?;
    ayar[ayarKaydi] = {
      'tercihler': {...gelen, ...?duran},
    };
  }

  void _sakla(String kimlik, Yabanci ham) =>
      _d.yabancilar[_anahtar(kimlik, ham)] = ham;

  static (String, String) _anahtar(String kimlik, Yabanci ham) =>
      (kimlik, base64Encode(ham.etiket));

  /// Bekleyenler dışında kaydın bütün alanlarını boşaltır; arkasından gelenler
  /// yazılır.
  void _beklemeyenleriBirak(String kimlik) {
    if (kimlik == ayarKaydi) return;
    final izler = _izleri(kimlik);
    final tur = _d.turu(kimlik);
    if (tur != null) {
      final eski = _d.kayitlar[tur]![kimlik]!;
      for (final alan in zorunluAlanlar(tur)) {
        if (!eski.containsKey(alan) || (izler[alan]?.bekliyor ?? false)) {
          continue;
        }
        _birakilan[(kimlik, alan)] = (eski[alan], izler[alan]);
      }
      _d.kayitlar[tur]![kimlik] = {
        for (final MapEntry(key: alan, value: deger) in eski.entries)
          if (izler[alan]?.bekliyor ?? false) alan: deger,
      };
    }
    izler.removeWhere((alan, i) => alan != isaretAlani && !i.bekliyor);
  }

  /// Kaydı kaldırır; ondan yalnız silindi bilgisi kalır.
  void _birak(String kimlik, int zaman, {bool bekliyor = false}) {
    final tur = _d.turu(kimlik);
    final alanlar = _d.kayitlar[tur]?.remove(kimlik);
    if (tur == 'liste' || tur == 'etiket') {
      if (alanlar!['ad'] case final String ad) _kalkanAdlar[kimlik] = ad;
    }
    _d.izler[kimlik] = {
      isaretAlani: (
        zaman: max(zaman, _isaret(kimlik)?.zaman ?? 0),
        bekliyor: bekliyor,
        silindi: true,
        hazir: null,
      ),
    };
    if (!bekliyor) _d.esitlenen.remove(kimlik);
    _d.yabancilar.removeWhere((a, _) => a.$1 == kimlik);
  }

  /// Tam kopyada olmayan eşitlenmiş kayıt silinmiştir; silindi bilgisi 90
  /// günden sonra kalktığı için başka türlü öğrenilemez.
  void _gelmeyenleriBirak() {
    for (final k in _onceden.difference(_d.esitlenen)) {
      if (_dokunulan.contains(k) || (_isaret(k)?.bekliyor ?? false)) continue;
      final tur = _d.turu(k);
      if (k == ayarKaydi) {
        _d.izler.remove(k);
      } else if (tur != null && _geriGetirildi(tur, k)) {
        _canlandir(tur, k, 0);
      } else {
        _birak(k, _enYeni(k));
      }
    }
  }

  int _enYeni(String kimlik) =>
      _izleri(kimlik).values.fold(olusmaAni(kimlik), (z, i) => max(z, i.zaman));

  /// Adı gelmemiş kayıt gösterilemez; gelene kadar saklanır. Telefon eski adı
  /// biliyorsa kayıt onunla durur: kalksaydı gönderilmemiş alt görevleri ve
  /// değişiklikleri de giderdi.
  void _eksikleriSakla() {
    for (final k in _dokunulan) {
      final tur = _d.turu(k);
      if (tur == null) continue;
      final alanlar = _d.kayitlar[tur]![k]!;
      for (final alan in zorunluAlanlar(tur)) {
        if (alanlar.containsKey(alan)) continue;
        if (_birakilan[(k, alan)] case (final deger, final iz)) {
          alanlar[alan] = deger;
          if (iz != null) _izleri(k)[alan] = iz;
        }
      }
      if (zorunluAlanlar(tur).every(alanlar.containsKey)) continue;
      _butunuSakla(tur, k);
    }
  }

  void _butunuSakla(String tur, String kimlik) {
    for (final alan in _d.kayitlar[tur]!.remove(kimlik)!.keys) {
      if (_ham[(kimlik, alan)] case final ham?) _sakla(kimlik, ham);
    }
    _izleri(kimlik).removeWhere((alan, _) => alan != isaretAlani);
  }

  /// Aynı adla iki telefonda açılanlardan kimliği küçük olan kalır.
  void _ayniAdlilariBirlestir(String tur) {
    final adli = <String, String>{};
    final yerine = <String, String>{};
    for (final k in _d.kayitlar[tur]!.keys.toList()..sort()) {
      final ad = kucult((_d.kayitlar[tur]![k]!['ad']! as String).trim());
      final kalan = adli.putIfAbsent(ad, () => k);
      if (kalan != k) yerine[k] = kalan;
    }
    if (yerine.isEmpty) return;
    for (final MapEntry(key: k, value: g) in _d.kayitlar['gorev']!.entries) {
      if (tur == 'liste') {
        if (yerine[g['liste']] case final yeni?) _duzelt(k, g, 'liste', yeni);
      } else {
        final eski = _etiketler(g);
        if (eski.any(yerine.containsKey)) {
          _duzelt(
            k,
            g,
            'etiketler',
            {for (final e in eski) yerine[e] ?? e}.toList(),
          );
        }
      }
    }
    for (final k in yerine.keys) {
      _birak(k, _enYeni(k) + 1, bekliyor: true);
    }
  }

  /// Silinmiş veya hiç gelmemiş kayda bağlı kalanlar.
  void _baglariDuzelt() {
    final saklanan = {for (final (k, _) in _d.yabancilar.keys) k};

    /// Kayıt gerçekten yok mu; yoksa henüz mü gelmedi.
    bool yok(String k) =>
        (_isaret(k)?.silindi ?? false) || butun && !saklanan.contains(k);

    for (final MapEntry(key: k, value: g) in _d.kayitlar['gorev']!.entries) {
      if (g['liste'] case final String l
          when !_d.kayitlar['liste']!.containsKey(l)) {
        if (yok(l)) {
          _duzelt(k, g, 'liste', _ayniAdli('liste', l));
        } else {
          _beklet(k, g, 'liste');
        }
      }
      final etiketler = _etiketler(g);
      final eksik = [
        for (final e in etiketler)
          if (!_d.kayitlar['etiket']!.containsKey(e)) e,
      ];
      if (eksik.isEmpty) continue;
      if (eksik.every(yok)) {
        _duzelt(
          k,
          g,
          'etiketler',
          {
            for (final e in etiketler)
              ?eksik.contains(e) ? _ayniAdli('etiket', e) : e,
          }.toList(),
        );
      } else {
        _beklet(k, g, 'etiketler');
      }
    }

    for (final MapEntry(key: k, value: a)
        in _d.kayitlar['alt_gorev']!.entries.toList()) {
      final gorev = a['gorev']! as String;
      if (_d.kayitlar['gorev']!.containsKey(gorev)) continue;
      if (yok(gorev)) {
        _birak(k, _enYeni(k) + 1, bekliyor: true);
      } else {
        _butunuSakla('alt_gorev', k);
      }
    }
  }

  /// Kalkan [kimlik] ile aynı adı taşıyan kayıt.
  String? _ayniAdli(String tur, String kimlik) {
    final ad = _kalkanAdlar[kimlik];
    if (ad == null) return null;
    final aranan = kucult(ad.trim());
    return [
      for (final MapEntry(:key, :value) in _d.kayitlar[tur]!.entries)
        if (kucult((value['ad']! as String).trim()) == aranan) key,
    ].firstOrNull;
  }

  /// Bir serinin tek açık seferi olur: günü ileride olan seride kalır, öbürü
  /// tek seferlik iş olur.
  void _serileriDuzelt() {
    final acik = <Object, List<(String, String)>>{};
    for (final MapEntry(key: k, value: g) in _d.kayitlar['gorev']!.entries) {
      final zaman = g['zaman'] as Map<String, Object?>?;
      final seri = zaman?['seri'];
      if (seri == null || g['tamamlanma'] != null || g['silinme'] != null) {
        continue;
      }
      (acik[seri] ??= []).add((zaman!['seri_tarih']! as String, k));
    }
    for (final seferler in acik.values) {
      if (seferler.length < 2) continue;
      seferler.sort((a, b) {
        final gun = b.$1.compareTo(a.$1);
        return gun != 0 ? gun : b.$2.compareTo(a.$2);
      });
      for (final (_, k) in seferler.skip(1)) {
        final g = _d.kayitlar['gorev']![k]!;
        final zaman = g['zaman']! as Map<String, Object?>;
        _duzelt(k, g, 'zaman', {
          ...varsayilan('zaman')! as Map<String, Object?>,
          'tarih': zaman['tarih'],
          'saat': zaman['saat'],
        });
      }
    }
  }

  void _duzelt(String kimlik, Alanlar kayit, String alan, Object? deger) {
    kayit[alan] = deger;
    final izler = _izleri(kimlik);
    izler[alan] = _bekleyen((izler[alan]?.zaman ?? olusmaAni(kimlik)) + 1);
  }

  /// Bağlandığı kayıt henüz gelmedi; değer gelene kadar saklanır.
  void _beklet(String kimlik, Alanlar kayit, String alan) {
    if (_ham[(kimlik, alan)] case final ham?) {
      _sakla(kimlik, ham);
      _izleri(kimlik).remove(alan);
    }
    kayit.remove(alan);
  }

  static List<String> _etiketler(Alanlar g) =>
      (alanDegeri(g, 'etiketler')! as List).cast();

  static Iz _bekleyen(int zaman) =>
      (zaman: zaman, bekliyor: true, silindi: null, hazir: null);
}
