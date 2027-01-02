import 'dart:convert';

import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/hatirlatma/domain/haber_bildirimi.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/hatirlatma/domain/ritim.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// "1 dakika sonra bir deneme gelecek" bildiriminin numarası.
const denemeBildirimi = 1;

/// "Mim’i bir kez aç" bildiriminin numarası.
const uygulamayiAcBildirimi = 2;

/// Akşam sorusunun numarası.
const aksamBildirimi = 3;

/// Haftalık bakışın numarası.
const haftalikBildirimi = 4;

/// Sabah özetlerinin numaraları, pazartesiden pazara. Her günün numarası
/// bellidir ki gün geçince ötekiler yerinde kalsın.
const ozetBildirimleri = [5, 6, 7, 8, 9, 10, 11];

/// Bildirimin türü; adı bildirimin verisine yazılır.
enum BildirimTuru {
  /// Görev hatırlatması; üç düğmesi vardır.
  gorev,

  /// Hatırlatma kontrolünün denemesi.
  deneme,

  /// Kurulamayan hatırlatma veya özet varsa "Mim’i bir kez aç".
  uygulamayiAc,

  /// "Bugün 7 işin var".
  sabahOzeti,

  /// "Aklında kalan bir şey var mı?"
  aksamSorusu,

  /// "6 işin tarihi yok".
  haftalikBakis,

  /// "Ayşe sana iş verdi"; Aldım düğmesi vardır.
  verildi,

  /// Ortak işin öbür haberleri.
  haber;

  /// Her gün veya her hafta gelenler; telefonun ayarlarında ayrı durur.
  bool get gunluk => switch (this) {
    sabahOzeti || aksamSorusu || haftalikBakis => true,
    gorev || deneme || uygulamayiAc || verildi || haber => false,
  };

  /// Bildirimin düğmeleri, sırasıyla.
  List<BildirimEylemi> get eylemler => switch (this) {
    gorev => const [
      BildirimEylemi.tamamla,
      BildirimEylemi.birSaat,
      BildirimEylemi.yarin,
    ],
    verildi => const [BildirimEylemi.aldim],
    _ => const [],
  };
}

/// Geldikten sonra kendiliğinden yinelenen bildirimin aralığı.
enum BildirimTekrari {
  /// Her gün aynı saatte.
  gunluk,

  /// Her hafta aynı gün ve saatte.
  haftalik,
}

/// Bildirimlerin düğmeleri; adı düğmenin kimliğidir.
enum BildirimEylemi {
  /// Görevi bitirir.
  tamamla('Tamamla'),

  /// Şu andan bir saat sonraya alır.
  birSaat('1 saat'),

  /// Ertesi güne, aynı saate alır.
  yarin('Yarın'),

