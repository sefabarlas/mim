import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/mim_isareti.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bugün ekranının başındaki koyu blok: şimdi ilgilenilecek tek iş.
///
/// Tamamlanınca kapalı kalır; sıradaki iş için `key` olarak görevin kimliği
/// verilir ki blok baştan kurulsun.
class SiradakiIs extends StatefulWidget {
  /// Bloğu kurar.
  const new({
    required this.ust,
    required this.ad,
    required this.onTamamla,
    required this.onBirSaat,
    required this.onYarin,
    required this.onBas,
    this.alt,
    this.ortak,
    this.bekliyor = false,
    super.key,
  });

  /// İşin neden burada olduğu: "15:00’te hatırlattı".
  final String ust;

  /// Görevin adı.
  final String ad;

  /// Liste ve etiket gibi ek bilgi.
  final String? alt;

  /// İş ortaksa [alt]ın başındaki iki kişi simgesinin okunuşu.
  final String? ortak;

  /// Hatırlatması yanıt bekliyor mu; bekliyorsa halkanın noktası vardır.
  final bool bekliyor;

  /// Tamamlama hareketi bitince bir kez çalışır.
  final Future<void> Function() onTamamla;

  /// Bir saat erteler.
  final VoidCallback onBirSaat;

  /// Yarına alır.
  final VoidCallback onYarin;

  /// Bloğa dokununca görevi açar.
  final VoidCallback onBas;

  @override
  State<SiradakiIs> createState() => _SiradakiIsState();
}

class _SiradakiIsState extends State<SiradakiIs>
    with SingleTickerProviderStateMixin {
  static const _sure = Duration(milliseconds: 640);

  late final _hareket = AnimationController(vsync: this, duration: _sure);
  bool _tamamlaniyor = false;

  @override
  void dispose() {
    _hareket.dispose();
    super.dispose();
  }

  Future<void> _tamamla() async {
    if (_tamamlaniyor) return;
    _tamamlaniyor = true;
    // Ekrandan çıkılsa da görev tamamlansın diye harekete değil süreye bağlı.
    final onTamamla = widget.onTamamla;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _hareket.forward();
      await Future<void>.delayed(_sure);
    }
    try {
      await onTamamla();
    } on Object catch (hata, iz) {
      _tamamlaniyor = false;
      if (mounted) _hareket.reset();
      FlutterError.reportError(
        FlutterErrorDetails(exception: hata, stack: iz, library: 'mim'),
      );
    }
  }

  VoidCallback _bosta(VoidCallback eylem) => () {
    if (!_tamamlaniyor) eylem();
  };

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final buyuk = context.yaziBuyuk;
    final alt = widget.alt;

    final tamamla = _Dugme(
      ad: 'Tamamla',
      zemin: r.metinTers,
      // Açık düğme iki temada da aynıdır; `isaretUstu` da öyle.
      yazi: r.isaretUstu,
      onBas: _tamamla,
    );
    final birSaat = _Dugme(
      ad: '1 saat',
      zemin: r.zeminMarkaIkincil,
      yazi: r.metinTers,
      onBas: _bosta(widget.onBirSaat),
    );
    final yarin = _Dugme(
      ad: 'Yarın',
      zemin: r.zeminMarkaIkincil,
      yazi: r.metinTers,
      onBas: _bosta(widget.onYarin),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Sıradaki iş',
      child: Material(
        color: r.zeminMarka,
        borderRadius: BorderRadius.circular(MimKose.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _bosta(widget.onBas),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, MimBosluk.b4, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: buyuk ? 0 : 112),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MimBosluk.b3,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.ust,
                              style: MimYazi.zaman.copyWith(
                                color: r.metinTersIkincil,
                                height: 20 / 15,
                              ),
                            ),
                            const SizedBox(height: MimBosluk.b2),
                            Text(
                              widget.ad,
                              style: MimYazi.siradaki.copyWith(
                                color: r.metinTers,
                              ),
                              // Ad zaten büyük; 2 kat yazıda 48'de durur.
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.6),
                            ),
                            if (alt != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: MimBosluk.b1,
                                  children: [
                                    if (widget.ortak case final ortak?)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: OrtakIsareti(
                                          ad: ortak,
                                          renk: r.metinTersIkincil,
                                        ),
                                      ),
                                    Flexible(
                                      child: Text(
                                        alt,
                                        style: MimYazi.ikincil.copyWith(
                                          color: r.metinTersIkincil,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!buyuk)
                        SiradakiHalka(
                          hareket: _hareket,
                          bekliyor: widget.bekliyor,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (buyuk) ...[
                  tamamla,
                  const SizedBox(height: MimBosluk.b2),
                  Row(
                    spacing: MimBosluk.b2,
                    children: [
                      Expanded(child: birSaat),
                      Expanded(child: yarin),
                    ],
                  ),
                ] else
                  Row(
                    spacing: MimBosluk.b2,
                    children: [
                      Expanded(flex: 17, child: tamamla),
                      Expanded(flex: 10, child: birSaat),
                      Expanded(flex: 10, child: yarin),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloktaki büyük halka: resimdir, dokunulmaz.
///
/// Nokta 0–240 ms arasında halkaya oturur, halka 160–400 ms arasında kapanır,
/// tik 380–620 ms arasında çizilir.
class SiradakiHalka extends StatelessWidget {
  /// Halkayı kurar.
  const new({required this.hareket, required this.bekliyor, super.key});

  /// 640 ms süren tamamlama hareketi.
  final Animation<double> hareket;

  /// Noktası var mı.
  final bool bekliyor;

  static const _oturma = Interval(0, 240 / 640, curve: MimHareket.egri);
  static const _kapanma = Interval(
    160 / 640,
    400 / 640,
    curve: MimHareket.egri,
  );
  static const _tik = Interval(380 / 640, 620 / 640, curve: MimHareket.egri);

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Transform.translate(
      offset: const Offset(0, -6),
      child: AnimatedBuilder(
        animation: hareket,
        builder: (context, _) => MimIsareti(
          boy: 104,
          halkaRengi: r.metinTers,
          noktaRengi: r.isaret,
          nokta: bekliyor,
          oturma: _oturma.transform(hareket.value),
          kapanma: _kapanma.transform(hareket.value),
          tik: _tik.transform(hareket.value),
        ),
      ),
    );
  }
}

class _Dugme extends StatelessWidget {
  const new({
    required this.ad,
    required this.zemin,
    required this.yazi,
    required this.onBas,
  });

  final String ad;
  final Color zemin;
  final Color yazi;
  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: zemin,
      foregroundColor: yazi,
      minimumSize: Size(0, context.yaziBuyuk ? 64 : MimBoyut.kontrol),
      padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
    ),
    onPressed: onBas,
    child: Text(ad, textAlign: TextAlign.center),
  );
}
