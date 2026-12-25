import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/eylem_cubugu.dart';
import 'package:mim/shared/bilesenler/izin_adimi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Hatırlatma kontrolünü açar.
void kontrolAc(BuildContext context) => unawaited(context.push('/kontrol'));

/// Kontrol daha açılmadı mı; ilk saatli görev kaydedilince sorulur.
Future<bool> kontrolGerekli(WidgetRef ref) async =>
    !await ref.read(ayarDeposuSaglayici).acik(Ayar.kontrolGoruldu);

/// Kontrolün evreleri.
enum _Evre { ayarlar, deneme, gelmedi, tamam }

/// Gerekli telefon ayarlarını nedenleriyle ister, hepsi açılınca bir dakika
/// sonraya deneme hatırlatması kurar.
class HatirlatmaKontrolu extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({this.denemeGeldi = false, super.key});

  /// Deneme bildirimine dokunularak mı açıldı.
  final bool denemeGeldi;

  @override
  ConsumerState<HatirlatmaKontrolu> createState() => _KontrolDurumu();
}

class _KontrolDurumu extends ConsumerState<HatirlatmaKontrolu> {
  late _Evre _evre = widget.denemeGeldi ? _Evre.tamam : _Evre.ayarlar;
  DateTime? _denemeAni;

  @override
  void initState() {
    super.initState();
    unawaited(
      ref.read(ayarDeposuSaglayici).yaz(Ayar.kontrolGoruldu, acik: true),
    );
  }

  /// Hatayı bildirir; ekran olduğu yerde kalır.
  void _calistir(Future<void> Function() yap) =>
      unawaited(yap().then((_) {}, onError: hatayiBildir));

  Future<void> _denemeKur() async {
    final bildirimler = ref.read(bildirimlerSaglayici);
    final an = ref.read(saatSaglayici)().add(const Duration(minutes: 1));
    setState(() {
      _evre = _Evre.deneme;
      _denemeAni = an;
    });
    await bildirimler.kur(
      Bildirim.deneme(
        an,
        kesin: await bildirimler.kesinOlur(),
        odakta: await ref.read(ayarDeposuSaglayici).acik(Ayar.odaktaGoster),
      ),
    );
  }

  void _denemeBitti(_Evre yeni) {
    setState(() => _evre = yeni);
    _calistir(() => ref.read(bildirimlerSaglayici).kaldir(denemeBildirimi));
  }

  Future<void> _odakta({required bool acik}) async {
    final izinler = ref.read(telefonIzinleriSaglayici);
    if (acik && !await izinler.odagiAc()) return;
    await izinler.odagiUygula(acik: acik);
    await ref.read(ayarDeposuSaglayici).yaz(Ayar.odaktaGoster, acik: acik);
    await ref.read(hatirlatmaKurucuSaglayici).kur();
  }

  void _kapat() => Navigator.maybePop(context);

  @override
  Widget build(BuildContext context) {
    final izinler = ref.watch(izinlerSaglayici).value;
    // Son ayar da açılınca deneme kendiliğinden kurulur.
    if (izinler != null && izinler.eksik == null && _evre == _Evre.ayarlar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _evre == _Evre.ayarlar) _calistir(_denemeKur);
      });
    }
    final deneme = _evre == _Evre.deneme;
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const UstCubuk(),
            Expanded(
              child: switch (_evre) {
                _Evre.deneme => _Deneme(an: _denemeAni!),
                _ when izinler == null => const SizedBox.shrink(),
                _Evre.ayarlar => _ayarlar(izinler),
                _Evre.gelmedi => _gelmedi(izinler),
                _Evre.tamam => _tamam(izinler),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: deneme
          ? EylemCubugu(
              ad: 'Geldi',
              onBas: () => _denemeBitti(_Evre.tamam),
              ikinciAd: 'Gelmedi',
              onIkinci: () => _denemeBitti(_Evre.gelmedi),
            )
          : null,
    );
  }

  Widget _ayarlar(Izinler izinler) {
    final sayi = izinler.gerekenler.length;
    return _Sayfa(
      metin: sayi == 1
          ? 'iPhone’da tek izin yeterli.'
          : 'Hatırlatma tam zamanında gelsin diye telefonda '
                '${sayi == 4 ? 'dört' : 'üç'} ayar gerekiyor.',
      adimlar: _adimlar(izinler),
      altinda: sayi == 1 ? _odakSatiri(iphone: true) : null,
      dugmeler: [_sonra],
    );
  }

  Widget _gelmedi(Izinler izinler) {
    final suphe = [
      for (final i in izinler.gerekenler)
        if (izinler.gerekenler.length == 1 ||
            i == Izin.pil ||
            i == Izin.otomatikBaslatma)
          i,
    ];
    return _Sayfa(
      metin: suphe.length == 1
          ? 'Deneme gelmediyse çoğu zaman bu ayar kapalıdır.'
          : 'Deneme gelmediyse çoğu zaman bu iki ayardan biri kapalıdır.',
      adimlar: [
        for (final (i, izin) in suphe.indexed)
          IzinAdimi(
            no: i + 1,
            ad: izin.ad,
            neden: izin.yolu(xiaomi: _xiaomi(izinler)),
            dugme: 'Aç',
            onBas: () => _ac(izin),
          ),
      ],
      dugmeler: [
        FilledButton(
          onPressed: () => _calistir(_denemeKur),
          child: const Text('Yeniden dene'),
        ),
        _sonra,
      ],
    );
  }

  Widget _tamam(Izinler izinler) => _Sayfa(
    metin: izinler.eksik == null
        ? 'Hepsi hazır. Deneme hatırlatması zamanında geldi.'
        : 'Deneme hatırlatması zamanında geldi.',
    adimlar: _adimlar(izinler),
    altinda: _odakSatiri(iphone: izinler.gerekenler.length == 1),
    dugmeler: [FilledButton(onPressed: _kapat, child: const Text('Bitti'))],
  );

  Widget get _sonra =>
      TextButton(onPressed: _kapat, child: const Text('Sonra bakarım'));

  void _ac(Izin izin) =>
      _calistir(() => ref.read(izinlerSaglayici.notifier).ac(izin));

  List<Widget> _adimlar(Izinler izinler) => [
    for (final (i, izin) in izinler.gerekenler.indexed)
      IzinAdimi(
        no: i + 1,
        ad: izin.ad,
        neden: izin.neden(xiaomi: _xiaomi(izinler)),
        dugme: izin == Izin.bildirim ? 'İzin ver' : 'Aç',
        acik: izinler.acik(izin),
        onBas: () => _ac(izin),
      ),
  ];

  Widget _odakSatiri({required bool iphone}) => AyarGrubu(
    satirlar: [
      AnahtarSatiri(
        ikon: LucideIcons300.moon,
        ad: iphone ? 'Odak açıkken de göster' : 'Rahatsız Etmeyin’de de göster',
        aciklama: iphone
            ? 'İsteğe bağlı. Zamana duyarlı bildirim.'
            : 'İsteğe bağlı',
        acik: ref.watch(odaktaGosterSaglayici).value ?? false,
        onDegis: (acik) => _calistir(() => _odakta(acik: acik)),
      ),
    ],
  );
}

