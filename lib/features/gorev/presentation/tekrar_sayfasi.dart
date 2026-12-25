import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Tekrarı sorar; "Tekrar yok" seçilince `tekrar` boş döner, vazgeçilirse
/// sonuç `null` olur. [gun], görevin serideki günüdür; "her hafta" ve "her ay"
/// ondan gelir.
///
/// İki sayfa üst üste açılmaz: "Özel" istenince Tekrar kapanır, Özel'den
/// vazgeçilirse geri gelir.
Future<({Tekrar? tekrar})?> tekrarSor(
  BuildContext context, {
  required Tekrar? secili,
  required Gun gun,
}) async {
  var simdiki = secili;
  while (true) {
    if (!context.mounted) return null;
    final secim = await secimSayfasiAc<_Secim>(
      context,
      (_) => TekrarSayfasi(secili: simdiki, gun: gun),
    );
    if (secim == null) return null;
    if (!secim.ozel) return (tekrar: secim.tekrar);
    simdiki = secim.tekrar;
    if (!context.mounted) return null;
    final ozel = await secimSayfasiAc<Tekrar>(
      context,
      (_) => OzelTekrarSayfasi(tekrar: simdiki, gun: gun),
    );
    if (ozel != null) return (tekrar: ozel);
  }
}

/// Tekrar sayfasının sonucu; `ozel`, Özel tekrar'a geçilmek istendiğini söyler.
typedef _Secim = ({Tekrar? tekrar, bool ozel});

/// Sık kullanılan tekrarlar. Seçilen, "Tamam" deyince geçerli olur.
class TekrarSayfasi extends StatefulWidget {
  /// Sayfayı kurar.
  const new({required this.secili, required this.gun, super.key});

  /// Görevin şimdiki tekrarı.
  final Tekrar? secili;

  /// Görevin serideki günü.
  final Gun gun;

  @override
  State<TekrarSayfasi> createState() => _TekrarSayfasiDurumu();
}

class _TekrarSayfasiDurumu extends State<TekrarSayfasi> {
  late Tekrar? _secili = widget.secili;

  /// Ayın 31'i, kısa ayda da 31'i diye durur.
  late final AylikTekrar _aylik = switch (widget.secili) {
    final AylikTekrar t when t.aralik == 1 && t.gun != null => t,
    _ => AylikTekrar(widget.gun.gun),
  };

  late final List<(String, String?, Tekrar?)> _secenekler = [
    ('Tekrar yok', null, null),
    ('Her gün', null, const GunlukTekrar()),
    ('Her iş günü', 'Pazartesi–cuma', HaftalikTekrar.isGunu),
    (
      'Her hafta',
      gunAdlari[widget.gun.haftaGunu - 1],
      HaftalikTekrar([widget.gun.haftaGunu]),
    ),
    ('Her ay', ayinGunu(_aylik.gun!), _aylik),
    ('Ayın son günü', null, const AylikTekrar.sonGun()),
  ];

  @override
  Widget build(BuildContext context) {
    final ozel = _secenekler.any((s) => s.$3 == _secili) ? null : _secili;
    return SecimSayfasi(
      ad: 'Tekrar',
      satirlar: [
        for (final (ad, aciklama, tekrar) in _secenekler)
          SecimSatiri(
            ad: ad,
            aciklama: aciklama,
            secili: tekrar == _secili,
            onBas: () => setState(() => _secili = tekrar),
          ),
        SecimSatiri(
          ad: 'Özel',
          aciklama: ozel == null ? null : tekrarMetni(ozel),
          secili: ozel != null,
          ileri: true,
          onBas: () => Navigator.pop(context, (tekrar: _secili, ozel: true)),
        ),
      ],
      alt: FilledButton(
        onPressed: () => Navigator.pop(context, (tekrar: _secili, ozel: false)),
        child: const Text('Tamam'),
      ),
    );
  }
}

/// Aralığı, birimi ve neye göre sayılacağını seçer.
class OzelTekrarSayfasi extends StatefulWidget {
  /// Sayfayı kurar.
  const new({required this.tekrar, required this.gun, super.key});

  /// Başlangıçtaki tekrar.
  final Tekrar? tekrar;

  /// Görevin serideki günü.
  final Gun gun;

  @override
  State<OzelTekrarSayfasi> createState() => _OzelTekrarSayfasiDurumu();
}

class _OzelTekrarSayfasiDurumu extends State<OzelTekrarSayfasi> {
  late int _aralik = widget.tekrar?.aralik ?? 2;
  late TekrarBirimi _birim = switch (widget.tekrar) {
    null || GunlukTekrar() => TekrarBirimi.gun,
    HaftalikTekrar() => TekrarBirimi.hafta,
    AylikTekrar() => TekrarBirimi.ay,
    YillikTekrar() => TekrarBirimi.yil,
    BitinceTekrar(:final birim) => birim,
  };
  late bool _bitince = widget.tekrar is BitinceTekrar;

