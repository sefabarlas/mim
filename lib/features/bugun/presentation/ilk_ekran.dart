import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

const _ornekler = [
  'yarın 15’te Ayşe’yi ara',
  'her pazartesi 9’da haftalık plan',
  '2 saat sonra çamaşırı as',
];

/// Hiç görev yazılmamışken Bugün: davet, örnek cümleler ve ilk görev düğmesi.
BosDurum ilkEkran(BuildContext context, WidgetRef ref, DateTime an) {
  final bolumler = ref.watch(gunBolumleriSaglayici);
  void yaz() => unawaited(yazmaAlaniAc(context, ref));

  Ornek ornek(String cumle) {
    final c = coz(cumle, simdi: an, bolumler: bolumler);
    final saat = c.saat!.metin;
    final tekrar = c.tekrar;
    return (
      cumle: cumle,
      ikon: tekrar == null ? LucideIcons300.bell : LucideIcons300.repeat,
      sonuc: tekrar == null
          ? cipZamani(c.tarih!, c.saat, bugun: Gun.an(an))
          : '${tekrarMetni(tekrar)} $saat',
      onBas: () {
        final metin = ref.read(taslakSaglayici).metin.trim();
        // Yarım kalan yazının üstüne yazılmaz; dokunulmamış örnek sayılmaz.
        if (metin.isEmpty || _ornekler.contains(metin)) {
          ref.read(taslakSaglayici.notifier).metinYaz(cumle);
        } else {
          ref.read(dinlemeSaglayici.notifier).taslakDuruyor();
        }
        yaz();
      },
    );
  }

  return BosDurum(
    baslik: 'Aklındakini buraya bırak',
    metin: ref.watch(mikrofonVarSaglayici)
        ? 'Yaz ya da söyle. Zamanını da eklersen vakti gelince üç kez '
              'hatırlatır.'
        : 'Zamanını da yazarsan vakti gelince üç kez hatırlatır.',
    mim: true,
    ornekler: [for (final o in _ornekler) ornek(o)],
    eylem: FilledButton.icon(
      onPressed: yaz,
      icon: const Icon(LucideIcons300.plus, size: 20),
      label: const Text('İlk görevi yaz'),
    ),
    dip: 'Hesap gerekmez, görevlerin bu telefonda durur.',
  );
}
