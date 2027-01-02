import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Listeyi sorar; dokunulan hemen seçilir. "Yeni liste" açılırsa seçilen odur,
/// ondan vazgeçilirse seçime dönülür. Seçimden vazgeçilirse `null` döner.
Future<({String? liste})?> listeSor(
  BuildContext context,
  WidgetRef ref, {
  required String? secili,
}) async {
  while (true) {
    if (!context.mounted) return null;
    final secim = await secimSayfasiAc<ListeSecimi>(
      context,
      (_) => ListeSayfasi(secili: secili),
    );
    if (secim == null) return null;
    if (!secim.yeni) return (liste: secim.liste);
    if (!context.mounted) return null;
    if (await yeniListeSor(context, ref) case final acilan?) {
      return (liste: acilan.kimlik);
    }
  }
}

/// Sayfada dokunulan: bir liste, "Listesiz" veya "Yeni liste".
typedef ListeSecimi = ({String? liste, bool yeni});

/// Görevin listesi.
class ListeSayfasi extends ConsumerWidget {
  /// Sayfayı kurar.
  const new({required this.secili, super.key});

  /// Görevin şimdiki listesi.
  final String? secili;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.mimRenkler;
    final listeler = ref.watch(listelerSaglayici).value;
    void sec(String? liste) =>
        Navigator.pop<ListeSecimi>(context, (liste: liste, yeni: false));
    return SecimSayfasi(
      ad: 'Liste',
      satirlar: [
        SecimSatiri(
          ad: 'Listesiz',
          secili: secili == null,
          onBas: () => sec(null),
        ),
        for (final (:liste, acik: _) in listeler ?? const <Never>[])
          SecimSatiri(
            ad: liste.ad,
            sol: RenkNoktasi(renk: liste.renk),
            aciklama: liste.ortak ? ref.watch(ortakYazisiSaglayici) : null,
            secili: liste.kimlik == secili,
            onBas: () => sec(liste.kimlik),
          ),
        SecimSatiri(
          ad: 'Yeni liste',
          sol: Icon(LucideIcons300.plus, size: 20, color: r.metinMarka),
          marka: true,
          onBas: () =>
              Navigator.pop<ListeSecimi>(context, (liste: null, yeni: true)),
        ),
        if (ref.watch(ortakIsaretiSaglayici) != null &&
            (listeler?.any((l) => l.liste.ortak) ?? false))
          Padding(
            padding: const EdgeInsets.only(top: MimBosluk.b2),
            child: Text(
              'Ortak listeye taşıdığın görev iki telefonda da görünür.',
              style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ),
      ],
    );
  }
}
