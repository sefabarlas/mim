import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/haber.dart';

/// Ortak işin karşı tarafın bildiği hâli. Hepsi yalnız işlem içinden
/// çağrılır.
extension GonderilenHal on Veritabani {
  /// [gorev]in karşıdaki hâli [bilinen]dir; hiç gitmediyse boştur. Daha
  /// gönderilmemiş bir değişiklik varsa ilk saklanan kalır.
  Future<void> haliSakla(String gorev, IsHali? bilinen) =>
      into(gonderilenHaller).insert(
        GonderilenHalKaydi(
          gorev: gorev,
          yapacak: bilinen?.yapacak,
          zaman: bilinen?.zaman,
          durum: bilinen?.durum,
        ),
        mode: InsertMode.insertOrIgnore,
      );
}

/// Kaydın haber çıkarabilen yanı.
extension KayitHali on GorevKaydi {
  /// Şimdiki hâli.
  IsHali get hal => (
    yapacak: yapacak,
    zaman: isZamani(tarih?.iso, saat?.metin),
    durum: silinme != null
        ? IsDurumu.silindi
        : tamamlanma != null
        ? IsDurumu.bitti
        : IsDurumu.acik,
  );
}

/// Saklanan hâl.
extension SaklananHal on GonderilenHalKaydi {
  /// Karşının bildiği; iş ona hiç gitmediyse `null`.
  IsHali? get hal =>
      durum == null ? null : (yapacak: yapacak, zaman: zaman, durum: durum!);
}
