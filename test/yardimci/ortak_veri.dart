import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Bu telefondaki kişinin ortak alandaki kimliği.
const benUye = 'a0000000-0000-4000-8000-000000000001';

/// Karşıdakinin kimliği; adı "Ayşe"dir.
const karsiUye = 'a0000000-0000-4000-8000-000000000002';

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
          uye: const Value(benUye),
          karsiUye: Value(katildi ? karsiUye : null),
          karsiAd: Value(katildi ? 'Ayşe' : null),
        ),
      );
}
