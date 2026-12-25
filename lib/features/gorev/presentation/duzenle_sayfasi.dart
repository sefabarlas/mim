import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

const _listeVar = 'Bu adda bir liste var.';
const _etiketVar = 'Bu adda bir etiket var.';

/// Yeni liste sayfasını açar. Vazgeçilirse `null` döner.
Future<Liste?> yeniListeSor(BuildContext context, WidgetRef ref) async {
  final depo = ref.read(listeDeposuSaglayici);
  // Listeler ekranı kapalıyken sağlayıcı daha okumamış olabilir.
  final dolu = {
    for (final o in await ref.read(listelerSaglayici.future)) o.liste.renk,
  };
  if (!context.mounted) return null;
  Liste? acilan;
  await secimSayfasiAc<DuzenSonucu>(
    context,
    (_) => DuzenleSayfasi(
      baslik: 'Yeni liste',
      renk: Renk.values.firstWhere(
        (r) => !dolu.contains(r),
        orElse: () => Renk.values.first,
      ),
      adVar: _listeVar,
      onKaydet: (ad, renk) async =>
          (acilan = await depo.listeAc(ad, renk)) != null,
    ),
  );
  return acilan;
}

/// Listenin adını ve rengini düzenler. Sil denirse [DuzenSonucu.sil] döner;
/// silmek çağırana kalır.
Future<DuzenSonucu?> listeDuzenle(
  BuildContext context,
  WidgetRef ref,
  Liste liste,
) => secimSayfasiAc(
  context,
  (_) => DuzenleSayfasi(
    baslik: 'Listeyi düzenle',
    ad: liste.ad,
    renk: liste.renk,
    adVar: _listeVar,
    silinir: true,
    onKaydet: (ad, renk) => ref
        .read(listeDeposuSaglayici)
        .listeDegistir(liste.kimlik, ad: ad, renk: renk),
  ),
);

/// Etiketin adını ve rengini düzenler. Sil denirse [DuzenSonucu.sil] döner;
/// silmek çağırana kalır.
Future<DuzenSonucu?> etiketDuzenle(
  BuildContext context,
  WidgetRef ref,
  Etiket etiket,
) => secimSayfasiAc(
  context,
  (_) => DuzenleSayfasi(
    baslik: 'Etiketi düzenle',
    ad: etiket.ad,
    renk: etiket.renk,
    adVar: _etiketVar,
    silinir: true,
    onKaydet: (ad, renk) => ref
        .read(listeDeposuSaglayici)
        .etiketDegistir(etiket.kimlik, ad: ad, renk: renk),
  ),
);

/// Düzenleme sayfası nasıl kapandı.
enum DuzenSonucu {
  /// Ad ve renk kaydedildi.
  kaydedildi,

  /// Sil düğmesine basıldı.
  sil,
}

/// Liste ve etiketin adı ile rengi; var olanda silme de.
class DuzenleSayfasi extends StatefulWidget {
  /// Sayfayı kurar.
  const new({
    required this.baslik,
    required this.renk,
    required this.adVar,
    required this.onKaydet,
    this.ad = '',
    this.silinir = false,
    super.key,
  });

  /// Sayfanın adı: "Yeni liste".
  final String baslik;

  /// Şimdiki ad; yenide boştur.
  final String ad;

  /// Seçili gelen renk.
  final Renk renk;

  /// Ad başkasındaysa gösterilen cümle.
  final String adVar;

  /// "Sil" düğmesi var mı.
  final bool silinir;

  /// Kaydeder; ad başkasındaysa `false` döner.
  final Future<bool> Function(String ad, Renk renk) onKaydet;

  @override
  State<DuzenleSayfasi> createState() => _DuzenleSayfasiDurumu();
}

class _DuzenleSayfasiDurumu extends State<DuzenleSayfasi> {
  late final TextEditingController _ad = TextEditingController(text: widget.ad);
  late Renk _renk = widget.renk;
  String? _hata;
  bool _kaydediliyor = false;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (_kaydediliyor || _ad.text.trim().isEmpty) return;
    setState(() => _kaydediliyor = true);
    String? hata;
    try {
      if (!await widget.onKaydet(_ad.text, _renk)) hata = widget.adVar;
    } on Object catch (e, iz) {
      hata = 'Kaydedilemedi. Yeniden dene.';
      hatayiBildir(e, iz);
    }
    if (!mounted) return;
    if (hata == null) return Navigator.pop(context, DuzenSonucu.kaydedildi);
    setState(() {
      _hata = hata;
      _kaydediliyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return SecimSayfasi(
      ad: widget.baslik,
      satirlar: [
        Text(
          'Ad',
          style: MimYazi.ikincil.copyWith(
            color: r.metin,
            fontWeight: FontWeight.w600,
            fontVariations: const [FontVariation('wght', 600)],
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: 'Ad',
          child: TextField(
            controller: _ad,
            autofocus: widget.ad.isEmpty,
            style: MimYazi.govde.copyWith(color: r.metin),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _hata = null),
            onEditingComplete: () => unawaited(_kaydet()),
            decoration: InputDecoration(
              error: switch (_hata) {
                final hata? => _Hata(hata),
                null => null,
              },
            ),
          ),
        ),
        const SizedBox(height: MimBosluk.b5),
        Text('Renk', style: MimYazi.bolum.copyWith(color: r.metin)),
        const SizedBox(height: MimBosluk.b2),
        RenkSecimi(
          secili: _renk,
          onSec: (renk) => setState(() => _renk = renk),
        ),
      ],
      alt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MimBosluk.b2,
        children: [
          FilledButton(
            onPressed: _kaydediliyor || _ad.text.trim().isEmpty
                ? null
                : () => unawaited(_kaydet()),
            child: const Text('Kaydet'),
          ),
          if (widget.silinir)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: r.hata,
                side: BorderSide(color: r.hata, width: 1.5),
              ),
              onPressed: () => Navigator.pop(context, DuzenSonucu.sil),
              child: const Text('Sil'),
            ),
        ],
      ),
    );
  }
}

class _Hata extends StatelessWidget {
  const new(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) {
    final renk = context.mimRenkler.hata;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(LucideIcons300.circleAlert, size: 16, color: renk),
          ),
          Expanded(
            child: Text(metin, style: MimYazi.ikincil.copyWith(color: renk)),
          ),
        ],
      ),
    );
  }
}

/// Sekiz renk yan yana; seçili olanın çevresinde halka vardır.
class RenkSecimi extends StatelessWidget {
  /// Seçimi kurar.
  const new({required this.secili, required this.onSec, super.key});

  /// Seçili renk.
  final Renk secili;

  /// Renge dokununca çalışır.
  final ValueChanged<Renk> onSec;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Row(
      children: [
        for (final renk in Renk.values)
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: renk == secili,
              label: renk.metin,
              onTap: () => onSec(renk),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => onSec(renk),
                child: SizedBox(
                  height: MimBoyut.dokunmaMin,
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      padding: const EdgeInsets.all(3),
                      decoration: renk == secili
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(width: 2, color: r.metin),
                            )
                          : null,
                      alignment: Alignment.center,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: renk.tema(r),
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox.square(dimension: 28),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
