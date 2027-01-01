import 'dart:math';

/// Eşitlemeyi durduran durum; `hesap.durum` içinde adıyla durur.
enum HesapDurumu {
  /// Bu telefon hesaptan çıkarılmış; yeniden giriş gerekir.
  cikarildi,

  /// Hesaptaki veriyi açan anahtar bulunamadı.
  acilamadi,

  /// Bu Mim sunucu için eski.
  guncelle,

  /// Hesabın yeri doldu.
  dolu;

  /// [ad]ı bu olan durum; tanınmıyorsa `null`.
  static HesapDurumu? oku(String? ad) => values.asNameMap()[ad];

  /// Kişi bir şey yapmadan yeniden denemek boşuna mı.
  bool get bekler => this == cikarildi || this == acilamadi;
}

/// Eşitleyicinin şu an yaptığı.
sealed class Etkinlik {
  const new();
}

/// Bir şey yapmıyor.
final class Duruyor extends Etkinlik {
  /// Etkinlik.
  const new();
}

/// Sunucudakini okuyor.
final class Aliyor extends Etkinlik {
  /// Etkinlik.
  const new([this.oran = 0]);

  /// İlk okumada gelenin bütüne oranı, 0–1; sonrakilerde 0.
  final double oran;
}

/// Bekleyenleri gönderiyor.
final class Gonderiyor extends Etkinlik {
  /// [toplam], başlarken bekleyen kayıt sayısıdır.
  const new(this.toplam);

  /// Başlarken bekleyen.
  final int toplam;
}

/// Son deneme sunucuya ulaşamadı.
final class Ulasamadi extends Etkinlik {
  /// Etkinlik.
  const new({required this.internetYok});

  /// Telefonun interneti mi yok.
  final bool internetYok;
}

/// Bir eşitleme denemesinin sonu.
sealed class EsitlemeSonu {
  const new();
}

/// Okundu ve gönderildi.
final class Bitti extends EsitlemeSonu {
  /// Son.
  const new();
}

/// Ulaşılamadı; sonra yeniden denenir.
final class Olmadi extends EsitlemeSonu {
  /// Son.
  const new({this.bekle});

  /// Sunucunun istediği en az bekleme.
  final Duration? bekle;
}

/// Yapılacak bir şey yok: girilmemiş veya kişiyi bekliyor.
final class Durdu extends EsitlemeSonu {
  /// Son.
  const new();
}

/// Ekranların gösterdiği hâl.
sealed class EsitlemeHali {
  const new();
}

/// Bu telefon hesaptan çıkarılmış.
final class Cikarildi extends EsitlemeHali {
  /// Hâl.
  const new();
}

/// Anahtar yok; hesaptaki görevler açılamıyor.
final class Acilamadi extends EsitlemeHali {
  /// Hâl.
  const new();
}

/// Mim güncellenmeden eşitlenmez.
final class SurumEski extends EsitlemeHali {
  /// Hâl.
  const new();
}

/// Hesabın yeri dolu.
final class Doldu extends EsitlemeHali {
  /// Hâl.
  const new();
}

/// Hesaptaki görevler ilk kez geliyor.
final class Geliyor extends EsitlemeHali {
  /// Hâl.
  const new([this.oran = 0]);

  /// Gelenin bütüne oranı, 0–1.
  final double oran;
}

/// Değişiklikler gidiyor.
final class Gidiyor extends EsitlemeHali {
  /// Hâl.
  const new(this.giden, this.toplam);

  /// Gönderilen kayıt sayısı.
  final int giden;

  /// Gönderilecek kayıt sayısı.
  final int toplam;
}

/// Her şey eşit.
final class Esitlendi extends EsitlemeHali {
  /// Hâl.
  const new(this.an);

  /// Son eşitleme.
  final DateTime an;
}

/// Gönderilemeyen değişiklik var.
final class Bekliyor extends EsitlemeHali {
  /// Hâl.
  const new(this.sayi, {required this.internetYok});

  /// Bekleyen kayıt sayısı.
  final int sayi;

  /// Telefonun interneti mi yok; değilse sunucuya ulaşılamıyor.
  final bool internetYok;
}

/// Hesabın saklanan durumu ile o anki etkinlikten görünecek hâl.
EsitlemeHali esitlemeHali({
  required HesapDurumu? durum,
  required DateTime? sonEsitleme,
  required int bekleyen,
  required Etkinlik etkinlik,
}) => switch ((durum, etkinlik, sonEsitleme)) {
  (HesapDurumu.cikarildi, _, _) => const Cikarildi(),
  (HesapDurumu.acilamadi, _, _) => const Acilamadi(),
  (HesapDurumu.guncelle, _, _) => const SurumEski(),
  (HesapDurumu.dolu, _, _) => const Doldu(),
  (_, Gonderiyor(:final toplam), _) => Gidiyor(
    max(0, toplam - bekleyen),
    max(toplam, bekleyen),
  ),
  (_, Ulasamadi(:final internetYok), final son)
      when bekleyen > 0 || son == null =>
    Bekliyor(bekleyen, internetYok: internetYok),
  (_, Aliyor(:final oran), null) => Geliyor(oran),
  (_, _, null) => const Geliyor(),
  (_, _, final son?) =>
    bekleyen > 0 ? Bekliyor(bekleyen, internetYok: false) : Esitlendi(son),
};
