import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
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
/// Yeni girilen telefonda hesaptaki görevler gelene kadar bekletir.
BosDurum ilkEkran(BuildContext context, WidgetRef ref, DateTime an) {
  if (ref.watch(hesapBilgisiSaglayici).value case Girilmis(
    hal: Geliyor(:final oran),
  )) {
    return BosDurum(
      baslik: geliyorBasligi,
      metin: geliyorMetni,
      ilerleme: oran,
    );
  }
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
        if (!ref.read(taslakSaglayici.notifier).ornekYaz(cumle)) {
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
    dip: ref.watch(hesaptaSaglayici)
        ? null
        : [
            'Hesap gerekmez, görevlerin bu telefonda durur.',
            if (ref.watch(hesapSaglayici) != null)
              'Hesabın varsa Ayarlar’dan gir.',
          ].join(' '),
  );
}
