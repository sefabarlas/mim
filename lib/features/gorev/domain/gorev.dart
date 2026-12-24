import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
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
    this.seri,
    this.sonrakiHatirlatmalar = const {},
  });

  /// UUID v7.
  final String kimlik;

  /// Yapılacak işin adı.
  final String ad;

  /// Not; yoksa `null`.
  final String? not;

  /// Yapılacağı gün; ertelendiyse yeni günü.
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

  /// Tekrarlıyorsa serisi.
  final Seri? seri;

  /// Serinin bu seferden sonraki zamanları için kurulmuş hatırlatmaların
  /// sıraları. Bu sefer bitmeden sonraki zaman gelirse görev yine hatırlatır.
  final Map<DateTime, Set<int>> sonrakiHatirlatmalar;

  /// Tekrar kuralı.
  Tekrar? get tekrar => seri?.tekrar;

  /// Tarih ve saat birlikte, telefonun bulunduğu yerde; saatsizse `null`.
  DateTime? get an => switch ((tarih, saat)) {
    (final t?, final s?) => t.saatte(s),
    _ => null,
  };

  /// [an]; saatsiz görevde gününün sonu, tarihsizde `null`.
  DateTime? get sonAn => an ?? tarih?.saatte(const GunSaati(23, 59));

  /// "Yarın" denince görevin saati. Bu sefer başka saate ertelenmiş olsa da
  /// serinin sonraki zamanı geldiyse onun saatidir.
  GunSaati? yarinSaati(DateTime simdi) {
    final an = sonAn;
    if (an == null) return saat;
    final sonraki = seri?.sonrakiler(sonra: an, enErken: an).firstOrNull;
    return sonraki == null || sonraki.isAfter(simdi) ? saat : seri!.saat;
  }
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
