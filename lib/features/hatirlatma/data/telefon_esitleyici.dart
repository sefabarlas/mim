import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hizli_erisim/data/widget_yazici.dart';

/// Telefonda Mim adına duran her şeyi görevlerle eşitler: widget ve kurulu
/// bildirimler.
class TelefonEsitleyici {
  /// Verilen ikisini çalıştırır.
  const new(this._kurucu, this._widget);

  final HatirlatmaKurucu _kurucu;
  final WidgetYazici _widget;

  /// Görevler, ayarlar veya saat değişti. [tazele] için
  /// [HatirlatmaKurucu.kur]'a bak. Kurulamayan hatırlatma olduysa `false`
  /// döner.
  Future<bool> esitle({bool tazele = false}) async {
    // Yüzlerce bildirimi kurmak saniyeler sürebilir; widget onu beklemez.
    await _widget.yaz();
    final hepsi = await _kurucu.kur(tazele: tazele);
    // Hangi işin yanıt bekleyeceği, kurulan hatırlatmalardan belli olur.
    await _widget.yaz();
    return hepsi;
  }
}
