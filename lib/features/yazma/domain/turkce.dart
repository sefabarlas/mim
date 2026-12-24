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
