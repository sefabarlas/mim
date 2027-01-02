import 'package:mim/shared/zaman/gun.dart';

/// Saatli görev, saatinden bu kadar sonra hatırlatır.
const List<Duration> hatirlatmaAraliklari = [
  Duration.zero,
  Duration(minutes: 10),
  Duration(hours: 1),
];

/// Tekrarlayan görevin gelecekteki bu kadar zamanı kurulur.
const tekrarZamani = 3;

/// Bundan küçük bildirim numaraları görev dışı bildirimlere ayrılmıştır.
const ayrilmisBildirim = 16;

/// Bu kadar süre içindeki görevler, uzaktakilerden önce yer alır.
const _yakin = Duration(hours: 48);

/// Hatırlatılacak iş: görevin kimliği, adı ve saati. Tekrarlayan görev her
/// zamanı için ayrı ayrı verilebilir.
typedef Hatirlatilacak = ({String kimlik, String ad, DateTime an});

/// Telefona kurulacak tek hatırlatma.
final class Hatirlatma {
  /// Hatırlatmayı kurar.
  const new({
    required this.bildirim,
    required this.kimlik,
    required this.ad,
    required this.gorevAni,
    required this.sira,
    this.sonraki,
  });

  /// Bildirim numarası.
  final int bildirim;

  /// Görevin kimliği.
  final String kimlik;

  /// Görevin adı.
  final String ad;

  /// Görevin saati.
  final DateTime gorevAni;

  /// [hatirlatmaAraliklari] içindeki yeri: 0, 1 veya 2.
  final int sira;

  /// Bundan sonra kurulu olan hatırlatmanın anı.
  final DateTime? sonraki;

  /// Geleceği an.
  DateTime get an => gorevAni.add(hatirlatmaAraliklari[sira]);
}

/// Kurulacak hatırlatmalar, öncelik sırasıyla; ve sığmayan varsa "uygulamayı
/// aç" uyarısının anı.
typedef HatirlatmaPlani = ({
  List<Hatirlatma> kurulacak,
  DateTime? uygulamayiAc,
});

/// Telefonun [kapasite] kadar yerini [isler] arasında paylaştırır.
///
/// Önce 48 saat içindeki görevlerin ilk hatırlatması, sonra aynı görevlerin
/// ikinci ve üçüncüsü; ardından uzaktakilerin ilki ve sonrakileri. Her
/// kümede en yakın olan öndedir. Anı geçmiş hatırlatma kurulmaz. Bir görevin
/// gelecekteki [tekrarZamani] zamanından sonrası, sığmayan sayılır.
///
/// [kurulmayanOzet], sabah özetinin yeri olmayan ilk anıdır; uyarı ondan da
/// önce gelir.
HatirlatmaPlani planla(
  Iterable<Hatirlatilacak> isler, {
  required DateTime simdi,
  required int kapasite,
  DateTime? kurulmayanOzet,
}) {
  final yakinSinir = simdi.add(_yakin);
  final numaralar = <int>{};
  final hepsi = <({Hatirlatilacak i, int taban, int sira, DateTime an})>[];
  final sirali = isler.toList()..sort(_karsilastir);
  final gelecek = <String, int>{};
  var sigmayan = kurulmayanOzet;
  void sigmadi(DateTime an) {
    if (sigmayan == null || an.isBefore(sigmayan!)) sigmayan = an;
  }

  for (final i in sirali) {
    final son = i.an.add(hatirlatmaAraliklari.last);
    if (!son.isAfter(simdi)) continue;
    if (i.an.isAfter(simdi) &&
        gelecek.update(i.kimlik, (n) => n + 1, ifAbsent: () => 1) >
            tekrarZamani) {
      sigmadi(i.an);
      continue;
    }
    final taban = _taban(i, numaralar);
    for (final (sira, aralik) in hatirlatmaAraliklari.indexed) {
      final an = i.an.add(aralik);
      if (an.isAfter(simdi)) {
        hepsi.add((i: i, taban: taban, sira: sira, an: an));
      }
    }
  }

  int kume(({Hatirlatilacak i, int taban, int sira, DateTime an}) h) =>
      (h.i.an.isAfter(yakinSinir) ? 2 : 0) + (h.sira == 0 ? 0 : 1);
  hepsi.sort((a, b) {
    final farklar = [
      kume(a).compareTo(kume(b)),
      a.an.compareTo(b.an),
      _karsilastir(a.i, b.i),
    ];
    return farklar.firstWhere((f) => f != 0, orElse: () => 0);
  });

  final siganlar = hepsi.take(kapasite).toList();
  final kurulu = {for (final h in siganlar) (h.taban, h.sira)};
  for (final h in hepsi.skip(kapasite)) {
    sigmadi(h.an);
  }
  // Son hatırlatmayı, aynı görevin sonraki zamanı kaldırır.
  final ilkler = <String, List<DateTime>>{};
  for (final h in siganlar) {
    if (h.sira == 0) (ilkler[h.i.kimlik] ??= []).add(h.an);
  }
  DateTime? sonraki(({Hatirlatilacak i, int taban, int sira, DateTime an}) h) {
    if (h.sira == hatirlatmaAraliklari.length - 1) {
      return ilkler[h.i.kimlik]?.where((an) => an.isAfter(h.an)).firstOrNull;
    }
    return kurulu.contains((h.taban, h.sira + 1))
        ? h.i.an.add(hatirlatmaAraliklari[h.sira + 1])
        : null;
  }

  return (
    kurulacak: [
      for (final h in siganlar)
        Hatirlatma(
          bildirim: h.taban + h.sira,
          kimlik: h.i.kimlik,
          ad: h.i.ad,
          gorevAni: h.i.an,
          sira: h.sira,
          sonraki: sonraki(h),
        ),
    ],
    uygulamayiAc: sigmayan == null ? null : _uyariAni(sigmayan!, simdi),
  );
}

