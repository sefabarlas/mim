import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';

/// Yedek klasörü bu kadar açık görev birikince hatırlatılır.
const yedekUyarisiEsigi = 3;

/// Bugün ekranında yedek klasörü hatırlatılsın mı. Yalnız klasörü kullanıcının
/// seçtiği telefonda, günlük yedek açıkken; kapatılınca veya klasör seçilince
/// bir daha gelmez. Hatırlatma uyarısı varken bekler.
final yedekUyarisiSaglayici = Provider<bool>((ref) {
  final d = ref.watch(yedekDurumuSaglayici).value;
  if (d == null || d.yeriVar || !d.gunluk) return false;
  if (ref.watch(_kapandiSaglayici).value ?? true) return false;
  if ((ref.watch(_acikSayisiSaglayici).value ?? 0) < yedekUyarisiEsigi) {
    return false;
  }
  return ref.watch(uyariBelliSaglayici) && ref.watch(uyariSaglayici) == null;
});

final _kapandiSaglayici = StreamProvider<bool>(
  (ref) => ref.watch(ayarDeposuSaglayici).izle(Ayar.yedekUyarisiKapandi),
);

final _acikSayisiSaglayici = StreamProvider<int>(
  (ref) => ref.watch(gorevDeposuSaglayici).acikSayisi(),
);

/// Klasör seçilmediği için yedek alınmadığını söyler; kapatılabilir.
class YedekUyarisi extends ConsumerWidget {
  /// Şeridi kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => UyariSeridi(
    ikon: LucideIcons300.folder,
    baslik: 'Yedek alınmıyor',
    metin: 'Yedeklerin duracağı klasör seçilmedi.',
    dugme: 'Klasör seç',
    onBas: () => unawaited(context.push('/yedek')),
    onKapat: () => unawaited(
      ayarYaz(
        context,
        ref,
        (depo) => depo.yaz(Ayar.yedekUyarisiKapandi, acik: true),
      ),
    ),
  );
}
