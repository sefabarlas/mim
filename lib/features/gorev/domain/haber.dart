import 'package:meta/meta.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';

/// Karşı tarafa görünen haberler.
enum HaberTuru {
  /// "Sefa sana iş verdi".
  verildi,

  /// "Sefa saati değiştirdi".
  saat,

  /// "Ayşe işi bıraktı".
  birakti,

  /// "Ayşe aldı".
  alindi(sessiz: true),

  /// "Ayşe bitirdi".
  bitti(sessiz: true);

  new({this.sessiz = false});

  /// Ses çıkarmaz; alan kişi ayarlardan kapatabilir.
  final bool sessiz;
}

/// İş açık mı.
enum IsDurumu {
  /// Yapılacak.
  acik,

  /// Tamamlandı.
  bitti,

  /// Çöp kutusunda.
  silindi,
}

/// Ortak işin haber çıkarabilen yanı.
typedef IsHali = ({Yapacak? yapacak, String? zaman, IsDurumu durum});

/// Karşılaştırılan zaman; tarihsiz işte boştur. Değerler veritabanındaki
/// gibidir: `2026-12-25`, `18:00`.
String? isZamani(String? tarih, String? saat) =>
    tarih == null ? null : [tarih, ?saat].join(' ');

/// Değişiklik karşı tarafa nasıl bildirilecek.
@immutable
sealed class Bildirilecek {
  const new();
}

/// Görünen haber.
final class Gorunen extends Bildirilecek {
  /// Haber.
  const new(this.tur);

  /// Ne olduğu.
  final HaberTuru tur;

  @override
  bool operator ==(Object other) => other is Gorunen && other.tur == tur;

  @override
  int get hashCode => tur.hashCode;

  @override
  String toString() => 'Gorunen(${tur.name})';
}

/// Karşıda bir şey görünmez; kapalı telefon hatırlatmasını düzeltsin diye
/// hemen uyandırılır.
final class Sessiz extends Bildirilecek {
  /// Uyandırma.
  const new();

  @override
  bool operator ==(Object other) => other is Sessiz;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'Sessiz';
}

/// İşin karşıya en son giden hâli [once] ile bugünkü hâli arasındaki farktan
/// çıkan en çok bir haber; hiç gitmediyse [once] boştur. Kurallar
/// `dilim-10-aldim.md`, "Hangi haber gider".
Bildirilecek? haberCikar(
  IsHali? once,
  IsHali simdi, {
  required String ben,
  required String karsi,
}) {
  final vardi = once != null && once.durum == IsDurumu.acik;
  final bende = simdi.yapacak?.uye == ben;
  final verilmis = simdi.yapacak?.hal != YapacakHali.kendi;
  if (simdi.durum != IsDurumu.acik) {
    if (!vardi) return null;
    return simdi.durum == IsDurumu.bitti && bende && verilmis
        ? const Gorunen(HaberTuru.bitti)
        : const Sessiz();
  }
  final onceki = vardi ? once.yapacak : null;
  final zamani = simdi.zaman != once?.zaman;
  if (simdi.yapacak?.uye == karsi) {
    if (onceki?.uye != karsi) return const Gorunen(HaberTuru.verildi);
    return zamani ? const Gorunen(HaberTuru.saat) : null;
  }
  if (onceki case Yapacak(:final uye, :final hal)
      when uye == ben && hal != YapacakHali.kendi) {
    if (simdi.yapacak == null) return const Gorunen(HaberTuru.birakti);
    if (bende &&
        hal == YapacakHali.verildi &&
        simdi.yapacak!.hal == YapacakHali.alindi) {
      return const Gorunen(HaberTuru.alindi);
    }
  }
  // Karşıda hatırlatması kurulu olabilen veya kurulması gereken iş.
  if (bende) return vardi && onceki?.uye != ben ? const Sessiz() : null;
  return zamani || onceki != null ? const Sessiz() : null;
}