int _karsilastir(Hatirlatilacak a, Hatirlatilacak b) {
  final fark = a.an.compareTo(b.an);
  return fark != 0 ? fark : a.kimlik.compareTo(b.kimlik);
}

/// [sigmayan] gelmeden önce uygulamanın açılması için uygun an. Bir önceki
/// günün öğleni yeter: açılınca sığmayan, 48 saatlik önceliğe girer.
DateTime? _uyariAni(DateTime sigmayan, DateTime simdi) {
  final gun = Gun.an(sigmayan);
  final once = gun.ekle(-1);
  for (final an in [
    DateTime(once.yil, once.ay, once.gun, 12),
    DateTime(gun.yil, gun.ay, gun.gun, 12),
    sigmayan.subtract(const Duration(hours: 1)),
  ]) {
    if (an.isAfter(simdi) && an.isBefore(sigmayan)) return an;
  }
  return null;
}

/// Görevin üç hatırlatmasının ilk numarası. Kimlik ve saatten hesaplanır ki
/// arka plandaki düğme de aynı numarayı bulsun; çakışırsa sıradaki boş yer.
int _taban(Hatirlatilacak i, Set<int> dolu) {
  var no = _yeri(i);
  while (!dolu.add(no)) {
    no = (no + 1) % _yer;
  }
  return ayrilmisBildirim + no * 4;
}

const int _yer = (1 << 26) - ayrilmisBildirim;

int _yeri(Hatirlatilacak i) =>
    bildirimOzeti('${i.kimlik}|${i.an.millisecondsSinceEpoch}') % _yer;

/// Görevin [sira]ncı hatırlatmasının, çakışma yoksa alacağı numara. iPhone
/// eklentisi öbür görevleri bilmez, hep bunu kullanır.
int hatirlatmaNo(Hatirlatilacak i, int sira) =>
    ayrilmisBildirim + _yeri(i) * 4 + sira;

/// FNV-1a, 32 bit. `hashCode` her çalıştırmada değişebildiği için kullanılmaz.
/// iPhone eklentisi de aynısını hesaplar.
int bildirimOzeti(String s) {
  var h = 0x811c9dc5;
  for (final k in s.codeUnits) {
    h = ((h ^ k) * 0x01000193) & 0xffffffff;
  }
  return h ^ (h >> 16);
}
