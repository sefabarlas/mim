import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/oncelik_isareti.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Listelerdeki görev: zaman solda, ad ortada, halka sağda.
///
/// Yazı büyükken zaman adın üstüne çıkar.
class GorevSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.ad,
    required this.onHalka,
    required this.onBas,
    this.zaman,
    this.geciken = false,
    this.durum = HalkaDurumu.bos,
    this.tekrar,
    this.altGorev,
    this.oncelik = Oncelik.yok,
    this.liste,
    this.ortak,
    this.kim,
    this.etiketler = const [],
    this.onYarina,
    super.key,
  });

  /// Görevin adı; kesilmez, alt satıra iner.
  final String ad;

  /// Soldaki zaman. `null` ise sütun açılmaz, boşsa yeri korunur.
  final String? zaman;

  /// Zamanı geçmiş mi; yalnız zamanın rengini değiştirir.
  final bool geciken;

  /// Halkanın hâli.
  final HalkaDurumu durum;

  /// Adın altında gösterilen tekrar: "Her pazartesi".
  final String? tekrar;

  /// Biten ve toplam alt görev: "2/5".
  final String? altGorev;

  /// Adın altında gösterilen öncelik.
  final Oncelik oncelik;

  /// Adın altında gösterilen liste.
  final String? liste;

  /// Liste ortaksa yanındaki iki kişi simgesinin okunuşu: "Ayşe ile
  /// birlikte".
  final String? ortak;

  /// Ortak işin kimde olduğu: "Sende", "Ayşe aldı".
  final String? kim;

  /// Adın altında gösterilen etiketler.
  final List<({String ad, Renk renk})> etiketler;

  /// Halkaya dokununca çalışır.
  final VoidCallback onHalka;

  /// Satıra dokununca çalışır.
  final VoidCallback onBas;

  /// Görevi yarına alır; ekran okuyucuda satırın eylemi olarak sunulur.
  final VoidCallback? onYarina;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final buyuk = context.yaziBuyuk;
    final tamam = durum == HalkaDurumu.tamam;
    final zaman = this.zaman;

    final zamanYazisi = zaman == null || zaman.isEmpty
        ? null
        : Text(
            zaman,
            style: MimYazi.zaman.copyWith(
              color: geciken ? r.geciken : r.metinIkincil,
              fontWeight: geciken ? FontWeight.w700 : null,
              fontVariations: geciken
                  ? const [FontVariation('wght', 650)]
                  : null,
            ),
          );

    Text bilgi(String metin, {String? okunan}) => Text(
      metin,
      semanticsLabel: okunan,
      style: MimYazi.ikincil.copyWith(
        color: r.metinIkincil,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final bilgiler = [
      if (tekrar case final tekrar?) bilgi(tekrar),
      if (altGorev case final sayi?) bilgi(sayi, okunan: 'Alt görev $sayi'),
      if (oncelik != Oncelik.yok) OncelikIsareti(duzey: oncelik),
      if (liste case final liste?)
        if (ortak case final ortak?)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: MimBosluk.b1,
            children: [
              OrtakIsareti(ad: ortak, renk: r.metinIkincil),
              Flexible(child: bilgi(liste)),
            ],
          )
        else
          bilgi(liste),
      if (kim case final kim?) bilgi(kim),
      for (final (:ad, :renk) in etiketler) EtiketYazisi(ad: ad, renk: renk),
    ];

    final icerik = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ad,
          style: MimYazi.gorevAdi.copyWith(
            color: tamam ? r.metinIkincil : r.metin,
            decoration: tamam ? TextDecoration.lineThrough : null,
            decorationColor: r.metinIkincil,
            fontWeight: tamam ? FontWeight.w500 : null,
            fontVariations: tamam ? const [FontVariation('wght', 500)] : null,
          ),
        ),
        if (bilgiler.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: bilgiler,
          ),
      ],
    );

    final Widget metinler;
    var halkaUstu = 2.0;
    if (buyuk) {
      const ust = MimBosluk.b3;
      halkaUstu += ust;
      if (zamanYazisi != null) {
        halkaUstu +=
            MediaQuery.textScalerOf(context).scale(MimYazi.zaman.fontSize!) *
            MimYazi.zaman.height!;
      }
      metinler = Padding(
        padding: const EdgeInsets.only(top: ust, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [?zamanYazisi, icerik],
        ),
      );
    } else {
      // Sütun yazıyla birlikte genişler ki "Saatsiz" bölünmesin.
      final sutun = zaman == null
          ? null
          : SizedBox(
              width: MimBoyut.zamanSutunu * context.yaziKati,
              child: Padding(
                padding: const EdgeInsets.only(top: 14, right: MimBosluk.b2),
                child: zamanYazisi,
              ),
            );
      metinler = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?sutun,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 10),
              child: icerik,
            ),
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: true,
                customSemanticsActions: {
                  const CustomSemanticsAction(label: 'Yarına al'): ?onYarina,
                },
                child: InkWell(
                  onTap: onBas,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: Padding(
                      padding: const EdgeInsets.only(left: MimBosluk.b5),
                      child: metinler,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: halkaUstu, right: MimBosluk.b2),
            child: GorevHalkasi(durum: durum, onBas: onHalka),
          ),
        ],
      ),
    );
  }
}
