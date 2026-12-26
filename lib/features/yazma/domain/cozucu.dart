import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/ek_kaliplari.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/saat_kaliplari.dart';
import 'package:mim/features/yazma/domain/saat_secimi.dart';
import 'package:mim/features/yazma/domain/soz_sayi.dart';
import 'package:mim/features/yazma/domain/tarih_kaliplari.dart';
import 'package:mim/features/yazma/domain/tekrar_kaliplari.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Yazılan cümleden görevin adını, zamanını, etiketlerini ve önceliğini
/// çıkarır.
///
/// Kurallarla çalışır, tahmin etmez: soldan sağa en uzun kalıbı eşler,
/// anlamadığı sözcüğü adda bırakır. İlk tarih, ilk saat ve ilk öncelik alınır.
/// Tekrar ifadesi yarım anlaşılırsa veya iki taneyse cümleden hiç zaman
/// alınmaz.
///
/// [yoksay], kullanıcının kapattığı işaretlerin metnidir. O sözcükler
/// tanınmaz, adda kalır.
///
/// [tekrar], elle seçilen tekrardır; cümledeki tekrarın yerine geçer. Tarih
/// ona uyan ilk güne kayar.
///
/// [sesli], metni telefonun söylenenden yazdığını bildirir. Telefon saati
/// noktayla ve eksiz yazabilir ("yarın 8.15 servis"); klavyede bu saat
/// sayılmaz.
Cozum coz(
  String metin, {
  required DateTime simdi,
  GunBolumleri bolumler = const GunBolumleri(),
  Set<String> yoksay = const {},
  Tekrar? tekrar,
  bool sesli = false,
}) {
  final sozcukler = _gununBolumleri(sozSayilari(_ayir(metin), sesli: sesli));
  final kapali = <int>{};
  while (true) {
    final cozum = _Tarama(
      metin,
      sozcukler,
      kapali,
      simdi: simdi,
      bolumler: bolumler,
      secilen: tekrar,
      sesli: sesli,
    ).coz();
    final kapanan = [
      for (final isaret in cozum.isaretler)
        if (yoksay.contains(isaret.metin))
          for (final (i, s) in sozcukler.indexed)
            if (s.bas >= isaret.bas && s.son <= isaret.son) i,
    ];
    if (kapanan.isEmpty) return cozum;
    kapali.addAll(kapanan);
  }
}

/// Cümlenin baştan sona bir kez okunması.
final class _Tarama {
  new(
    this.metin,
    this.sozcukler,
    this.kapali, {
    required this.simdi,
    required this.bolumler,
    required this.sesli,
    this.secilen,
  });

  final String metin;
  final List<Sozcuk> sozcukler;

  /// Tanınmayacak sözcüklerin sırası.
  final Set<int> kapali;
  final DateTime simdi;
  final GunBolumleri bolumler;

  /// Metin söylenerek mi geldi.
  final bool sesli;

  /// Elle seçilen tekrar.
  final Tekrar? secilen;

  late final Gun _bugun = Gun.an(simdi);
  final _isaretler = <Isaret>[];
  final _etiketler = <String>[];
  Oncelik _oncelik = Oncelik.yok;
  Gun? _tarih;
  YazilanSaat? _yazilan;

  /// Cümledeki tek tekrar ifadesinin yeri ve kendisi; alınınca [_tekrar] olur.
  (int, TekrarEslesmesi)? _tekrarAdayi;
  TekrarEslesmesi? _tekrar;

  /// "2 saat sonra", "15 dakika sonra" yazıldıysa o an; başka zaman aranmaz.
  DateTime? _sonra;
  int _i = 0;

