import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/features/hesap/data/drive_dolabi.dart';
import 'package:mim/features/hesap/data/haber_alici.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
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

/// Telefonun bildirim adresi; testler sahtesini verir.
final bildirimAdresiSaglayici = Provider<BildirimAdresi?>(
  (ref) => switch (ref.watch(hesapAyariSaglayici)) {
    null => null,
    final ayar => TelefonAdresi(ayar.sunucu),
  },
);

/// Bu Mim ekransız mı uyandı: bildirim, telefonun açılması, bildirim düğmesi.
final arkadaSaglayici = Provider<bool>((ref) => false);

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
    kur: () => ref.read(telefonEsitleyiciSaglayici).esitle(),
    adres: ref.watch(bildirimAdresiSaglayici),
    okununca: () => ref.read(gorevDeposuSaglayici).bekleyenleriAl(),
    arkada: ref.watch(arkadaSaglayici),
  );
});

/// Gelen bildirimi karşılayan; hesapsız derlemede `null`.
final haberAliciSaglayici = Provider<HaberAlici?>((ref) {
  final hesap = ref.watch(hesapSaglayici);
  return hesap == null
      ? null
      : HaberAlici(
          hesap,
          ref.watch(gorevDeposuSaglayici),
          ref.watch(ayarDeposuSaglayici),
          ref.watch(bildirimlerSaglayici),
          ref.watch(telefonEsitleyiciSaglayici),
          simdi: ref.watch(saatSaglayici),
        );
});

/// Hesabın ekranlarda görünen hâli; hesapsız derlemede `null`.
final hesapBilgisiSaglayici = StreamProvider<HesapBilgisi?>(
  (ref) => ref.watch(hesapSaglayici)?.izle() ?? Stream.value(null),
);

/// Hesap ekranlarından başlatılan işin hâli.
enum HesapIsi {
  /// İş yok.
  yok,

  /// Kişinin yanıtı bekleniyor.
  soruyor,

  /// İş sürüyor.
  suruyor,
}

/// Aynı anda tek iş sürer. Ekrandan çıkılsa da sürdüğü için ekranda durmaz.
class HesapIsiDenetimi extends Notifier<HesapIsi> {
  Saglayici? _giren;

  /// Süren iş girişse neyle girildiği.
  Saglayici? get giren => _giren;

  @override
  HesapIsi build() => HesapIsi.yok;

  /// Başka iş yoksa başlar; giriş ise [giren] neyle girildiğidir.
  bool basla([Saglayici? giren]) {
    if (state != HesapIsi.yok) return false;
    _giren = giren;
    state = HesapIsi.suruyor;
    return true;
  }

  /// [soru] yanıtlanana kadar iş sürüyor görünmez.
  Future<T> sor<T>(Future<T> Function() soru) async {
    state = HesapIsi.soruyor;
    try {
      return await soru();
    } finally {
      if (ref.mounted) state = HesapIsi.suruyor;
    }
  }

  /// İş bitti.
  void bitir() {
    _giren = null;
    if (ref.mounted) state = HesapIsi.yok;
  }
}

/// Süren hesap işi.
final hesapIsiSaglayici = NotifierProvider<HesapIsiDenetimi, HesapIsi>(
  HesapIsiDenetimi.new,
);

/// Bu telefon bir hesapta mı; çıkarılmışsa değildir.
final hesaptaSaglayici = Provider<bool>(
  (ref) => switch (ref.watch(hesapBilgisiSaglayici).value) {
    Girilmis(hal: Cikarildi()) => false,
    Girilmis() => true,
    _ => false,
  },
);
