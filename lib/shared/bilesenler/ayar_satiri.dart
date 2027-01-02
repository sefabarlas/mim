import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Ayar veya özellik satırlarını tek kartta toplar.
class AyarGrubu extends StatelessWidget {
  /// Kartı kurar.
  const new({required this.satirlar, super.key});

  /// Yukarıdan aşağıya satırlar.
  final List<Widget> satirlar;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Material(
      color: r.zeminYukseltilmis,
      borderRadius: BorderRadius.circular(MimKose.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, s) in satirlar.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: r.cizgi),
            s,
          ],
        ],
      ),
    );
  }
}

/// Kart içinde bir özellik: ikon, ad ve sağda değeri. Dokununca seçim açılır.
class OzellikSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.ikon,
    required this.ad,
    required this.onBas,
    this.deger,
    this.isaret,
    this.etiketler = const [],
    this.bosDeger,
    super.key,
  });

  /// Soldaki ikon.
  final IconData ikon;

  /// Özelliğin adı.
  final String ad;

  /// Değeri.
  final String? deger;

  /// Değerin solundaki işaret: liste rengi, öncelik çubukları.
  final Widget? isaret;

  /// Değer yerine renkleriyle etiketler.
  final List<({String ad, Renk renk})> etiketler;

  /// Değer yokken yazan soluk metin: "Yok".
  final String? bosDeger;

  /// Dokununca.
  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final adYazisi = Text(ad, style: MimYazi.govde.copyWith(color: r.metin));
    final degerYazisi = switch ((deger, bosDeger)) {
      _ when etiketler.isNotEmpty => Wrap(
        spacing: MimBosluk.b3,
        children: [
          for (final e in etiketler)
            EtiketYazisi(ad: e.ad, renk: e.renk, kalin: true),
        ],
      ),
      (final d?, _) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          ?isaret,
          Flexible(
            child: Text(
              d,
              style: MimYazi.etiketKucuk.copyWith(
                color: r.metin,
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
              ),
            ),
          ),
        ],
      ),
      (_, final b?) => Text(
        b,
        style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
      _ => null,
    };
    return Semantics(
      button: onBas != null,
      child: InkWell(
        onTap: onBas,
        child: _Satir(
          enAz: 56,
          children: [
            Icon(ikon, size: 22, color: r.metinIkincil),
            Expanded(
              child: context.yaziBuyuk
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [adYazisi, ?degerYazisi],
                    )
                  // Yan yana sığmayan değer alta iner.
                  : Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: MimBosluk.b3,
                      children: [adYazisi, ?degerYazisi],
                    ),
            ),
            if (onBas != null)
              Icon(LucideIcons300.chevronRight, size: 20, color: r.metin),
          ],
        ),
      ),
    );
  }
}

/// Kart içinde bir ayar veya bilgi: ad, varsa açıklaması ve sağda değeri.
/// Dokununca başka bir ekran veya seçim açılır.
class AyarSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.ad,
    required this.onBas,
    this.ikon,
    this.isaret,
    this.aciklama,
    this.deger,
    this.sayili = false,
    super.key,
  });

  /// Soldaki ikon.
  final IconData? ikon;

  /// Soldaki işaret, ikon yerine: liste rengi.
  final Widget? isaret;

  /// Ayarın adı.
  final String ad;

  /// Adın altındaki açıklama.
  final String? aciklama;

  /// Şimdiki değeri.
  final String? deger;

  /// Alt alta gelen sayılar hizalansın mı.
  final bool sayili;

  /// Dokununca; boşsa satır yalnız bilgidir, oku da yoktur.
  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final deger = switch (this.deger) {
      final d? => Text(
        d,
        style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
      null => null,
    };
    final ad = _AdVeAciklama(ad: this.ad, aciklama: aciklama, sayili: sayili);
    return MergeSemantics(
      child: Semantics(
        button: onBas != null,
        child: InkWell(
          onTap: onBas,
          child: _Satir(
            enAz: 60,
            children: [
              if (isaret case final isaret?)
                SizedBox(width: 24, child: Center(child: isaret))
              else if (ikon case final ikon?)
                Icon(ikon, size: 24, color: r.metin),
              Expanded(
                child: context.yaziBuyuk
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [ad, ?deger],
                      )
                    // Yan yana sığmayan değer alta iner.
                    : Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: MimBosluk.b3,
                        children: [ad, ?deger],
                      ),
              ),
              if (onBas != null)
                Icon(LucideIcons300.chevronRight, size: 20, color: r.metin),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kart içinde açılıp kapanan ayar.
class AnahtarSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.ad,
    required this.aciklama,
    required this.acik,
    required this.onDegis,
    this.ikon,
    super.key,
  });

  /// Soldaki ikon.
  final IconData? ikon;

  /// Ayarın adı.
  final String ad;

  /// Altındaki açıklama.
  final String aciklama;

  /// Açık mı.
  final bool acik;

  /// Satıra veya anahtara dokununca yeni değerle çalışır.
  final ValueChanged<bool> onDegis;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onDegis(!acik),
        child: _Satir(
          enAz: 60,
          children: [
            if (ikon case final ikon?) Icon(ikon, size: 24, color: r.metin),
            Expanded(
              child: _AdVeAciklama(ad: ad, aciklama: aciklama),
            ),
            Switch(
              value: acik,
              onChanged: onDegis,
              // Satırın her yeri dokunulur; anahtar onu uzatmaz.
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdVeAciklama extends StatelessWidget {
  const new({required this.ad, required this.aciklama, this.sayili = false});

  final String ad;
  final String? aciklama;
  final bool sayili;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final rakam = sayili ? const [FontFeature.tabularFigures()] : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ad,
          style: MimYazi.govde.copyWith(color: r.metin, fontFeatures: rakam),
        ),
        if (aciklama case final aciklama?)
          Text(
            aciklama,
            style: MimYazi.ikincil.copyWith(
              color: r.metinIkincil,
              fontFeatures: rakam,
            ),
          ),
      ],
    );
  }
}

class _Satir extends StatelessWidget {
  const new({required this.enAz, required this.children});

  final double enAz;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: enAz),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MimBosluk.b4,
        vertical: MimBosluk.b2,
      ),
      child: Row(spacing: MimBosluk.b3, children: children),
    ),
  );
}
