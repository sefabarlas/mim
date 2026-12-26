/// Çevresindeki noktalama çıkmış, küçük harfli sözcük ve metindeki yeri.
///
/// `kesik`, sözcükten sonra virgül gibi bir duraklama olduğunu söyler.
/// `zayif` sözcük saat gibi görünür ama başka anlama da gelir ("onda",
/// "beşte bir"); yalnız hemen önünde bir zaman varsa saattir.
typedef Sozcuk = ({int bas, int son, String oz, bool kesik, bool zayif});

/// Yazıyla söylenen sayıları rakama çevirir: "on beşte" → "15’te".
///
/// Kalıplar yalnız rakamı bilir; söylenen saat böylece yazılanla aynı yoldan
/// geçer. Birden çok sözcükten oluşan sayı tek sözcük olur, metindeki yeri
/// değişmez. Zaman anlatmayan ek ("onu ara", "ona sor") ve yüzlü sayı olduğu
/// gibi kalır.
///
/// [sesli] ise telefonun rakama çevirdiği kesir de ("5’te 1") zayıftır;
/// dakikası yazan ("9:30’da 3 kişi") kesir olamaz.
List<Sozcuk> sozSayilari(List<Sozcuk> sozcukler, {bool sesli = false}) {
  final sonuc = <Sozcuk>[];
  for (var i = 0; i < sozcukler.length;) {
    final sayi = _oku(sozcukler, i);
    final uzunluk = sayi?.uzunluk ?? 1;
    final cevrilen = sayi == null
        ? _rakam(sozcukler, i, sesli: sesli)
        : _cevir(sozcukler, i, sayi);
    if (cevrilen == null) {
      sonuc.addAll(sozcukler.skip(i).take(uzunluk));
      i += uzunluk;
    } else {
      sonuc.add(cevrilen.sozcuk);
      i += cevrilen.uzunluk;
    }
  }
  return sonuc;
}

typedef _Cevrilen = ({Sozcuk sozcuk, int uzunluk});
typedef _Sayi = ({int n, _Ek ek, int uzunluk});

/// "sekiz", "sekizde", "sekizinde", "sekize", "sekizi", "ayın altısı".
enum _Ek { yalin, de, inde, e, i, si }

const _yazilislar = {
  1: ['bir', 'birde', 'birinde', 'bire', 'biri', 'biri'],
  2: ['iki', 'ikide', 'ikisinde', 'ikiye', 'ikiyi', 'ikisi'],
  3: ['üç', 'üçte', 'üçünde', 'üçe', 'üçü', 'üçü'],
  4: ['dört', 'dörtte', 'dördünde', 'dörde', 'dördü', 'dördü'],
  5: ['beş', 'beşte', 'beşinde', 'beşe', 'beşi', 'beşi'],
  6: ['altı', 'altıda', 'altısında', 'altıya', 'altıyı', 'altısı'],
  7: ['yedi', 'yedide', 'yedisinde', 'yediye', 'yediyi', 'yedisi'],
  8: ['sekiz', 'sekizde', 'sekizinde', 'sekize', 'sekizi', 'sekizi'],
  9: ['dokuz', 'dokuzda', 'dokuzunda', 'dokuza', 'dokuzu', 'dokuzu'],
  10: ['on', 'onda', 'onunda', 'ona', 'onu', 'onu'],
  20: ['yirmi', 'yirmide', 'yirmisinde', 'yirmiye', 'yirmiyi', 'yirmisi'],
  30: ['otuz', 'otuzda', 'otuzunda', 'otuza', 'otuzu', 'otuzu'],
  40: ['kırk', 'kırkta'],
  50: ['elli', 'ellide'],
  60: ['altmış'],
  70: ['yetmiş'],
  80: ['seksen'],
  90: ['doksan'],
};

final Map<_Ek, Map<String, int>> _sozluk = {
  for (final ek in _Ek.values)
    ek: {
      for (final MapEntry(:key, :value) in _yazilislar.entries)
        if (ek.index < value.length) value[ek.index]: key,
    },
};

