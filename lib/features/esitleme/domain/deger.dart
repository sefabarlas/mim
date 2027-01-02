import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Kaydın alanları ve JSON'a çevrilebilir değerleri. Bulunmayan alan
/// [varsayilan] değerindedir.
typedef Alanlar = Map<String, Object?>;

const _zamanSutunlari = [
  'tarih',
  'saat',
  'tekrar',
  'seri',
  'seri_tarih',
  'seri_saat',
];

/// Alanı gelmemiş kaydın değeri.
Object? varsayilan(String alan) => switch (alan) {
  'sira' => 0,
  'renk' => 'gri',
  'oncelik' => Oncelik.yok.name,
  'etiketler' => const <String>[],
  'zaman' => {for (final s in _zamanSutunlari) s: null},
  _ => null,
};

/// Kaydın yazılabilmesi için gelmesi gereken alanlar.
List<String> zorunluAlanlar(String tur) => switch (tur) {
  'alt_gorev' => const ['ad', 'gorev'],
  'ayar' => const [],
  'ek' => const ['kayit'],
  'tasindi' => const ['an'],
  'ortaklik' => const ['alan'],
  _ => const ['ad'],
};

/// Veritabanı satırından alanlar; etiketler ayrı tablodan gelir.
Alanlar satirdanAlanlar(
  Yer yer,
  String tur,
  Map<String, Object?> satir, [
  List<String> etiketler = const [],
]) => {
  for (final MapEntry(key: sutun, value: alan) in yer.alanlar(tur).entries)
    if (alan != 'zaman') alan: alan == 'etiketler' ? etiketler : satir[sutun],
  if (tur == 'gorev') 'zaman': {for (final s in _zamanSutunlari) s: satir[s]},
};

/// Alanların veritabanı sütunları; ayrı tablolarda duran etiketler ve `son`
/// hariç.
Map<String, Object?> alanlardanSutunlar(Yer yer, String tur, Alanlar alanlar) =>
    {
      for (final MapEntry(key: sutun, value: alan) in yer.alanlar(tur).entries)
        if (alan != 'etiketler' && alan != 'son')
          sutun: alan == 'zaman'
              ? (alanDegeri(alanlar, alan)! as Map)[sutun]
              : alanDegeri(alanlar, alan),
    };

/// [alan]ın değeri; gelmediyse varsayılanı.
Object? alanDegeri(Alanlar alanlar, String alan) =>
    alanlar.containsKey(alan) ? alanlar[alan] : varsayilan(alan);

/// Açılan [deger] bu sürümün yazabileceği bir şey mi. Yeni bir Mim'in
/// bilinmeyen önceliği veritabanına girerse ekranlar okuyamaz.
bool degerGecerli(String alan, Object? deger) => switch (alan) {
  'ad' => deger is String && deger.trim().isNotEmpty,
  'renk' || 'gorev' => deger is String,
  'not' || 'liste' => deger is String?,
  'sira' || 'an' => deger is int,
  'kayit' => deger is String && kimlikGecerli(deger),
  'alan' => deger is String && kimlikGecerli(deger),
  'uye' => deger == null || deger is String && kimlikGecerli(deger),
  'anahtar' => deger is String?,
  'davet' => deger == null || deger is Map && _davetGecerli(deger),
  'durum' => deger == null || deger == 'birakiyor',
  'haber' => deger == null || deger == 'katildi' || deger == 'bitti',
  'son' => deger == null || deger == 'kisisel' || deger == 'listesiz',
  'yapacak' => deger == null || deger is String && Yapacak.gecerli(deger),
  'oncelik' => Oncelik.values.any((o) => o.name == deger),
  'etiketler' =>
    deger is List &&
        deger.every((e) => e is String) &&
        deger.toSet().length == deger.length,
  'tamamlanma' || 'silinme' => deger == null || _anMi(deger),
  'zaman' => deger is Map<String, Object?> && _zamanGecerli(deger),
  'tercihler' =>
    deger is Map<String, Object?> && deger.values.every((d) => d is String),
  _ => false,
};

bool _davetGecerli(Map<Object?, Object?> d) => switch (d) {
  {'no': final String no, 'gizli': String(), 'bitis': final String bitis} =>
    kimlikGecerli(no) && _anMi(bitis),
  _ => false,
};

bool _anMi(Object deger) =>
    deger is String && deger.endsWith('Z') && DateTime.tryParse(deger) != null;

bool _zamanGecerli(Map<String, Object?> z) {
  final seri = z['seri'];
  return _bosVeya(z['tarih'], _gunMu) &&
      _bosVeya(z['saat'], _saatMi) &&
      _bosVeya(z['tekrar'], _tekrarMi) &&
      seri is String? &&
      _bosVeya(z['seri_tarih'], _gunMu) &&
      _bosVeya(z['seri_saat'], _saatMi) &&
      (z['saat'] == null || z['tarih'] != null) &&
      (seri == null) == (z['tekrar'] == null) &&
      (seri == null) == (z['seri_tarih'] == null) &&
      (seri != null || z['seri_saat'] == null);
}

bool _bosVeya(Object? deger, bool Function(String) gecerli) =>
    deger == null || deger is String && gecerli(deger);

bool _saatMi(String s) => GunSaati.dene(s) != null;
bool _gunMu(String s) => _olur(() => Gun.coz(s).iso == s);
bool _tekrarMi(String s) => _olur(() {
  final t = Tekrar.coz(s);
  return t.kod == s && t.aralik <= Tekrar.enCokAralik;
});

bool _olur(bool Function() dene) {
  try {
    return dene();
  } on Object {
    return false;
  }
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

/// [kimlik] sunucuya gidebilir mi.
bool kimlikGecerli(String kimlik) => _uuid.hasMatch(kimlik);

/// [kimlik] başka bir kayıttan hesaplanmış mı: iki telefon birbirinden
/// habersiz aynı kaydı açabilir.
bool hesaplanmisKimlik(String kimlik) =>
    kimlikGecerli(kimlik) && kimlik[14] == '5';

/// UUID v7'nin içindeki oluşma anı, UTC milisaniye. Hesaplanmış kimliklerde
/// an yoktur; en küçük zaman döner ki başka hiçbir değeri ezmesin.
int olusmaAni(String kimlik) => kimlikGecerli(kimlik) && kimlik[14] == '7'
    ? int.parse(kimlik.substring(0, 8) + kimlik.substring(9, 13), radix: 16)
    : 1;
