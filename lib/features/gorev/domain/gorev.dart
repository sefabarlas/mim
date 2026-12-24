import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Yapılacak iş.
final class Gorev {
  /// Görevi kurar.
  const new({
    required this.kimlik,
    required this.ad,
    this.not,
    this.tarih,
    this.saat,
    this.oncelik = Oncelik.yok,
    this.etiketler = const [],
    this.hatirlatmalar = const {},
  });

  /// UUID v7.
  final String kimlik;

  /// Yapılacak işin adı.
  final String ad;

  /// Not; yoksa `null`.
  final String? not;

  /// Yapılacağı gün.
  final Gun? tarih;

  /// Saati; yalnız [tarih] varken dolu olabilir.
  final GunSaati? saat;

  /// Saatsiz görevlerin sırasını belirler.
  final Oncelik oncelik;

  /// Etiketler, yazıldığı sırayla.
  final List<Etiket> etiketler;

  /// Görevin bu saati için telefona kurulmuş hatırlatmaların sıraları (0, 1,
  /// 2); anı geçmiş olan gelmiştir.
  final Set<int> hatirlatmalar;

  /// Tarih ve saat birlikte, telefonun bulunduğu yerde; saatsizse `null`.
  DateTime? get an => switch ((tarih, saat)) {
    (final t?, final s?) => t.saatte(s),
    _ => null,
  };
}

/// Görevleri gruplayan ad.
final class Etiket {
  /// Etiketi kurar.
  const new({required this.kimlik, required this.ad, required this.renk});

  /// UUID v7.
  final String kimlik;

  /// Yazıldığı gibi ad: "iş".
  final String ad;

  /// Mobil Sistem'deki renk adı: "gri", "gok".
  final String renk;
}
