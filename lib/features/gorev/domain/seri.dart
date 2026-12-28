import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:uuid/uuid.dart';

/// Gece bu saatten önce yapılan iş, önceki güne sayılır.
const _gunDonumu = 4;

/// [an] zamanında yapılan işin sayıldığı gün.
Gun isGunu(DateTime an) => Gun.an(an).ekle(an.hour < _gunDonumu ? -1 : 0);

/// [biten] seferden sonra açılacak seferin kimliği; alt görevlerde de böyle.
///
/// Rastgele değildir: aynı işi iki telefonda bitirmek iki sefer açmasın. Günden
/// de hesaplanmaz: iki telefonda ayrı günlerde bitirilebilir.
String sonrakiKimlik(String seri, String biten) =>
    const Uuid().v5(Namespace.nil.value, '$seri/$biten');

/// Tekrarlayan görevin bağlı olduğu seri. Serinin aynı anda tek açık görevi
/// vardır; erteleme görevin zamanını değiştirir, buradaki günü ve saati
/// değiştirmez.
final class Seri {
  /// Seriyi kurar.
  const new({
    required this.kimlik,
    required this.tekrar,
    required this.tarih,
    this.saat,
  });

  /// UUID v7; serinin bütün seferlerinde aynıdır.
  final String kimlik;

  /// Tekrar kuralı.
  final Tekrar tekrar;

  /// Bu seferin düzendeki günü.
  final Gun tarih;

  /// Serinin saati; saatsizse `null`.
  final GunSaati? saat;

  /// Bu sefer [bitis] anında bitince sıradaki seferin günü. Arada kaçan
  /// seferler birikmez.
  Gun sonraki(DateTime bitis) {
    final gun = tekrar.sonraki(tarih, sonra: isGunu(bitis));
    final gecti = saat != null && !gun.saatte(saat!).isAfter(bitis);
    return gecti ? tekrar.sonraki(tarih, sonra: Gun.an(bitis)) : gun;
  }

  /// Bu sefer bitmese de hatırlatılacak sonraki zamanlar, sonu gelmeden:
  /// görevin şimdiki anı olan [sonra]'nın gününden sonra ve [enErken]'den önce
  /// olmayanlar.
  ///
  /// "Bitince" türünde sonraki zaman iş bitmeden bilinmez; saatsiz seri
  /// hatırlatmaz. İkisinde de boştur.
  Iterable<DateTime> sonrakiler({
    required DateTime sonra,
    required DateTime enErken,
  }) sync* {
    final saat = this.saat;
    if (saat == null || tekrar is BitinceTekrar) return;
    final alt = Gun.an(enErken).ekle(-1);
    final ustu = isGunu(sonra);
    var gun = tekrar.sonraki(
      tarih,
      sonra: alt.compareTo(ustu) < 0 ? ustu : alt,
    );
    while (true) {
      final an = gun.saatte(saat);
      if (an.isAfter(sonra) && !an.isBefore(enErken)) yield an;
      gun = tekrar.sonraki(gun, sonra: gun);
    }
  }
}