  /// Verilen işi aldığını söyler.
  aldim('Aldım');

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
    this.tekrar,
    this.sira,
    this.sessiz = false,
  });

  /// Ortak işin haberi; hemen gösterilir. [sira], haberin ortak alandaki
  /// yeridir.
  factory haber(
    HaberIcerigi h, {
    required int sira,
    required DateTime an,
    required bool gizli,
    String? karsiAd,
  }) {
    final verildi = h.tur == HaberTuru.verildi;
    final (:baslik, :govde) = haberMetni(
      h,
      bugun: Gun.an(an),
      gizli: gizli,
      karsiAd: karsiAd,
    );
    return Bildirim(
      no: haberNo(h.gorev, verildi: verildi),
      tur: verildi ? BildirimTuru.verildi : BildirimTuru.haber,
      baslik: baslik,
      govde: govde,
      an: an,
      gorev: h.gorev,
      sira: sira,
      sessiz: h.tur.sessiz,
    );
  }

  /// Planlayıcının hatırlatmasından.
  ///
  /// [gizli] ise görevin adı yazmaz: telefon kilitliyken de görünür.
  factory gorevden(
    Hatirlatma h, {
    required bool kesin,
    required bool odakta,
    bool gizli = false,
  }) {
    final sonraki = h.sonraki;
    return Bildirim(
      no: h.bildirim,
      tur: BildirimTuru.gorev,
      baslik: gizli ? 'Bir hatırlatman var' : h.ad,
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

  /// O sabahın işleri. [gizli] ise ilk işin adı yazmaz.
  factory sabahOzeti(
    SabahOzeti o, {
    required bool kesin,
    required bool gizli,
  }) => Bildirim(
    no: ozetBildirimleri[o.an.weekday - 1],
    tur: BildirimTuru.sabahOzeti,
    baslik: 'Bugün ${o.sayi} işin var',
    govde: _ozetMetni(o, gizli: gizli),
    an: o.an,
    // Ertesi sabahın özeti gelirken bu kalkar.
    omur: const Duration(days: 1),
    kesin: kesin,
  );

  /// Her akşam gelen soru.
  factory aksamSorusu(DateTime an, {required bool kesin}) => Bildirim(
    no: aksamBildirimi,
    tur: BildirimTuru.aksamSorusu,
    baslik: 'Aklında kalan bir şey var mı?',
    govde: 'Dokun ve yaz.',
    an: an,
    kesin: kesin,
    tekrar: BildirimTekrari.gunluk,
  );

  /// Haftada bir, bekleyen tarihsiz işler.
  factory haftalikBakis(HaftalikBakis h, {required bool kesin}) => Bildirim(
    no: haftalikBildirimi,
    tur: BildirimTuru.haftalikBakis,
    baslik: '${h.sayi} işin tarihi yok',
    govde: 'Haftaya başlamadan bir göz at.',
    an: h.an,
    kesin: kesin,
    tekrar: BildirimTekrari.haftalik,
  );

  /// Kurulamayan hatırlatmalar ve özetler için.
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

  /// Doluysa [an]dan sonra yinelenir.
  final BildirimTekrari? tekrar;

  /// Bildirimi doğuran değişikliğin ortak alandaki sırası: haberde ve iPhone
  /// eklentisinin kurduğu hatırlatmada vardır.
  final int? sira;

  /// Ses çıkarmaz.
  final bool sessiz;

  /// Bildirimle taşınan veri. Görevin adı burada yoktur. Bildirimi belirleyen
  /// her şey yazılır ki kurulu olanın değişip değişmediği anlaşılsın.
  String get veri => jsonEncode({
    'tur': tur.name,
    'gorev': ?gorev,
    if (tekrar case final t?)
      't': _yinelenen(t)
    else
      'an': an.millisecondsSinceEpoch,
    'omur': ?omur?.inSeconds,
    'kesin': kesin,
    'odakta': odakta,
    'sira': ?sira,
  });

  /// Aynı imzalı iki bildirim aynıdır.
  String get imza => bildirimImzasi(baslik, govde, veri);

  /// Yinelenen bildirimin düzeni; hangi gün kurulduğu yazılmaz ki geldikten
  /// sonra da aynı bildirim sayılsın. Telefona evrensel saatle kurulur.
  String _yinelenen(BildirimTekrari t) {
    final u = an.toUtc();
    return switch (t) {
      BildirimTekrari.gunluk => '${u.hour}:${u.minute}',
      BildirimTekrari.haftalik => '${u.weekday} ${u.hour}:${u.minute}',
    };
  }

  static String? _ozetMetni(SabahOzeti o, {required bool gizli}) {
    final cumleler = [
      if (o.ilk case (:final saat, :final ad))
        _noktali(
          'İlk saatli iş ${saatinde(saat)}${gizli ? '' : ': ${ad.trim()}'}',
        ),
      if (o.geciken > 0) '${o.geciken} geciken var.',
    ];
    return cumleler.isEmpty ? null : cumleler.join(' ');
  }

  static String _noktali(String s) =>
      RegExp(r'[.!?…]$').hasMatch(s) ? s : '$s.';

  static const _ortusme = Duration(seconds: 5);
}

/// Telefonda kurulu bir bildirimin imzası; [Bildirim.imza] ile karşılaştırılır.
String bildirimImzasi(String? baslik, String? govde, String? veri) =>
    '$baslik\n$govde\n$veri';

/// [bildirimImzasi]ndaki an; yinelenen veya tanınmayan bildirimde `null`.
DateTime? bildirimAni(String? imza) => switch (_imzaVerisi(imza)) {
  {'an': final int an} => DateTime.fromMillisecondsSinceEpoch(an),
  _ => null,
};

/// [bildirimImzasi] iPhone eklentisinin kurduğu hatırlatmanınsa görevi ve onu
/// kurduran değişikliğin sırası. Mim'in kurduğunda sıra yoktur.
({String gorev, int sira})? eklentininKurdugu(String? imza) =>
    switch (_imzaVerisi(imza)) {
      {'tur': 'gorev', 'gorev': final String gorev, 'sira': final int sira} => (
        gorev: gorev,
        sira: sira,
      ),
      _ => null,
    };

Object? _imzaVerisi(String? imza) {
  try {
    return jsonDecode(imza!.split('\n').last);
  } on Object {
    return null;
  }
}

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
