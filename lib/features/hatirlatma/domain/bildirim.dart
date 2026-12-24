import 'dart:convert';

import 'package:mim/features/hatirlatma/domain/planlayici.dart';

/// "1 dakika sonra bir deneme gelecek" bildiriminin numarası.
const denemeBildirimi = 1;

/// "Mim’i bir kez aç" bildiriminin numarası.
const uygulamayiAcBildirimi = 2;

/// Bildirimin türü; adı bildirimin verisine yazılır.
enum BildirimTuru {
  /// Görev hatırlatması; üç düğmesi vardır.
  gorev,

  /// Hatırlatma kontrolünün denemesi.
  deneme,

  /// Sığmayan hatırlatma olduğunda "Mim’i bir kez aç".
  uygulamayiAc,
}

/// Görev bildiriminin düğmeleri; adı düğmenin kimliğidir.
enum BildirimEylemi {
  /// Görevi bitirir.
  tamamla('Tamamla'),

  /// Şu andan bir saat sonraya alır.
  birSaat('1 saat'),

  /// Ertesi güne, aynı saate alır.
  yarin('Yarın');

  new(this.metin);

  /// Düğmede yazan.
  final String metin;
}

/// Bildirime veya düğmesine dokunuldu. `eylem` yoksa bildirimin kendisine
/// dokunulmuştur.
typedef BildirimYaniti = ({
  BildirimTuru tur,
  String? gorev,
  BildirimEylemi? eylem,
});

/// Telefona kurulacak bildirim.
final class Bildirim {
  /// Bildirimi kurar.
  const new({
    required this.no,
    required this.tur,
    required this.baslik,
    required this.an,
    this.govde,
    this.gorev,
    this.omur,
    this.kesin = true,
    this.odakta = false,
  });

  /// Planlayıcının hatırlatmasından.
  factory gorevden(Hatirlatma h, {required bool kesin, required bool odakta}) {
    final sonraki = h.sonraki;
    return Bildirim(
      no: h.bildirim,
      tur: BildirimTuru.gorev,
      baslik: h.ad,
      an: h.an,
      gorev: h.kimlik,
      // Yaklaşık kurulan sonraki gecikebilir; o gelmeden bu kalkmasın.
      omur: kesin && sonraki != null
          ? sonraki.difference(h.an) + _ortusme
          : null,
      kesin: kesin,
      odakta: odakta,
    );
  }

  /// Hatırlatma kontrolünün denemesi.
  factory deneme(DateTime an, {required bool kesin, required bool odakta}) =>
      Bildirim(
        no: denemeBildirimi,
        tur: BildirimTuru.deneme,
        baslik: 'Deneme hatırlatması',
        govde: 'Dokun ve kontrolü bitir.',
        an: an,
        kesin: kesin,
        odakta: odakta,
      );

  /// Sığmayan hatırlatmalar için.
  factory uygulamayiAc(DateTime an, {required bool kesin}) => Bildirim(
    no: uygulamayiAcBildirimi,
    tur: BildirimTuru.uygulamayiAc,
    baslik: 'Mim’i bir kez aç',
    govde: 'Sonraki hatırlatmalar ancak o zaman kurulabilir.',
    an: an,
    kesin: kesin,
  );

  /// Bildirim numarası.
  final int no;

  /// Türü.
  final BildirimTuru tur;

  /// Başlığı; görevde görevin adı.
  final String baslik;

  /// Başlığın altındaki metin.
  final String? govde;

  /// Geleceği an.
  final DateTime an;

  /// Görevin kimliği.
  final String? gorev;

  /// Android'de ekranda kalacağı süre: sonraki hatırlatma gelince bu kalkar.
  final Duration? omur;

  /// Android'de tam dakikasında mı, yaklaşık mı kurulacağı.
  final bool kesin;

  /// Rahatsız Etmeyin veya Odak açıkken de gösterilsin mi.
  final bool odakta;

  /// Bildirimle taşınan veri. Görevin adı burada yoktur. Bildirimi belirleyen
  /// her şey yazılır ki kurulu olanın değişip değişmediği anlaşılsın.
  String get veri => jsonEncode({
    'tur': tur.name,
    'gorev': ?gorev,
    'an': an.millisecondsSinceEpoch,
    'omur': ?omur?.inSeconds,
    'kesin': kesin,
    'odakta': odakta,
  });

  /// Aynı imzalı iki bildirim aynıdır.
  String get imza => bildirimImzasi(baslik, govde, veri);

  static const _ortusme = Duration(seconds: 5);
}

/// Telefonda kurulu bir bildirimin imzası; [Bildirim.imza] ile karşılaştırılır.
String bildirimImzasi(String? baslik, String? govde, String? veri) =>
    '$baslik\n$govde\n$veri';

/// Bildirimin verisinden yanıtı çözer. Tanınmayan veri `null` verir.
BildirimYaniti? yanitCoz(String? veri, String? dugme) {
  if (veri == null) return null;
  try {
    final v = jsonDecode(veri) as Map<String, dynamic>;
    return (
      tur: BildirimTuru.values.byName(v['tur'] as String),
      gorev: v['gorev'] as String?,
      eylem: dugme == null || dugme.isEmpty
          ? null
          : BildirimEylemi.values.byName(dugme),
    );
  } on Object {
    // Eski sürümün bildirimi olabilir; uygulama yalnız açılır.
    return null;
  }
}
