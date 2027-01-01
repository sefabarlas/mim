import 'dart:convert';
import 'dart:typed_data';

import 'package:mim/features/esitleme/domain/sifreleme.dart';

/// Dolaptaki bir dosyanın adı ve ne zaman konduğu.
typedef DolapDosyasi = ({String kimlik, String ad, DateTime olusma});

/// Kişinin kendi Drive'ında veya iCloud'unda Mim'e ayrılmış yer. Yalnız
/// [AnahtarYeriHatasi] atar.
abstract interface class Dolap {
  /// Duran bütün dosyalar, sırasız.
  Future<List<DolapDosyasi>> listele();

  /// Dosyanın içi; arada silindiyse `null`.
  Future<List<int>?> oku(DolapDosyasi dosya);

  /// Yeni dosya koyar.
  Future<void> koy(String ad, List<int> icerik);

  /// Siler; zaten yoksa bir şey yapmaz.
  Future<void> sil(DolapDosyasi dosya);
}

/// Anahtarın durduğu yere erişilemedi. Hiçbiri "anahtar yok" demek değildir;
/// hesap adresi ve ayrıntı taşımaz.
sealed class AnahtarYeriHatasi implements Exception {
  const new(this._ad);

  final String _ad;

  @override
  String toString() => _ad;
}

/// Drive izni verilmemiş veya geri alınmış.
final class IzinYok extends AnahtarYeriHatasi {
  /// Hata.
  const new() : super('IzinYok');
}

/// Telefonda iCloud kapalı.
final class IcloudKapali extends AnahtarYeriHatasi {
  /// Hata.
  const new() : super('IcloudKapali');
}

/// Drive'da veya iCloud'da yer kalmamış.
final class YerDolu extends AnahtarYeriHatasi {
  /// Hata.
  const new() : super('YerDolu');
}

/// Yanıt alınamadı; sonra yeniden denenir.
final class AnahtarYerineUlasilamadi extends AnahtarYeriHatasi {
  /// Hata.
  const new() : super('AnahtarYerineUlasilamadi');
}

/// Görevleri açan anahtarın kişinin kendi hesabındaki kopyası. Anahtar başına
/// bir dosya durur; adı anahtarın izinin başını taşır.
class AnahtarYeri {
  /// [_dolap]taki yer.
  const new(this._dolap);

  static const _onEk = 'mim-anahtar-';
  static const _bicim = 1;

  final Dolap _dolap;

  /// İzi [iz] olan anahtar; yoksa `null`. [iz] verilmezse (hesapta daha veri
  /// yokken) duranların en eskisi.
  Future<Uint8List?> bul(Uint8List? iz) async {
    final ad = iz == null ? null : _ad(iz);
    final dosyalar =
        [
          for (final d in await _dolap.listele())
            if (ad == null ? d.ad.startsWith(_onEk) : d.ad == ad) d,
        ]..sort((a, b) {
          final once = a.olusma.compareTo(b.olusma);
          return once != 0 ? once : a.kimlik.compareTo(b.kimlik);
        });
    for (final d in dosyalar) {
      final anahtar = _coz(await _dolap.oku(d));
      if (anahtar == null) continue;
      if (iz == null || _ayni((await Sifreleme.kur(anahtar)).iz, iz)) {
        return anahtar;
      }
    }
    return null;
  }

  /// [anahtar]ı koyar ve geri okuyup denetler. Zaten duruyorsa bir şey yapmaz.
  Future<void> koy(Uint8List anahtar) async {
    final iz = (await Sifreleme.kur(anahtar)).iz;
    if (await bul(iz) != null) return;
    await _dolap.koy(
      _ad(iz),
      utf8.encode(
        jsonEncode({'bicim': _bicim, 'anahtar': base64Url.encode(anahtar)}),
      ),
    );
    if (await bul(iz) == null) throw const AnahtarYerineUlasilamadi();
  }

  /// Hesapta daha veri yokken kullanılacak anahtar: duranların en eskisi,
  /// hiç yoksa [uret]ilen. Yazdıktan sonra yeniden bakılır; aynı anda giren iki
  /// telefon böylece aynı anahtarda buluşur.
  Future<Uint8List> bulVeyaKoy(Uint8List Function() uret) async {
    if (await bul(null) case final duran?) return duran;
    await koy(uret());
    return await bul(null) ?? (throw const AnahtarYerineUlasilamadi());
  }

  /// İzi [iz] olan anahtarı siler. Aynı yerde başka bir Mim hesabınınki de
  /// durabilir; ona dokunulmaz.
  Future<void> sil(Uint8List iz) async {
    final ad = _ad(iz);
    for (final d in await _dolap.listele()) {
      if (d.ad == ad) await _dolap.sil(d);
    }
  }

  static String _ad(Uint8List iz) =>
      _onEk +
      [for (final b in iz.take(8)) b.toRadixString(16).padLeft(2, '0')].join();

  static Uint8List? _coz(List<int>? icerik) {
    if (icerik == null) return null;
    try {
      if (jsonDecode(utf8.decode(icerik)) case {
        'bicim': _bicim,
        'anahtar': final String metin,
      }) {
        final anahtar = base64Url.decode(metin);
        return anahtar.length == 32 ? anahtar : null;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  static bool _ayni(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