/// Otomatik başlatma ayarı yalnız Xiaomi’de sorulur.
bool _xiaomi(Izinler izinler) =>
    izinler.gerekenler.contains(Izin.otomatikBaslatma);

extension on Izin {
  String get ad => switch (this) {
    Izin.bildirim => 'Bildirim',
    Izin.alarm => 'Alarmlar ve hatırlatıcılar',
    Izin.pil => 'Pil kısıtlaması',
    Izin.otomatikBaslatma => 'Otomatik başlatma',
  };

  /// Neden gerektiği. “Kısıtlama yok” seçeneği yalnız Xiaomi’de vardır; öteki
  /// telefonlar izni kendisi sorar.
  String neden({required bool xiaomi}) => switch (this) {
    Izin.bildirim => 'Hatırlatmayı gösterebilmek için.',
    Izin.alarm => 'Tam dakikasında gelmesi için.',
    Izin.pil when xiaomi =>
      'Telefon arka planda durdurmasın diye “Kısıtlama yok” seç.',
    Izin.pil => 'Telefon arka planda durdurmasın diye.',
    Izin.otomatikBaslatma =>
      'Telefon yeniden başlayınca hatırlatmalar sürsün diye.',
  };

  /// Ayarın telefondaki yeri.
  String yolu({required bool xiaomi}) => switch (this) {
    Izin.bildirim => 'Ayarlar, Bildirimler, Mim.',
    Izin.alarm => 'Uygulama bilgisi, Alarmlar ve hatırlatıcılar.',
    Izin.pil when xiaomi => 'Uygulama bilgisi, Pil tasarrufu, “Kısıtlama yok”.',
    Izin.pil => 'Uygulama bilgisi, Pil, “Kısıtlanmamış”.',
    Izin.otomatikBaslatma => 'Uygulama bilgisi, Otomatik başlatma, açık.',
  };
}

/// Başlık, açıklama, adımlar ve altındaki düğmeler; hepsi birlikte kayar.
class _Sayfa extends StatelessWidget {
  const new({
    required this.metin,
    required this.adimlar,
    required this.dugmeler,
    this.altinda,
  });

  final String metin;
  final List<Widget> adimlar;
  final Widget? altinda;
  final List<Widget> dugmeler;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        MimBosluk.b5,
        MimBosluk.b2,
        MimBosluk.b5,
        MediaQuery.paddingOf(context).bottom + MimBosluk.b6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            'Hatırlatma kontrolü',
            style: MimYazi.buyukBaslik.copyWith(color: r.metin),
            // Başlık zaten büyük; 2 kat yazıda sözcük bölünmesin.
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
          ),
        ),
        const SizedBox(height: MimBosluk.b2),
        Text(metin, style: MimYazi.govde.copyWith(color: r.metinIkincil)),
        const SizedBox(height: MimBosluk.b3),
        for (final (i, a) in adimlar.indexed) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: r.cizgi),
          a,
        ],
        if (altinda case final altinda?) ...[
          const SizedBox(height: MimBosluk.b4),
          altinda,
        ],
        const SizedBox(height: MimBosluk.b5),
        for (final (i, d) in dugmeler.indexed) ...[
          if (i > 0) const SizedBox(height: MimBosluk.b2),
          SizedBox(width: double.infinity, child: d),
        ],
      ],
    );
  }
}

class _Deneme extends StatelessWidget {
  const new({required this.an});

  final DateTime an;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, sinir) => SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: sinir.maxHeight - MediaQuery.paddingOf(context).bottom,
        ),
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: BosDurum(
              baslik: '1 dakika sonra bir deneme gelecek',
              metin:
                  'Ekranı kilitle ve bekle. Gelmesi gereken saat '
                  '${GunSaati(an.hour, an.minute)}.',
              mim: true,
            ),
          ),
        ),
      ),
    ),
  );
}
