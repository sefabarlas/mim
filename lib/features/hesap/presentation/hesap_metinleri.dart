import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Ayarlar'daki Hesap satırının değeri.
String hesapDegeri(HesapBilgisi b) => switch (b) {
  Girilmemis() => 'Giriş yap',
  Girilmis(:final hal) => switch (hal) {
    Cikarildi() => 'Çıkış yapıldı',
    Acilamadi() => 'Açılamadı',
    SurumEski() => 'Güncelle',
    Doldu() => 'Doldu',
    Geliyor() || Gidiyor() => 'Eşitleniyor',
    Esitlendi() => 'Eşitlendi',
    Bekliyor(sayi: 0) => 'Bekliyor',
    Bekliyor(:final sayi) => '${_binlik(sayi)} bekliyor',
  },
};

/// Hesap ekranının üstünde yazan durum.
({String baslik, String metin}) esitlemeDurumu(
  EsitlemeHali hal, {
  required Gun bugun,
}) => switch (hal) {
  Cikarildi() => (
    baslik: 'Çıkış yapıldı',
    metin:
        'Bu telefon hesaptan çıkarıldı. Görevlerin burada duruyor, '
        'eşitlenmiyor.',
  ),
  Acilamadi() => (
    baslik: 'Görevlerin açılamadı',
    metin:
        'Anahtar hesabında bulunamadı. Eski telefonun duruyorsa orada '
        'Mim’i bir kez aç, anahtar geri gelir.',
  ),
  SurumEski() => (
    baslik: 'Mim’i güncelle',
    metin: 'Bu sürüm artık eşitlenmiyor. Görevlerin bu telefonda duruyor.',
  ),
  Doldu() => (
    baslik: 'Hesabın doldu',
    metin: 'Yeni değişiklikler gitmiyor. Çöpü boşaltırsan yer açılır.',
  ),
  Geliyor() => (baslik: geliyorBasligi, metin: geliyorMetni),
  Gidiyor(:final giden, :final toplam) => (
    baslik: 'Görevlerin gönderiliyor',
    metin: '${_binlik(toplam)} görevden ${kaci(giden)} gönderildi',
  ),
  Esitlendi(:final an) => (
    baslik: 'Eşitlendi',
    metin: cipZamani(Gun.an(an.toLocal()), _saat(an), bugun: bugun),
  ),
  // Yeni giren telefon daha hiçbir şey alamadı.
  Bekliyor(sayi: 0, :final internetYok) => (
    baslik: 'Görevlerin bekleniyor',
    metin: '${_gelince(internetYok)} gelir',
  ),
  Bekliyor(:final sayi, :final internetYok) => (
    baslik: '${_binlik(sayi)} değişiklik bekliyor',
    metin: '${_gelince(internetYok)} gönderilir',
  ),
};

/// Hesaptaki görevler ilk kez gelirken; Bugün'de de yazar.
const geliyorBasligi = 'Görevlerin geliyor';

/// [geliyorBasligi]nin altındaki cümle.
const geliyorMetni = 'Beklerken yeni görev yazabilirsin.';

String _gelince(bool internetYok) =>
    internetYok ? 'İnternet gelince' : 'Sunucuya ulaşılınca';

GunSaati _saat(DateTime an) {
  final yerel = an.toLocal();
  return GunSaati(yerel.hour, yerel.minute);
}

/// Girişin neden başlamadığı ve ne yapılacağı.
String girisSorunuMetni(
  GirisSorunu neden,
  Saglayici saglayici,
) => switch (neden) {
  GirisSorunu.baglanamadi =>
    'Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.',
  GirisSorunu.saglayici =>
    '${saglayici == Saglayici.apple ? 'Apple’a' : 'Google’a'} ulaşılamadı. '
        'Biraz sonra yeniden dene.',
  GirisSorunu.kayitKapali => 'Mim şu an yeni hesap açmıyor.',
  GirisSorunu.izinYok =>
    'Drive izni verilmedi. Görevlerini açan anahtar orada durur; o olmadan '
        'yeni telefonda görevlerin gelmez.',
  GirisSorunu.icloudKapali =>
    'iCloud kapalı. Görevlerini açan anahtar orada durur. Telefonun '
        'ayarlarından açıp yeniden dene.',
  GirisSorunu.yerDolu =>
    '${saglayici == Saglayici.apple ? 'iCloud’da' : 'Google hesabında'} yer '
        'kalmadı. Görevlerini açan anahtar orada durur; biraz yer açıp '
        'yeniden dene.',
  GirisSorunu.kullaniliyor => 'Bu Google hesabı başka bir Mim hesabında.',
  GirisSorunu.guncelle =>
    'Bu sürümle artık girilmiyor. Mim’i güncelleyip yeniden dene.',
  GirisSorunu.telefon => 'Telefonun giriş bilgisine ulaşılamadı. Yeniden dene.',
};

/// Telefondaki [gorev] iş hesaptakilerle birleşmeden önce.
String birlesmeMetni(int gorev) =>
    'Bu telefondaki ${_binlik(gorev)} görev hesabındakilerle birleşecek. '
    'Hiçbiri silinmez, aynı adlı listeler tek liste olur.';

/// "3 değişiklik henüz gönderilmedi".
String gonderilmediMetni(int bekleyen) =>
    '${_binlik(bekleyen)} değişiklik henüz gönderilmedi';

/// Telefonun adı; daha gelmediyse türü.
String telefonAdiMetni(TelefonBilgisi t) =>
    t.ad ??
    switch (t.platform) {
      'ios' => 'iPhone',
      'android' => 'Android telefon',
      _ => 'Telefon',
    };

/// Telefon adının altındaki bilgi: "Son eşitleme dün 21:40".
String telefonAltMetni(TelefonBilgisi t, {required Gun bugun}) {
  if (t.bu) return 'Bu telefon';
  final son = t.sonEsitleme;
  if (son == null) return 'Son eşitleme bilinmiyor';
  final g = Gun.an(son.toLocal());
  final gun = switch (g) {
    _ when g == bugun => 'bugün',
    _ when g == bugun.ekle(-1) => 'dün',
    _ => ayliGun(g, bugun: bugun),
  };
  return 'Son eşitleme $gun ${_saat(son).metin}';
}

/// Sayının belirtme hâli, okunuşuna göre: "120’si", "1.000’i".
String kaci(int sayi) {
  final ek = switch (sayi) {
    0 => 'ı',
    _ when sayi % 10 != 0 => const [
      'i',
      'si',
      'ü',
      'ü',
      'i',
      'sı',
      'si',
      'i',
      'u',
    ][sayi % 10 - 1],
    // On, yirmi, otuz, kırk, elli, altmış, yetmiş, seksen, doksan.
    _ when sayi % 100 != 0 => const [
      'u',
      'si',
      'u',
      'ı',
      'si',
      'ı',
      'i',
      'i',
      'ı',
    ][sayi % 100 ~/ 10 - 1],
    _ when sayi % 1000 != 0 => 'ü',
    _ when sayi % 1000000 != 0 => 'i',
    _ => 'u',
  };
  return '${_binlik(sayi)}’$ek';
}

/// "1.200".
String _binlik(int sayi) =>
    '$sayi'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
