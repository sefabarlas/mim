import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';

/// Birlikte işini yapar; başka hesap işi sürüyorsa hiçbir şey yapmaz. Bitince
/// [bitti], olmazsa nedenini alan [olmadi] çalışır. Ekran kapansa da iş sürer.
Future<void> birlikteYap(
  WidgetRef ref,
  Future<void> Function() yap, {
  required void Function(String neden) olmadi,
  void Function()? bitti,
}) async {
  final denetim = ref.read(hesapIsiSaglayici.notifier);
  if (!denetim.basla()) return;
  String? neden;
  try {
    await yap();
  } on Object catch (hata, iz) {
    neden = birlikteSorunu(hata);
    if (neden == null) {
      neden = 'Yeniden dene.';
      hatayiBildir(hata, iz);
    }
  } finally {
    denetim.bitir();
  }
  if (neden == null) {
    bitti?.call();
  } else {
    olmadi(neden);
  }
}