  Cozum coz() {
    final zamanAlinir = _tekrariBul();

    while (_i < sozcukler.length) {
      final tanindi =
          !kapali.contains(_i) &&
          (_etiketAl() ||
              _oncelikAl() ||
              zamanAlinir && (_tekrarAl() || _zamanAl()));
      if (!tanindi) _i++;
    }

    final (tekrar, gun, saat) = switch ((_tekrar, _sonra, _yazilan)) {
      (final t?, _, _) => tekrarSec(
        switch (secilen) {
          final s? => (_) => s,
          null => t.kur,
        },
        baslangic: _tarih ?? _bugun,
        yazilan: _yazilan,
        simdi: simdi,
        bolumler: bolumler,
      ),
      (_, final an?, _) => (null, Gun.an(an), GunSaati(an.hour, an.minute)),
      (_, _, final y?) => _tekrarsiz(
        saatSec(y, tarih: _tarih, simdi: simdi, bolumler: bolumler),
      ),
      _ => (null, _tarih, null),
    };
    return Cozum(
      ad: _ad(metin, _isaretler),
      tarih: tekrar == null ? secilen?.ilk(gun ?? _bugun) ?? gun : gun,
      saat: saat,
      tekrar: tekrar ?? secilen,
      etiketler: List.unmodifiable(_etiketler),
      oncelik: _oncelik,
      isaretler: List.unmodifiable(_isaretler),
    );
  }

  static (Tekrar?, Gun?, GunSaati?) _tekrarsiz((Gun, GunSaati?) z) =>
      (null, z.$1, z.$2);

  /// Tekrar ifadesini arar. Tanınmayan bir tekrar veya ikinci bir ifade varsa
  /// `false` döner; o cümleden zaman alınmaz.
  bool _tekrariBul() {
    for (var i = 0; i < sozcukler.length; i++) {
      final obek = _tekrarObegi(i);
      final e = tekrarEsle(obek);
      if (e == null) {
        if (tekrarMi(obek)) return false;
        continue;
      }
      if (_tekrarAdayi != null) return false;
      _tekrarAdayi = (i, e);
      i += e.uzunluk - 1;
    }
    return true;
  }

  /// "Yarın her pazartesi toplantısını iptal et": gün başta yazıldıysa günü
  /// belli tekrar adın parçasıdır.
  bool _tekrarAl() {
    final aday = _tekrarAdayi;
    if (aday == null || aday.$1 != _i || _sonra != null) return false;
    final e = aday.$2;
    if (e.gunlu && _tarih != null) {
      _i += e.uzunluk;
      return true;
    }
    _tekrar = e;
    // "Her akşam 9.45 ilaç": saat belli değilken akşam da saat olmaz.
    final belirsiz = belirsizSaat(_obek(_i + e.uzunluk), sesli: sesli);
    if (e.bolum case final b? when _yazilan?.bolum == null && !belirsiz) {
      _yazilan = _yazilan?.bolumle(b) ?? YazilanSaat.yalniz(b);
    }
    _al(e.uzunluk, IsaretTuru.tekrar);
    if (e.bolum == null && !sozcukler[_i - 1].kesik) _yanindakiBolumuAl();
    return true;
  }

  bool _etiketAl() {
    final s = sozcukler[_i];
    final ad = etiketEsle(metin.substring(s.bas, s.son));
    if (ad == null) return false;
    if (!_etiketler.any((e) => kucult(e) == kucult(ad))) _etiketler.add(ad);
    _al(1, IsaretTuru.etiket);
    return true;
  }

  bool _oncelikAl() {
    if (_oncelik != Oncelik.yok) return false;
    final oncelik = oncelikEsle(sozcukler[_i].oz);
    if (oncelik == null) return false;
    _oncelik = oncelik;
    _al(1, IsaretTuru.oncelik);
    return true;
  }

  bool _zamanAl() {
    if (_sonra != null) return false;
    return _sonraAl() || _tarihAl() || _saatAl();
  }

  bool _sonraAl() {
    if (_tarih != null || _yazilan != null || _tekrarAdayi != null) {
      return false;
    }
    final onceki = _i == 0 ? null : sozcukler[_i - 1].oz;
    final e = sonraEsle(_obek(_i), onceki: onceki);
    if (e == null) return false;
    // "Yemekten 15 dakika sonra": yemeğin saati bilinmez, süre adda kalır.
    if (_oncekineBagli) {
      _i += e.uzunluk;
      return true;
    }
    _sonra = simdi.add(e.sure);
    _al(e.uzunluk, IsaretTuru.zaman);
    return true;
  }

