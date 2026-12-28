/// Bir işin yeniden denenmeden önceki beklemesi. Telefonun saati geri alınırsa
/// biter; yoksa eşitleme günlerce durabilirdi.
class Bekleme {
  /// Sunucu daha uzununu istese de geçilmez.
  static const enCok = Duration(minutes: 15);

  DateTime? _basi;
  Duration _sure = .zero;

  /// [an]dan başlayarak [sure] kadar, en çok [enCok] bekletir.
  void baslat(DateTime an, Duration sure) {
    _basi = an;
    _sure = sure > enCok ? enCok : sure;
  }

  /// [an]da kalan süre; beklenmiyorsa `null`.
  Duration? kalan(DateTime an) {
    final basi = _basi;
    if (basi == null) return null;
    final gecen = an.difference(basi);
    if (gecen.isNegative || gecen >= _sure) return null;
    return _sure - gecen;
  }
}
