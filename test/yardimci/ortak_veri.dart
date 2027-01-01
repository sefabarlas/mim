import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Girilmiş bir hesap ve ortak alan; [katildi] ise içinde iki kişi vardır.
Future<void> birlikteKur(Veritabani vt, {bool katildi = true}) async {
  await vt
      .into(vt.hesaplar)
      .insert(
        HesaplarCompanion.insert(cihaz: 'c1', alan: 'kisisel', nesil: 'n1'),
      );
  await vt
      .into(vt.ortakliklar)
      .insert(
        OrtakliklarCompanion.insert(
          kisisel: 'kisisel',
          alan: const Value('ortak'),
          uye: const Value('u1'),
          karsiUye: Value(katildi ? 'u2' : null),
        ),
      );
}