  /// Önceki sözcük, sıradaki "… sonra" süresinin başlangıcını söylüyor mu?
  bool get _oncekineBagli =>
      _i > 0 && !sozcukler[_i - 1].kesik && cikmaEkli(sozcukler[_i - 1].oz);

  bool _tarihAl() {
    if (_tarih != null || (_tekrar?.gunlu ?? false)) return false;
    final e = tarihEsle(_obek(_i), _bugun, bagli: _oncekineBagli);
    if (e == null) return false;
    _tarih = e.gun;
    _al(e.uzunluk, IsaretTuru.zaman);
    if (!sozcukler[_i - 1].kesik) _yanindakiBolumuAl();
    return true;
  }

  /// Gün bölümü tek başına yalnız günün hemen yanında saattir: "yarın akşam".
  void _yanindakiBolumuAl() {
    final obek = _obek(_i);
    if (obek.isEmpty || saatEsle(obek, sesli: sesli) != null) return;
    final bolum = GunBolumu.bul(obek.first);
    if (bolum == null || _yazilan?.bolum != null) return;
    if (belirsizSaat(obek.sublist(1), sesli: sesli)) return;
    // "Her gün sabah akşam" günde iki kezdir; ikisi de adda kalır.
    if (_tekrar != null && obek.length > 1 && GunBolumu.bul(obek[1]) != null) {
      return;
    }
    _yazilan = _yazilan?.bolumle(bolum) ?? YazilanSaat.yalniz(bolum);
    _al(1, IsaretTuru.zaman);
  }

  bool _saatAl() {
    // "Her akşam ilaç 9’da", "yarın akşam annemi 8’de ara": saat sonradan
    // gelir.
    if (_yazilan?.saat != null) return false;
    final bolum = _yazilan?.bolum;
    final onceki = _i == 0 ? null : sozcukler[_i - 1].oz;
    if (sozcukler[_i].zayif && !_zamanYaninda) return false;
    final e = saatEsle(
      _obek(_i),
      onceki: onceki,
      sesli: sesli,
      zamanYaninda: _zamanYaninda,
    );
    if (e == null) return false;
    // "Yarın akşam sor, sabah 8’de gelecek mi": ikinci bölüm başka bir şeydir.
    if (_tekrar == null && bolum != null && e.saat.bolum != null) {
      _i += e.uzunluk;
      return true;
    }
    _yazilan = bolum == null || e.saat.bolum != null
        ? e.saat
        : e.saat.bolumle(bolum);
    _al(e.uzunluk, IsaretTuru.zaman);
    return true;
  }

  /// Hemen önceki sözcük gün, gün bölümü veya tekrar olarak alındı mı.
  bool get _zamanYaninda {
    if (_i == 0 || sozcukler[_i - 1].kesik) return false;
    final son = sozcukler[_i - 1].son;
    return _isaretler.any(
      (i) =>
          i.son == son &&
          (i.tur == IsaretTuru.zaman || i.tur == IsaretTuru.tekrar),
    );
  }

  /// [i] sırasından başlayan, duraklamayı ve kapalı sözcüğü aşmayan sözcükler.
  List<String> _obek(int i) {
    final obek = <String>[];
    for (var k = i; k < sozcukler.length && k < i + _enUzunKalip; k++) {
      if (kapali.contains(k)) break;
      obek.add(sozcukler[k].oz);
      if (sozcukler[k].kesik) break;
    }
    return obek;
  }

  /// [_obek] gibi, ama tekrar ifadesi kadar uzun ve virgülü aşar: "her
  /// pazartesi, çarşamba ve cuma".
  List<String> _tekrarObegi(int i) {
    final obek = <String>[];
    for (var k = i; k < sozcukler.length && k < i + _enUzunTekrar; k++) {
      if (kapali.contains(k)) break;
      final s = sozcukler[k];
      obek.add(s.oz);
      if (!s.kesik) continue;
      if (metin[s.son] != virgul) break;
      obek.add(virgul);
    }
    return obek;
  }

