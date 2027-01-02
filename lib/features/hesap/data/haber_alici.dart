import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/data/telefon_esitleyici.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/haber_bildirimi.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/shared/telefon_hatasi.dart';

/// Mim kapalıyken veya arkadayken gelen bildirimi karşılar: haberi gösterir,
/// işi yazar, hatırlatmasını kurar.
class HaberAlici {
  /// `simdi` şu anki yerel zamanı verir.
  const new(
    this._hesap,
    this._depo,
    this._ayarlar,
    this._bildirimler,
    this._telefon, {
    required this._simdi,
  });

  final Hesap _hesap;
  final GorevDeposu _depo;
  final AyarDeposu _ayarlar;
  final Bildirimler _bildirimler;
  final TelefonEsitleyici _telefon;
  final DateTime Function() _simdi;

  /// Uyanınca: [gelen] bildirimin verisidir, yalnız eşitlemek için uyanıldıysa
  /// boştur. Haber eşitlemeyi beklemez; o an eşitlenemese de görünür.
  /// Eşitlenemediyse `false` döner, sonra yeniden denenir.
  Future<bool> uyan(Map<String, String>? gelen) async {
    if (gelen != null) {
      try {
        await _goster(gelen);
      } on Object catch (e, iz) {
        TelefonHatasi.bildir(e, iz);
      }
    }
    final son = await _hesap.esitle();
    // İş bu arada alınmış veya geri alınmış olabilir; bildirimi kalkar.
    await _telefon.esitle();
    return son is! Olmadi;
  }

  Future<void> _goster(Map<String, String> gelen) async {
    final h = await _hesap.haberAc(gelen);
    if (h == null || !await _bildirimler.izinVar()) return;
    final tur = h.icerik.tur;
    if (tur.sessiz && !await _ayarlar.acik(Ayar.haberler)) return;
    if (h.okundu && !await _gecerli(h.icerik)) return;
    final verildi = tur == HaberTuru.verildi;
    final duran = (await _bildirimler
        .haberler())[haberNo(h.icerik.gorev, verildi: verildi)];
    // Aynı bildirim iki kez gelebilir, eskisi yenisinden sonra da gelebilir.
    if (duran != null && duran >= h.sira) return;
    await _bildirimler.goster(
      Bildirim.haber(
        h.icerik,
        sira: h.sira,
        an: _simdi(),
        gizli: await _ayarlar.acik(Ayar.adiGizle),
        karsiAd: h.karsiAd,
      ),
    );
  }

  /// Değişikliği önceden gören telefonda haber hâlâ doğru mu.
  Future<bool> _gecerli(HaberIcerigi h) async => switch (h.tur) {
    HaberTuru.verildi => (await _depo.banaVerilenler()).contains(h.gorev),
    HaberTuru.saat => await _depo.bende(h.gorev),
    HaberTuru.birakti || HaberTuru.alindi || HaberTuru.bitti => true,
  };
}