  /// Takvime göre tekrar. Cümleyle yazılmış günler korunur: "pazartesi,
  /// çarşamba ve cuma" yalnız aralığı değişerek kalır.
  Tekrar get _takvim => switch ((_birim, widget.tekrar)) {
    (TekrarBirimi.gun, _) => GunlukTekrar(_aralik),
    (TekrarBirimi.hafta, HaftalikTekrar(:final gunler)) => HaftalikTekrar(
      gunler,
      _aralik,
    ),
    (TekrarBirimi.hafta, _) => HaftalikTekrar([widget.gun.haftaGunu], _aralik),
    (TekrarBirimi.ay, AylikTekrar(gun: null)) => AylikTekrar.sonGun(_aralik),
    (TekrarBirimi.ay, AylikTekrar(:final gun?)) => AylikTekrar(gun, _aralik),
    (TekrarBirimi.ay, _) => AylikTekrar(widget.gun.gun, _aralik),
    (TekrarBirimi.yil, YillikTekrar(:final ay, :final gun)) => YillikTekrar(
      ay,
      gun,
      _aralik,
    ),
    (TekrarBirimi.yil, _) => YillikTekrar(
      widget.gun.ay,
      widget.gun.gun,
      _aralik,
    ),
  };

  Tekrar get _bitincesi => BitinceTekrar(_birim, _aralik);

  void _degistir(int fark) =>
      setState(() => _aralik = (_aralik + fark).clamp(1, Tekrar.enCokAralik));

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final takvim = _takvim;
    final ilk = takvim.ilk(widget.gun);
    final ikinci = takvim.sonraki(ilk, sonra: ilk);
    final gunler = [ilk, ikinci, takvim.sonraki(ikinci, sonra: ikinci)];
    return SecimSayfasi(
      ad: 'Özel tekrar',
      satirlar: [
        Row(
          spacing: MimBosluk.b3,
          children: [
            Expanded(
              child: Text('Her', style: MimYazi.govde.copyWith(color: r.metin)),
            ),
            _Cip(
              enAz: 48,
              onBas: _aralik > 1 ? () => _degistir(-1) : null,
              child: const Icon(
                LucideIcons300.minus,
                size: 18,
                semanticLabel: 'Azalt',
              ),
            ),
            Semantics(
              liveRegion: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 28),
                child: Text(
                  '$_aralik',
                  textAlign: TextAlign.center,
                  style: MimYazi.govde.copyWith(
                    fontSize: 22,
                    color: r.metin,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 650)],
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            _Cip(
              enAz: 48,
              onBas: () => _degistir(1),
              child: const Icon(
                LucideIcons300.plus,
                size: 18,
                semanticLabel: 'Artır',
              ),
            ),
          ],
        ),
        const SizedBox(height: MimBosluk.b2),
        Wrap(
          spacing: 6,
          children: [
            for (final (birim, ad) in const [
              (TekrarBirimi.gun, 'Gün'),
              (TekrarBirimi.hafta, 'Hafta'),
              (TekrarBirimi.ay, 'Ay'),
              (TekrarBirimi.yil, 'Yıl'),
            ])
              _Cip(
                secili: birim == _birim,
                onBas: () => setState(() => _birim = birim),
                child: Text(ad),
              ),
          ],
        ),
        const SizedBox(height: MimBosluk.b3),
        Semantics(
          header: true,
          child: Text(
            'Neye göre?',
            style: MimYazi.etiketKucuk.copyWith(
              fontSize: 15,
              color: r.metin,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 650)],
            ),
          ),
        ),
        const SizedBox(height: MimBosluk.b2),
        SecimSatiri(
          ad: 'Takvime göre',
          aciklama: gunDizisi(gunler),
          secili: !_bitince,
          onBas: () => setState(() => _bitince = false),
        ),
        SecimSatiri(
          ad: 'Bitirdiğim güne göre',
          aciklama: tekrarMetni(_bitincesi),
          secili: _bitince,
          onBas: () => setState(() => _bitince = true),
        ),
      ],
      alt: FilledButton(
        onPressed: () => Navigator.pop(context, _bitince ? _bitincesi : takvim),
        child: const Text('Tamam'),
      ),
    );
  }
}

/// Görünen boyu 36, dokunma alanı 48 olan seçim çipi.
class _Cip extends StatelessWidget {
  const new({
    required this.child,
    required this.onBas,
    this.secili,
    this.enAz = 0,
  });

  final Widget child;

  /// `null` ise dokunulamaz ve soluktur.
  final VoidCallback? onBas;

  /// Seçilebilen çipte seçili mi; düğmede `null`.
  final bool? secili;

  /// En az genişlik.
  final double enAz;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final renk = onBas == null ? r.metinDevreDisi : r.metin;
    return Semantics(
      container: true,
      button: true,
      enabled: onBas != null,
      selected: secili,
      onTap: onBas,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onBas,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 36,
              minWidth: enAz > 0 ? enAz : MimBoyut.dokunmaMin,
            ),
            padding: EdgeInsets.symmetric(horizontal: enAz > 0 ? 0 : 14),
            decoration: BoxDecoration(
              color: (secili ?? false) ? r.zeminSecili : r.zeminIkincil,
              border: Border.all(
                width: 1.5,
                color: (secili ?? false) ? r.marka : r.zeminIkincil,
              ),
              borderRadius: BorderRadius.circular(MimKose.tam),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(color: renk),
                child: DefaultTextStyle.merge(
                  style: MimYazi.etiketKucuk.copyWith(color: renk),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
