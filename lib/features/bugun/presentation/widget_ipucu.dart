import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim_saglayicilari.dart';
import 'package:mim/features/yedek/presentation/yedek_uyarisi.dart';
import 'package:mim/shared/bilesenler/ipucu_kutusu.dart';
import 'package:mim/shared/telefon_hatasi.dart';

/// Bu kadar görev yazılınca ana ekran widget'ı önerilir.
const widgetIpucuEsigi = 5;

/// Ana ekran widget'ı önerilsin mi. Bir kez, uyarı yokken; kapatılınca veya
/// widget eklenince bir daha gelmez.
final widgetIpucuSaglayici = Provider<bool>((ref) {
  if (ref.watch(_kapandiSaglayici).value ?? true) return false;
  if ((ref.watch(_yazilanSaglayici).value ?? 0) < widgetIpucuEsigi) {
    return false;
  }
  if (ref.watch(_widgetVarSaglayici).value ?? true) return false;
  return ref.watch(uyariBelliSaglayici) &&
      ref.watch(uyariSaglayici) == null &&
      !ref.watch(yedekUyarisiSaglayici);
});

final _kapandiSaglayici = StreamProvider<bool>(
  (ref) => ref.watch(ayarDeposuSaglayici).izle(Ayar.widgetIpucuKapandi),
);

final _yazilanSaglayici = StreamProvider<int>(
  (ref) => ref.watch(gorevDeposuSaglayici).yazilanSayisi(),
);

/// Widget görülünce ipucu kapanır; sonradan kaldırılırsa yeniden önerilmez.
final _widgetVarSaglayici = FutureProvider<bool>((ref) async {
  final yasam = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(yasam.dispose);
  final ayarlar = ref.watch(ayarDeposuSaglayici);
  final var_ = await ref.watch(hizliErisimSaglayici).widgetVar();
  if (var_) await ayarlar.yaz(Ayar.widgetIpucuKapandi, acik: true);
  return var_;
});

/// "Mim'i ana ekrana koy". Android'de telefonun ekleme penceresini ister;
/// eklenmediyse ve iPhone'da yolu söyler.
class WidgetIpucu extends ConsumerStatefulWidget {
  /// Kutuyu kurar.
  const new({super.key});

  @override
  ConsumerState<WidgetIpucu> createState() => _WidgetIpucuDurumu();
}

class _WidgetIpucuDurumu extends ConsumerState<WidgetIpucu> {
  bool _istendi = false;

  /// Bazı telefonlar pencereyi açmadan "açtım" der; yol her durumda yazılır,
  /// widget eklendiyse kutu zaten kalkar.
  void _ekle() {
    setState(() => _istendi = true);
    unawaited(
      ref
          .read(hizliErisimSaglayici)
          .widgetEkle()
          .then((_) {}, onError: TelefonHatasi.bildir),
    );
  }

  @override
  Widget build(BuildContext context) {
    final iphone = Theme.of(context).platform == TargetPlatform.iOS;
    final yol = iphone || _istendi;
    return IpucuKutusu(
      baslik: 'Mim’i ana ekrana koy',
      metin: switch (yol) {
        _ when iphone =>
          'Ana ekranda boş yere uzun bas, Düzenle’den Mim widget’ını ekle.',
        true => 'Ana ekranda boş yere uzun bas, Widget’lardan Mim’i ekle.',
        false => 'Bugünün işlerini görür, uygulamayı aramadan eklersin.',
      },
      dugme: yol ? null : 'Widget ekle',
      onBas: yol ? null : _ekle,
      onKapat: () => unawaited(
        ayarYaz(
          context,
          ref,
          (depo) => depo.yaz(Ayar.widgetIpucuKapandi, acik: true),
        ),
      ),
    );
  }
}
