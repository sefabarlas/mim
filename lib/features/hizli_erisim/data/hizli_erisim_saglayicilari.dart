import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim.dart';
import 'package:mim/features/hizli_erisim/data/widget_yazici.dart';

/// Widget, kutucuk ve kısayolların telefon tarafı; testler sahtesini verir.
final hizliErisimSaglayici = Provider<HizliErisim>(
  (ref) => const TelefonHizliErisimi(),
);

/// Widget'ın özetini yazan.
final widgetYaziciSaglayici = Provider<WidgetYazici>(
  (ref) => WidgetYazici(
    ref.watch(gorevDeposuSaglayici),
    ref.watch(ayarDeposuSaglayici),
    ref.watch(hizliErisimSaglayici),
    simdi: ref.watch(saatSaglayici),
  ),
);
