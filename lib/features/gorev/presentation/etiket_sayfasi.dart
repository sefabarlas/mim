import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Etiket sayfasını açar. Vazgeçilirse `null` döner.
Future<List<String>?> etiketSor(
  BuildContext context, {
  required List<String> secili,
}) => secimSayfasiAc(context, (_) => EtiketSayfasi(secili: secili));

/// Etiket arama, seçme ve yeni yazma. Yeni etiket görevle birlikte kaydedilir.
class EtiketSayfasi extends ConsumerStatefulWidget {
  /// Sayfayı kurar.
  const new({required this.secili, super.key});

  /// Görevin şimdiki etiketleri.
  final List<String> secili;

  @override
  ConsumerState<EtiketSayfasi> createState() => _EtiketSayfasiDurumu();
}

class _EtiketSayfasiDurumu extends ConsumerState<EtiketSayfasi> {
  final _arama = TextEditingController();
  late final List<String> _secili = [...widget.secili];

  /// Kayıtlı olmayan ama bu sayfada görünen etiketler.
  late final List<String> _yeni = [...widget.secili];
  List<String> _kayitli = const [];
  late final StreamSubscription<void> _abonelik;

  @override
  void initState() {
    super.initState();
    _abonelik = ref
        .read(gorevDeposuSaglayici)
        .etiketler()
        .listen((e) => setState(() => _kayitli = [for (final x in e) x.ad]));
  }

  @override
  void dispose() {
    unawaited(_abonelik.cancel());
    _arama.dispose();
    super.dispose();
  }

  String get _aranan => _arama.text.trim().replaceFirst(RegExp('^#+'), '');

  static bool _ayni(String a, String b) => kucult(a) == kucult(b);

  void _degistir(String ad) => setState(() {
    final vardi = _secili.any((s) => _ayni(s, ad));
    vardi ? _secili.removeWhere((s) => _ayni(s, ad)) : _secili.add(ad);
  });

  void _ekle() {
    final ad = _aranan;
    if (ad.isEmpty) return;
    if (!_hepsi.any((e) => _ayni(e, ad))) _yeni.add(ad);
    if (!_secili.any((s) => _ayni(s, ad))) _secili.add(ad);
    setState(_arama.clear);
  }

  List<String> get _hepsi => [
    ..._kayitli,
    for (final y in _yeni)
      if (!_kayitli.any((k) => _ayni(k, y))) y,
  ];

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final aranan = _aranan;
    final hepsi = _hepsi;
    final kenar = OutlineInputBorder(
      borderRadius: BorderRadius.circular(MimKose.tam),
      borderSide: BorderSide.none,
    );
    return SecimSayfasi(
      ad: 'Etiketler',
      satirlar: [
        TextField(
          controller: _arama,
          style: MimYazi.govde.copyWith(color: r.metin),
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onEditingComplete: _ekle,
          decoration: InputDecoration(
            hintText: 'Etiket ara veya yeni yaz',
            fillColor: r.zeminIkincil,
            prefixIcon: Icon(LucideIcons300.search, size: 20, color: r.metin),
            border: kenar,
            enabledBorder: kenar,
          ),
        ),
        const SizedBox(height: MimBosluk.b2),
        for (final ad in hepsi)
          if (kucult(ad).contains(kucult(aranan)))
            SecimSatiri(
              ad: ad,
              // Renk dördüncü dilimde seçilir; o zamana dek gri.
              sol: DecoratedBox(
                decoration: BoxDecoration(
                  color: r.renkGri,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 12),
              ),
              secili: _secili.any((s) => _ayni(s, ad)),
              onBas: () => _degistir(ad),
            ),
        if (aranan.isNotEmpty && !hepsi.any((e) => _ayni(e, aranan)))
          SecimSatiri(
            ad: '“$aranan” ekle',
            sol: Icon(LucideIcons300.plus, size: 20, color: r.metin),
            onBas: _ekle,
          ),
      ],
      alt: FilledButton(
        onPressed: () => Navigator.pop(context, _secili),
        child: const Text('Tamam'),
      ),
    );
  }
}
