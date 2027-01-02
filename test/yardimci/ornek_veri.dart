import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Her tablonun her sütununu en az bir kez, varsayılandan farklı bir değerle
/// dolduran veri: 6 görevin 4'ü açık, biri bitmiş, biri çöpte. "Ev" ortaktır;
/// orada eskiden bitmiş iş kişiseldir.
Future<void> ornekVeriYaz(Veritabani vt) => vt.transaction(() async {
  const pazartesi = Gun(2026, 12, 28);
  const dokuz = GunSaati(9, 0);
  final bitis = DateTime.utc(2026, 12, 23, 17, 20, 5, 123, 456);

  for (final l in const [
    ListeKaydi(kimlik: 'l-ev', ad: 'Ev', renk: 'cam', sira: 1, ortak: true),
    ListeKaydi(kimlik: 'l-is', ad: 'İş', renk: 'gok', sira: 2, ortak: false),
  ]) {
    await vt.into(vt.listeler).insert(l);
  }
  for (final e in const [
    EtiketKaydi(kimlik: 'e-fatura', ad: 'fatura', renk: 'bal'),
    EtiketKaydi(kimlik: 'e-ısı', ad: 'ısınma', renk: 'gri'),
  ]) {
    await vt.into(vt.etiketler).insert(e);
  }
  for (final g in [
    GorevKaydi(
      kimlik: 'g-plan',
      ad: 'Haftalık “plan”ı yap',
      notMetni: 'Birinci satır\nikinci satır: 50% \\ "tırnak" 🌙',
      // Bu sefer salı 11:30'a ertelendi; serinin günü ve saati ayrı durur.
      tarih: const Gun(2026, 12, 29),
      saat: const GunSaati(11, 30),
      oncelik: Oncelik.yuksek,
      sira: 1,
      tekrar: HaftalikTekrar(const [1, 3], 2),
      seri: 's-plan',
      seriTarih: pazartesi,
      seriSaat: dokuz,
      liste: 'l-is',
      ortak: false,
    ),
    const GorevKaydi(
      kimlik: 'g-cicek',
      ad: 'Çiçekleri sula',
      tarih: Gun(2026, 12, 25),
      oncelik: Oncelik.yok,
      sira: 2,
      tekrar: BitinceTekrar(TekrarBirimi.gun, 3),
      seri: 's-cicek',
      seriTarih: Gun(2026, 12, 25),
      ortak: false,
    ),
    GorevKaydi(
      kimlik: 'g-kira',
      ad: 'Kirayı yatır',
      tarih: const Gun(2026, 11, 30),
      oncelik: Oncelik.orta,
      sira: 3,
      tamamlanma: bitis,
      tekrar: const AylikTekrar.sonGun(),
      seri: 's-kira',
      seriTarih: const Gun(2026, 11, 30),
      liste: 'l-ev',
      ortak: false,
    ),
    const GorevKaydi(
      kimlik: 'g-kira-2',
      ad: 'Kirayı yatır',
      tarih: Gun(2026, 12, 31),
      oncelik: Oncelik.orta,
      sira: 3,
      tekrar: AylikTekrar.sonGun(),
      seri: 's-kira',
      seriTarih: Gun(2026, 12, 31),
      liste: 'l-ev',
      ortak: true,
      yapacak: Yapacak(
        'a0000000-0000-4000-8000-000000000002',
        YapacakHali.verildi,
      ),
    ),
    GorevKaydi(
      kimlik: 'g-modem',
      ad: 'Eski modemi iade et',
      oncelik: Oncelik.dusuk,
      sira: 4,
      silinme: DateTime.utc(2026, 12, 22, 6),
      ortak: false,
    ),
    const GorevKaydi(
      kimlik: 'g-kitap',
      ad: 'Kitap siparişi ver',
      oncelik: Oncelik.yok,
      sira: 5,
      ortak: false,
    ),
  ]) {
    await vt.into(vt.gorevler).insert(g);
  }
  for (final a in [
    const AltGorevKaydi(
      kimlik: 'a-1',
      gorev: 'g-plan',
      ad: 'Takvime bak',
      sira: 1,
    ),
    AltGorevKaydi(
      kimlik: 'a-2',
      gorev: 'g-plan',
      ad: 'Üç iş seç',
      sira: 2,
      tamamlanma: DateTime.utc(2026, 12, 24, 5),
    ),
    // Ana görevle aynı anda bitti; yeniden açılınca birlikte açılır.
    AltGorevKaydi(
      kimlik: 'a-3',
      gorev: 'g-kira',
      ad: 'Dekontu sakla',
      sira: 1,
      tamamlanma: bitis,
    ),
  ]) {
    await vt.into(vt.altGorevler).insert(a);
  }
  for (final b in const [
    GorevEtiketKaydi(gorev: 'g-kira', etiket: 'e-fatura', sira: 0),
    GorevEtiketKaydi(gorev: 'g-kira', etiket: 'e-ısı', sira: 1),
    GorevEtiketKaydi(gorev: 'g-kira-2', etiket: 'e-fatura', sira: 0),
  ]) {
    await vt.into(vt.gorevEtiketleri).insert(b);
  }

  final ayarlar = AyarDeposu(vt);
  await ayarlar.yaz(Ayar.adiGizle, acik: true);
  await ayarlar.yaz(Ayar.aksamSorusu, acik: false);
  await ayarlar.saatYaz(SaatAyari.sabahOzeti, const GunSaati(7, 45));
  await ayarlar.saatYaz(SaatAyari.aksam, const GunSaati(18, 0));
  await ayarlar.haftalikYaz(DateTime.friday, const GunSaati(20, 0));
  await ayarlar.temaYaz(TemaSecimi.koyu);
});

/// Yalnız bu telefonda anlamı olan satırlar: izin adımları, kurulu hatırlatma
/// ve değişiklik kaydı. Yedeğe girmez.
Future<void> telefonaOzelYaz(Veritabani vt, {required String gorev}) async {
  final ayarlar = AyarDeposu(vt);
  for (final a in Ayar.values) {
    if (!a.yedeklenir) await ayarlar.yaz(a, acik: !a.varsayilan);
  }
  await vt
      .into(vt.hatirlatmalar)
      .insert(
        HatirlatmaKaydi(
          bildirim: 101,
          gorev: gorev,
          gorevAni: DateTime.utc(2026, 12, 29, 8, 30),
          sira: 0,
        ),
      );
  await vt
      .into(vt.degisiklikler)
      .insertOnConflictUpdate(
        DegisikliklerCompanion.insert(
          tur: 'gorev',
          kayit: gorev,
          alan: 'ad',
          zaman: DateTime.utc(2026, 12, 24, 5).millisecondsSinceEpoch,
        ),
      );
}

/// Bütün tabloların bütün satırları; veriye dokunulmadığını göstermek için.
Future<Map<String, List<Object>>> butunSatirlar(Veritabani vt) async => {
  for (final t in vt.allTables)
    t.actualTableName: [
      for (final r
          in await vt
              .customSelect(
                'SELECT * FROM "${t.actualTableName}" ORDER BY rowid',
              )
              .get())
        '${r.data}',
    ],
};

/// Birlikte kullanılmayan telefona yüklenince [veri]: ortak liste ve işler
/// kişisel gelir.
YedekVerisi kisiselHali(YedekVerisi veri) => {
  for (final MapEntry(:key, :value) in veri.entries)
    key: [
      for (final s in value)
        {...s, if (s.containsKey('ortak')) 'ortak': 0}..remove('yapacak'),
    ],
};
