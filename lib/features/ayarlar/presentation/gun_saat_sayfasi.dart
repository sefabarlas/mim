import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/presentation/platform_secici.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Haftanın gününü ve saati sorar; vazgeçilirse `null`.
Future<(int, GunSaati)?> gunVeSaatSor(
  BuildContext context, {
  required int gun,
  required GunSaati saat,
}) => secimSayfasiAc(context, (_) => GunSaatSayfasi(gun: gun, saat: saat));

/// "Gün ve saat". Seçilen, "Tamam" deyince geçerli olur.
class GunSaatSayfasi extends StatefulWidget {
  /// Sayfayı kurar.
  const new({required this.gun, required this.saat, super.key});

  /// Şimdiki gün: pazartesi 1, pazar 7.
  final int gun;

  /// Şimdiki saat.
  final GunSaati saat;

  @override
  State<GunSaatSayfasi> createState() => _GunSaatSayfasiDurumu();
}

class _GunSaatSayfasiDurumu extends State<GunSaatSayfasi> {
  late int _gun = widget.gun;
  late GunSaati _saat = widget.saat;

  Future<void> _saatSec() async {
    final saat = await saatiSor(context, ilk: _saat);
    if (saat != null && mounted) setState(() => _saat = saat);
  }

  @override
  Widget build(BuildContext context) => SecimSayfasi(
    ad: 'Gün ve saat',
    satirlar: [
      for (final (i, ad) in gunAdlari.indexed)
        SecimSatiri(
          ad: ad,
          secili: _gun == i + 1,
          onBas: () => setState(() => _gun = i + 1),
        ),
      const Divider(),
      SecimSatiri(
        ad: 'Saat',
        aciklama: _saat.metin,
        ileri: true,
        onBas: _saatSec,
      ),
    ],
    alt: FilledButton(
      onPressed: () => Navigator.pop(context, (_gun, _saat)),
      child: const Text('Tamam'),
    ),
  );
}
