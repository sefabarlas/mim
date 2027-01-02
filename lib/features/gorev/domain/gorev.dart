import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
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
    this.liste,
    this.etiketler = const [],
    this.altGorevler = const [],
    this.tamamlanma,
    this.hatirlatmalar = const {},
    this.seri,
    this.sonrakiHatirlatmalar = const {},
    this.kimde,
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

  /// Listesi; yoksa `null`.
  final Liste? liste;

  /// Etiketler, yazıldığı sırayla.
  final List<Etiket> etiketler;

  /// Alt görevler, sırasıyla.
  final List<AltGorev> altGorevler;

  /// Tamamlandığı an, yerel saatle; açık görevde `null`.
  final DateTime? tamamlanma;

  /// Görevin bu saati için telefona kurulmuş hatırlatmaların sıraları (0, 1,
  /// 2); anı geçmiş olan gelmiştir.
  final Set<int> hatirlatmalar;

  /// Tekrarlıyorsa serisi.
  final Seri? seri;

  /// Serinin bu seferden sonraki zamanları için kurulmuş hatırlatmaların
  /// sıraları. Bu sefer bitmeden sonraki zaman gelirse görev yine hatırlatır.
  final Map<DateTime, Set<int>> sonrakiHatirlatmalar;

  /// Ortak işi kimin yapacağı; belli değilse ve kişisel işte `null`.
  final Kimde? kimde;

  /// Tekrar kuralı.
  Tekrar? get tekrar => seri?.tekrar;

  /// Biten ve toplam alt görev: "2/5"; alt görev yoksa `null`.
  String? get ilerleme => altGorevler.isEmpty
      ? null
      : '${altGorevler.where((a) => a.tamam).length}/${altGorevler.length}';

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

  /// Noktasının rengi.
  final Renk renk;
}

/// Kullanıcının açtığı liste.
final class Liste {
  /// Listeyi kurar.
  const new({
    required this.kimlik,
    required this.ad,
    required this.renk,
    this.ortak = false,
  });

  /// UUID v7.
  final String kimlik;

  /// Yazıldığı gibi ad: "Ev".
  final String ad;

  /// Noktasının rengi.
  final Renk renk;

  /// Birlikte mi kullanılıyor.
  final bool ortak;
}

/// Görevin bir adımı; tarihi ve önceliği yoktur.
final class AltGorev {
  /// Alt görevi kurar.
  const new({required this.kimlik, required this.ad, this.tamam = false});

  /// UUID v7.
  final String kimlik;

  /// Yapılacak adım.
  final String ad;

  /// Bitti mi.
  final bool tamam;
}