/// Önünde veya ardında bunlardan biri olan sayı parçadır: "yüz beş".
const _buyukler = {'yüz', 'bin', 'milyon', 'milyar'};

/// "bir" ile sayılan şey: "saat bir tane", "saat bir şey".
final _birSey = RegExp('^(?:şey|daha|iki|kaç|de|da)');

final _sayilan = RegExp(
  '^(?:kişi|tane|adet|lira|tl|euro|dolar|sayfa|soru|gram|kilo|kg|litre|bardak|'
  'şişe|kutu|paket|koli|metre|km|kilometre|dk|dakika|saat|gün|hafta|ay|yıl|'
  r'yaş|yüz|bin|milyon|milyar|kez|defa|kere|derece)(?:l[iıuü]k?|ında)?$',
);

const _aylar = {
  'ocak', 'şubat', 'mart', 'nisan', 'mayıs', 'haziran', //
  'temmuz', 'ağustos', 'eylül', 'ekim', 'kasım', 'aralık',
};

/// Sayıdan sonra gelen [oz], onu saatin dakikası olmaktan çıkarır mı:
/// "saat 9 20 kişi", "saat 10 15 ocak".
bool sayilanMi(String? oz) =>
    oz != null && (_aylar.contains(oz) || _sayilan.hasMatch(oz));

final _ceyrek = RegExp(r'^çe?y?rek$');

/// [oz] "çeyrek" mi. Redmi'nin harf düşürdüğü yazış ("9’a çrek kala") da
/// sayılır; yalnız "kala" ve "geçe" önünde sorulur, orada başka sözcük olmaz.
bool ceyrekMi(String oz) => _ceyrek.hasMatch(oz);

final _yalinRakam = RegExp(r'^\d{1,2}$');
final _ekliRakam = RegExp(r"^\d{1,2}['’‘]?[dt][ea]$");

/// [i] sırasından başlayan sayı. "on beşte" iki sözcüktür; ek sondadır.
_Sayi? _oku(List<Sozcuk> s, int i) {
  if (i >= s.length) return null;
  final onlar = _sozluk[_Ek.yalin]![s[i].oz] ?? 0;
  if (onlar >= 10 && !s[i].kesik && i + 1 < s.length) {
    final birler = _tek(s[i + 1].oz);
    if (birler != null && birler.n < 10) {
      return (n: onlar + birler.n, ek: birler.ek, uzunluk: 2);
    }
  }
  return _tek(s[i].oz);
}

_Sayi? _tek(String oz) {
  for (final MapEntry(key: ek, value: sozler) in _sozluk.entries) {
    if (sozler[oz] case final n?) return (n: n, ek: ek, uzunluk: 1);
  }
  return null;
}

/// Zaman anlatabilen sayının rakamlı hâli; anlatamıyorsa boş.
_Cevrilen? _cevir(List<Sozcuk> s, int i, _Sayi sayi) {
  final sonra = i + sayi.uzunluk;
  final sonrakiler = s[sonra - 1].kesik ? const <Sozcuk>[] : s.sublist(sonra);
  final sonraki = sonrakiler.firstOrNull?.oz;
  if (_buyukler.contains(sonraki) || _yuzluMu(s, i)) return null;

  _Cevrilen kur(String oz, {int fazla = 0, bool zayif = false}) => (
    sozcuk: (
      bas: s[i].bas,
      son: s[sonra + fazla - 1].son,
      oz: oz,
      kesik: s[sonra + fazla - 1].kesik,
      zayif: zayif,
    ),
    uzunluk: sayi.uzunluk + fazla,
  );

  final n = sayi.n;
  switch (sayi.ek) {
    case _Ek.yalin:
      // "Sekiz otuzda".
      if (_oku(sonrakiler, 0) case (:final n, ek: _Ek.de, :final uzunluk)
          when n >= 10 && n < 60 && sayi.n < 24) {
        return kur('${sayi.n}:$n’da', fazla: uzunluk);
      }
      if (_sifirli(s, i, sonrakiler) case final dakika? when sayi.n < 24) {
        return kur('${sayi.n}:0$dakika’da', fazla: 2);
      }
      // Yalın "bir" çoğu zaman sayı değildir: "bir ocak al".
      return n == 1 && !_saatBir(s, i, sonraki) ? null : kur('$n');
    case _Ek.de:
      final kesir = _oku(sonrakiler, 0)?.ek == _Ek.yalin;
      // "Dokuz beşte": dokuzu beş geçe mi, dokuza beş kala mı belli değil.
      final yarim =
          i > 0 &&
          !s[i - 1].kesik &&
          (s[i - 1].oz == 'sıfır' || _oku(s, i - 1)?.ek == _Ek.yalin);
      return kur('$n’da', zayif: n == 1 || n == 10 || kesir || yarim);
    case _Ek.inde:
      return kur('$n’inde');
    case _Ek.e:
      return _dakikali(sonrakiler, 'kala') ? kur('$n’e') : null;
    case _Ek.i || _Ek.si:
      final ayin = s.take(i).any((x) => x.oz == 'ayın');
      return ayin || _dakikali(sonrakiler, 'geçe') ? kur('$n’i') : null;
  }
}

