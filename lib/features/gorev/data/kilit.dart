import 'dart:async';

import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Kilidin yenilenmeden kaldığı süre.
const kilitSuresi = Duration(seconds: 30);

/// [is_]i, aynı [ad]la başka bir Mim çalışmıyorken yapar. Açık Mim ile arka
/// planda uyanan Mim aynı veritabanını ayrı ayrı açar; birbirlerini buradan
/// görürler.
///
/// Yarıda ölenin kilidi [kilitSuresi] sonunda düşer. [simdi] telefonun
/// saatidir; saat geri alındıysa da kimse süresinden çok beklemez.
Future<T> kilitliyken<T>(
  Veritabani vt,
  String ad, {
  required String sahip,
  required DateTime Function() simdi,
  required Future<T> Function() is_,
  Duration aralik = const Duration(milliseconds: 250),
}) async {
  while (!await _al(vt, ad, sahip, simdi())) {
    await Future<void>.delayed(aralik);
  }
  final yenile = Timer.periodic(
    kilitSuresi ~/ 3,
    (_) => unawaited(_al(vt, ad, sahip, simdi()).catchError((_) => false)),
  );
  try {
    return await is_();
  } finally {
    yenile.cancel();
    await (vt.delete(
      vt.kilitler,
    )..where((k) => k.ad.equals(ad) & k.sahip.equals(sahip))).go();
  }
}

Future<bool> _al(Veritabani vt, String ad, String sahip, DateTime simdi) async {
  final an = simdi.millisecondsSinceEpoch;
  final bitis = an + kilitSuresi.inMilliseconds;
  return await vt.customUpdate(
        'INSERT INTO kilit (ad, sahip, bitis) VALUES (?1, ?2, ?3) '
        'ON CONFLICT (ad) DO UPDATE SET '
        'sahip = excluded.sahip, bitis = excluded.bitis '
        'WHERE sahip = ?2 OR bitis <= ?4 OR bitis > ?3',
        variables: [
          Variable(ad),
          Variable(sahip),
          Variable(bitis),
          Variable(an),
        ],
      ) >
      0;
}
