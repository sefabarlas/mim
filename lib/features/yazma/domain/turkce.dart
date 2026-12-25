/// Türkçe küçük harf: "YARIN" → "yarın", "İğne" → "iğne".
///
/// Uzunluk hiç değişmez. Dart'ın `toLowerCase` işlevi "İ" harfini iki birim
/// yapar; işaretlerin yeri metindeki yere göre tutulduğu için bu kayma olurdu.
String kucult(String s) {
  final sonuc = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final harf = s[i];
    final kucuk = switch (harf) {
      'İ' => 'i',
      'I' => 'ı',
      _ => harf.toLowerCase(),
    };
    sonuc.write(kucuk.length == 1 ? kucuk : harf);
  }
  return sonuc.toString();
}

const _isaretsizler = {
  'ç': 'c',
  'ğ': 'g',
  'ı': 'i',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
};

/// Küçük harfli ve Türkçe işaretsiz: "Çöp" → "cop", "IŞIK" → "isik".
String isaretsiz(String s) =>
    kucult(s).replaceAllMapped(RegExp('[çğıöşü]'), (e) => _isaretsizler[e[0]]!);

/// "yemekten", "okuldan", "9’dan", "Ali'den".
final _cikmaEki = RegExp(r"(?:..d|.[fstkçşhp]t|.['’‘][dt])[ae]n$");

/// "-den" ile biter ama bir şeyin sonrasını anlatmaz: "yeniden ara".
const _cikmaDegil = {
  'yeniden', 'aniden', 'birden', 'neden', //
  // Bunlar zaten şimdidir: "şu andan 15 dakika sonra".
  'andan', 'şimdiden', 'bugünden',
};

/// Küçük harfli [sozcuk] "-den, -dan, -ten, -tan" ekiyle bir başlangıç
/// gösteriyorsa doğrudur; ardından gelen "15 dakika sonra" ona bağlıdır.
bool cikmaEkli(String sozcuk) =>
    !_cikmaDegil.contains(sozcuk) && _cikmaEki.hasMatch(sozcuk);

/// 1'den 10'a kadar sayıların adı, sırayla.
const sayiAdlari = [
  'bir', 'iki', 'üç', 'dört', 'beş', 'altı', 'yedi', 'sekiz', 'dokuz', 'on', //
];

const _alfabe = 'abcçdefgğhıijklmnoöpqrsştuüvwxyz';

/// Türk alfabesine göre karşılaştırır; büyük küçük harfe bakmaz. Harf olmayan
/// işaretler harflerden önce gelir.
int turkceSirala(String a, String b) {
  final x = kucult(a);
  final y = kucult(b);
  for (var i = 0; i < x.length && i < y.length; i++) {
    if (x[i] == y[i]) continue;
    final fark = _alfabe.indexOf(x[i]).compareTo(_alfabe.indexOf(y[i]));
    return fark != 0 ? fark : x[i].compareTo(y[i]);
  }
  return x.length.compareTo(y.length);
}