/// "On dört sıfır beşte" ve "saat on dört sıfır beş" içindeki 5.
int? _sifirli(List<Sozcuk> s, int i, List<Sozcuk> sonra) {
  if (sonra.length < 2 || sonra[0].oz != 'sıfır' || sonra[0].kesik) return null;
  final dakika = _tek(sonra[1].oz);
  if (dakika == null || dakika.n > 9) return null;
  final saatli = i > 0 && !s[i - 1].kesik && s[i - 1].oz == 'saat';
  final tamam =
      dakika.ek == _Ek.de ||
      saatli &&
          dakika.ek == _Ek.yalin &&
          (sonra[1].kesik || !sayilanMi(sonra.elementAtOrNull(2)?.oz));
  return tamam ? dakika.n : null;
}

/// "Bir buçukta" ve "saat bir"; "her saat bir bardak" değil.
bool _saatBir(List<Sozcuk> s, int i, String? sonraki) {
  if (sonraki == 'buçukta') return true;
  if (i == 0 || s[i - 1].kesik || s[i - 1].oz != 'saat') return false;
  if (i > 1 && s[i - 2].oz == 'her') return false;
  return !sayilanMi(sonraki) && !_birSey.hasMatch(sonraki ?? '');
}

/// "Yüz elli beş": sayının önündeki sayılar geçilince yüz görünüyor mu.
bool _yuzluMu(List<Sozcuk> s, int i) =>
    i > 0 && !s[i - 1].kesik && _buyukler.contains(s[i - 1].oz);

/// [s], "çeyrek kala" veya "yirmi beş kala" gibi mi başlıyor.
bool _dakikali(List<Sozcuk> s, String son) {
  if (s.isEmpty) return false;
  final uzunluk = switch (s.first.oz) {
    final oz when ceyrekMi(oz) => 1,
    final oz when _yalinRakam.hasMatch(oz) => 1,
    _ => switch (_oku(s, 0)) {
      (ek: _Ek.yalin, :final uzunluk, n: _) => uzunluk,
      _ => null,
    },
  };
  return uzunluk != null && s.length > uzunluk && s[uzunluk].oz == son;
}

/// Telefonun rakama çevirdiği kesir: "5’te 1 indirim".
_Cevrilen? _rakam(List<Sozcuk> s, int i, {required bool sesli}) {
  final x = s[i];
  if (!sesli || x.kesik || i + 1 == s.length) return null;
  final sayiGeliyor =
      _yalinRakam.hasMatch(s[i + 1].oz) || _oku(s, i + 1)?.ek == _Ek.yalin;
  if (!sayiGeliyor || !_ekliRakam.hasMatch(x.oz)) return null;
  return (
    sozcuk: (bas: x.bas, son: x.son, oz: x.oz, kesik: false, zayif: true),
    uzunluk: 1,
  );
}
