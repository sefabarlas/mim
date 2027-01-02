/// Kişinin kiminle birlikte kullandığı.
sealed class BirlikteBilgisi {
  const new({this.adim});

  /// Kişinin karşı tarafta görünen adı; hiç yazmadıysa `null`.
  final String? adim;
}

/// Kimseyle birlikte değil.
final class Yalniz extends BirlikteBilgisi {
  /// Hâl.
  const new({this.ayrilan, super.adim});

  /// Karşı taraf bıraktı ve haberi daha kapatılmadı: adı, bilinmiyorsa boş.
  final String? ayrilan;
}

/// Gönderilen davete daha kimse katılmadı.
final class DavetBekliyor extends BirlikteBilgisi {
  /// Hâl.
  const new(this.bitis, {super.adim});

  /// Bağlantının geçersiz olacağı an.
  final DateTime bitis;
}

/// Biriyle birlikte.
final class Birlikte extends BirlikteBilgisi {
  /// Hâl.
  const new(this.ad, {required this.yeni, this.davetEden = false, super.adim});

  /// Karşıdakinin adı; daha gelmediyse `null`.
  final String? ad;

  /// Katıldığı haberi daha kapatılmadı mı.
  final bool yeni;

  /// Daveti bu kişi mi gönderdi.
  final bool davetEden;
}

/// Ortak alan var ama bu hesabın anahtarıyla açılamıyor; yalnız bırakılabilir.
final class Acilamiyor extends BirlikteBilgisi {
  /// Hâl.
  const new({super.adim});
}
