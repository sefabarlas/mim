import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Cümlede tanınan bilginin türü.
enum IsaretTuru {
  /// Tarih veya saat.
  zaman,

  /// Tekrar.
  tekrar,

  /// Etiket.
  etiket,

  /// Öncelik.
  oncelik,

  /// Liste; yazılandan tanınmaz, yalnız elle seçilir.
  liste,

  /// Kim yapacak; yazılandan tanınmaz, yalnız elle seçilir.
  kim,
}

/// Yazılan metinde tanınan aralık; `metin`, `bas` ile `son` arasıdır.
typedef Isaret = ({int bas, int son, IsaretTuru tur, String metin});

/// Yazılan cümleden anlaşılanlar.
final class Cozum {
  /// Çözümü kurar.
  const new({
    required this.ad,
    this.tarih,
    this.saat,
    this.tekrar,
    this.etiketler = const [],
    this.oncelik = Oncelik.yok,
    this.liste,
    this.kim,
    this.isaretler = const [],
  });

  /// Tanınan sözcükler çıkınca kalan metin; görevin adı.
  final String ad;

  /// Görevin günü.
  final Gun? tarih;

  /// Görevin saati.
  final GunSaati? saat;

  /// Tekrar kuralı; varsa [tarih] serinin ilk günüdür.
  final Tekrar? tekrar;

  /// Etiketler, yazıldığı sırayla.
  final List<String> etiketler;

  /// Öncelik.
  final Oncelik oncelik;

  /// Elle seçilen listenin kimliği.
  final String? liste;

  /// Ortak listedeki işi kimin yapacağı; elle seçilir.
  final Kisi? kim;

  /// Tanınan aralıklar, metindeki sırayla.
  final List<Isaret> isaretler;
}
