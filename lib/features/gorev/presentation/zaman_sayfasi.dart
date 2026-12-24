import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/presentation/platform_secici.dart';
import 'package:mim/shared/bilesenler/bilgi_cipi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// "Ne zaman?" sayfasını açar. Vazgeçilirse `null`, tarih kaldırılırsa
/// `(null, null)` döner.
Future<(Gun?, GunSaati?)?> zamanSor(
  BuildContext context, {
  required Gun? tarih,
  required GunSaati? saat,
  required DateTime simdi,
}) => secimSayfasiAc(
  context,
  (_) => ZamanSayfasi(tarih: tarih, saat: saat, simdi: simdi),
);

/// Gün ve saat seçimi. Seçilen, "Tamam" deyince geçerli olur.
class ZamanSayfasi extends StatefulWidget {
  /// Sayfayı kurar.
  const new({
    required this.tarih,
    required this.saat,
    required this.simdi,
    super.key,
  });

  /// Görevin şimdiki günü.
  final Gun? tarih;

  /// Görevin şimdiki saati.
  final GunSaati? saat;

  /// Şu an.
  final DateTime simdi;

  @override
  State<ZamanSayfasi> createState() => _ZamanSayfasiDurumu();
}

class _ZamanSayfasiDurumu extends State<ZamanSayfasi> {
  late Gun? _tarih = widget.tarih;
  late GunSaati? _saat = widget.saat;
  late final Gun _bugun = Gun.an(widget.simdi);

  /// Cumartesi günü "hafta sonu" gelecek haftanınkidir; bugün zaten ilk satır.
  late final List<(String, Gun)> _hizliGunler = [
    ('Bugün', _bugun),
    ('Yarın', _bugun.ekle(1)),
    ('Hafta sonu', _bugun.ekle((5 - _bugun.haftaGunu) % 7 + 1)),
    ('Haftaya', _bugun.ekle(8 - _bugun.haftaGunu)),
  ];

  Future<void> _takvim() async {
    final gun = await takvimdenSor(
      context,
      ilk: _tarih ?? _bugun,
      bugun: _bugun,
    );
    if (gun != null && mounted) setState(() => _tarih = gun);
  }

  Future<void> _saatSec() async {
    final saat = await saatiSor(
      context,
      ilk: _saat ?? GunSaati((widget.simdi.hour + 1) % 24, 0),
    );
    if (saat == null || !mounted) return;
    setState(() {
      _saat = saat;
      _tarih ??= _siradakiGun(saat);
    });
  }

  /// Gün seçilmeden saat seçildiyse: bugün, saat geçtiyse yarın.
  Gun _siradakiGun(GunSaati s) {
    final simdi = widget.simdi;
    final gecti = s.saat * 60 + s.dakika <= simdi.hour * 60 + simdi.minute;
    return gecti ? _bugun.ekle(1) : _bugun;
  }

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    // Cuma günü "Yarın" ile "Hafta sonu" aynı gündür; ilki seçili görünür.
    final secili = _hizliGunler.indexWhere((g) => g.$2 == _tarih);
    final baskaGun = _tarih != null && secili < 0;
    return SecimSayfasi(
      ad: 'Ne zaman?',
      satirlar: [
        for (final (i, (ad, gun)) in _hizliGunler.indexed)
          SecimSatiri(
            ad: ad,
            aciklama: kisaGun(gun),
            secili: i == secili,
            onBas: () => setState(() => _tarih = gun),
          ),
        SecimSatiri(
          ad: 'Takvimden seç',
          aciklama: baskaGun ? kisaGun(_tarih!) : null,
          secili: baskaGun,
          ileri: true,
          onBas: _takvim,
        ),
        const Divider(),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Row(
            spacing: MimBosluk.b3,
            children: [
              Icon(LucideIcons300.bell, size: 22, color: r.metin),
              Expanded(
                child: Text(
                  'Saat',
                  style: MimYazi.govde.copyWith(
                    fontSize: MimYazi.gorevAdi.fontSize,
                    color: r.metin,
                  ),
                ),
              ),
              if (_saat case final saat?)
                BilgiCipi(
                  ad: saat.metin,
                  kaldirAdi: 'Saati kaldır',
                  onBas: _saatSec,
                  onKaldir: () => setState(() => _saat = null),
                )
              else
                TextButton(onPressed: _saatSec, child: const Text('Saat seç')),
            ],
          ),
        ),
        if (_saat != null)
          Padding(
            padding: const EdgeInsets.only(top: MimBosluk.b1),
            child: Text(
              'Zamanında, 10 dakika ve 1 saat sonra hatırlatır. '
              'Tamamlarsan durur.',
              style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ),
      ],
      alt: Row(
        spacing: MimBosluk.b2,
        children: [
          if (widget.tarih != null)
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, (null, null)),
                child: const Text('Tarihi kaldır'),
              ),
            ),
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.pop(context, (_tarih, _saat)),
              child: const Text('Tamam'),
            ),
          ),
        ],
      ),
    );
  }
}