  /// Sıradaki [uzunluk] sözcüğü işaretler ve geçer. Aralarında yalnız boşluk
  /// olan zaman işaretleri birleşir: "yarın 15’te" tek işarettir.
  void _al(int uzunluk, IsaretTuru tur) {
    var bas = sozcukler[_i].bas;
    final son = sozcukler[_i + uzunluk - 1].son;
    if (_isaretler.lastOrNull case final onceki?
        when tur == IsaretTuru.zaman &&
            onceki.tur == tur &&
            metin.substring(onceki.son, bas).trim().isEmpty) {
      bas = _isaretler.removeLast().bas;
    }
    _isaretler.add((
      bas: bas,
      son: son,
      tur: tur,
      metin: metin.substring(bas, son),
    ));
    _i += uzunluk;
  }
}

final _sozcuk = RegExp(r'''[("“‘«]*([^\s]*?)([.,;:!?)"”»…]*)(?=\s|$)''');

/// En uzun kalıp yedi sözcüktür: "on iki saat kırk beş dakika sonra".
const _enUzunKalip = 7;

/// "her" ve haftanın yedi günü, aralarında "ve" ile.
const _enUzunTekrar = 15;

List<Sozcuk> _ayir(String metin) => [
  for (final parca in RegExp(r'\S+').allMatches(metin))
    if (_sozcuk.matchAsPrefix(parca[0]!) case final es? when es[1] != '')
      (
        bas: parca.start + es[0]!.length - es[2]!.length - es[1]!.length,
        son: parca.start + es[0]!.length - es[2]!.length,
        oz: kucult(es[1]!),
        // "5. ocak" bir bütündür.
        kesik: es[2] != '' && es[2] != '.',
        zayif: false,
      ),
];

/// "Cuma akşamı", "5 ocak sabahı": günün adından sonraki "akşamı", "akşam"
/// diye okunur. Başka yerde ("akşamı planla") adın parçasıdır.
List<Sozcuk> _gununBolumleri(List<Sozcuk> s) => [
  for (final (i, k) in s.indexed)
    if (GunBolumu.iyelikliBul(k.oz) case final b? when _gunAdiBiter(s, i))
      (bas: k.bas, son: k.son, oz: b.ad, kesik: k.kesik, zayif: k.zayif)
    else
      k,
];

/// [i] sırasından hemen önce "cuma", "cuma günü" veya "5 ocak" mı var.
bool _gunAdiBiter(List<Sozcuk> s, int i) {
  if (i == 0 || s[i - 1].kesik) return false;
  final son = s[i - 1].oz;
  if (_gunler.contains(son)) return true;
  if (i == 1 || s[i - 2].kesik) return false;
  final onceki = s[i - 2].oz;
  return son == 'günü' && _gunler.contains(onceki) ||
      _aylar.contains(son) && _ayGunu.hasMatch(onceki);
}

final Set<String> _gunler = {for (final ad in gunAdlari) kucult(ad)};
final Set<String> _aylar = {for (final ad in ayAdlari) kucult(ad)};
final _ayGunu = RegExp(r'^\d{1,2}$');

/// İşaretler çıkınca kalan metin; ortada kalan noktalama ve boşluk da gider.
String _ad(String metin, List<Isaret> isaretler) {
  if (isaretler.isEmpty) return metin.trim();
  final parcalar = <String>[];
  var bas = 0;
  for (final isaret in isaretler) {
    // "kargo (yarın)" boş parantez bırakmaz.
    final sarili =
        isaret.bas > bas &&
        _sarma.hasMatch(metin[isaret.bas - 1] + metin.substring(isaret.son));
    final son = sarili ? isaret.son + 1 : isaret.son;
    parcalar.add(metin.substring(bas, sarili ? isaret.bas - 1 : isaret.bas));
    bas = son + _artik.matchAsPrefix(metin, son)![0]!.length;
  }
  parcalar.add(metin.substring(bas));
  return parcalar
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .join(' ')
      .replaceFirst(RegExp(r'[,;]+$'), '');
}

final _artik = RegExp('[.,;:!?…]*');
final _sarma = RegExp(r'''^(\(\)|""|“”|‘’|«»)''');
