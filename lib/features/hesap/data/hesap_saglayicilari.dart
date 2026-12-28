import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hesap/data/drive_dolabi.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';
import 'package:mim/features/hesap/data/icloud_dolabi.dart';
import 'package:mim/features/hesap/data/kasa.dart';
import 'package:mim/features/hesap/data/kimlik.dart';

/// Mim'in sunucusu ve Google istemcileri. Derlemede verilir.
typedef HesapAyari = ({Uri sunucu, GoogleIstemcileri google});

/// Derlemede verilenlerden ayar; biri eksikse veya adres güvenli değilse
/// `null`.
HesapAyari? hesapAyariOku({
  required String sunucu,
  required String googleSunucu,
  required String googleIphone,
  required bool ios,
}) {
  final adres = Uri.tryParse(sunucu);
  if (adres == null || !HttpSunucu.guvenli(adres)) return null;
  if (googleSunucu.isEmpty || (ios && googleIphone.isEmpty)) return null;
  return (
    sunucu: adres,
    google: (
      sunucu: googleSunucu,
      iphone: googleIphone.isEmpty ? null : googleIphone,
    ),
  );
}

/// Bu derlemenin hesap ayarı; yoksa Mim hesapsız çalışır.
final hesapAyariSaglayici = Provider<HesapAyari?>(
  (ref) => hesapAyariOku(
    sunucu: const String.fromEnvironment('MIM_SUNUCU'),
    googleSunucu: const String.fromEnvironment('MIM_GOOGLE_SUNUCU'),
    googleIphone: const String.fromEnvironment('MIM_GOOGLE_IPHONE'),
    ios: defaultTargetPlatform == TargetPlatform.iOS,
  ),
);

/// Oturumun durduğu yer; testler bellektekini verir.
final kasaSaglayici = Provider<Kasa>((ref) => const TelefonKasasi());

/// Google ve Apple pencereleri; testler sahtesini verir.
final hesapKimligiSaglayici = Provider<Kimlik?>((ref) {
  final ayar = ref.watch(hesapAyariSaglayici);
  return ayar == null ? null : TelefonKimligi(ayar.google);
});

/// Bu telefonun hesabı; hesapsız derlemede `null`.
final hesapSaglayici = Provider<Hesap?>((ref) {
  final ayar = ref.watch(hesapAyariSaglayici);
  final kimlik = ref.watch(hesapKimligiSaglayici);
  if (ayar == null || kimlik == null) return null;
  return Hesap(
    ref.watch(veritabaniSaglayici),
    kasa: ref.watch(kasaSaglayici),
    kimlik: kimlik,
    baglan: (jeton) => HttpSunucu(ayar.sunucu, jeton: jeton),
    drive: (hesap, {required sor}) => DriveDolabi(
      jetonAl: () => kimlik.driveJetonu(hesap, sor: sor),
      jetonBirak: kimlik.driveJetonuBirak,
    ),
    icloud: defaultTargetPlatform == TargetPlatform.iOS
        ? const IcloudDolabi()
        : null,
    telefonAdi: telefonAdi,
    simdi: ref.watch(saatSaglayici),
    silindi: () => telefonuTazele(ref),
  );
});
