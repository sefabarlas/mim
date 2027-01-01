import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
import 'package:mim/shared/zaman/gun.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  final an = DateTime(2026, 12, 24, 14, 20);

  HesapBilgisi girilmis(EsitlemeHali hal) => Girilmis(
    hal: hal,
    bekleyen: 0,
    girisler: const {Saglayici.google},
    telefonlar: const [],
  );

  test('Ayarlar’daki satır hesabın hâlini bir iki sözcükle söyler', () {
    for (final (bilgi, deger) in [
      (const Girilmemis(), 'Giriş yap'),
      (girilmis(const Geliyor()), 'Eşitleniyor'),
      (girilmis(const Gidiyor(120, 340)), 'Eşitleniyor'),
      (girilmis(const Acilamadi()), 'Açılamadı'),
      (girilmis(const Cikarildi()), 'Çıkış yapıldı'),
      (girilmis(const SurumEski()), 'Güncelle'),
      (girilmis(const Doldu()), 'Doldu'),
      (girilmis(Esitlendi(an)), 'Eşitlendi'),
      (girilmis(const Bekliyor(3, internetYok: true)), '3 bekliyor'),
      (girilmis(const Bekliyor(1200, internetYok: false)), '1.200 bekliyor'),
      // Yeni giren telefon daha hiçbir şey alamadı.
      (girilmis(const Bekliyor(0, internetYok: true)), 'Bekliyor'),
    ]) {
      expect(hesapDegeri(bilgi), deger);
    }
  });

  test('sayıya gelen ek okunuşuna uyar', () {
    for (final (sayi, metin) in [
      (0, '0’ı'),
      (1, '1’i'),
      (2, '2’si'),
      (3, '3’ü'),
      (4, '4’ü'),
      (5, '5’i'),
      (6, '6’sı'),
      (7, '7’si'),
      (8, '8’i'),
      (9, '9’u'),
      (10, '10’u'),
      (20, '20’si'),
      (30, '30’u'),
      (40, '40’ı'),
      (50, '50’si'),
      (60, '60’ı'),
      (70, '70’i'),
      (80, '80’i'),
      (90, '90’ı'),
      (100, '100’ü'),
      (120, '120’si'),
      (1000, '1.000’i'),
      (1106, '1.106’sı'),
      (10000, '10.000’i'),
      (12300, '12.300’ü'),
      (1000000, '1.000.000’u'),
    ]) {
      expect(kaci(sayi), metin);
    }
  });

  test('Hesap ekranının durumu', () {
    for (final (hal, baslik, metin) in [
      (Esitlendi(an), 'Eşitlendi', 'Bugün 14:20'),
      (Esitlendi(DateTime(2026, 12, 23, 21, 40)), 'Eşitlendi', 'Dün 21:40'),
      (
        const Gidiyor(120, 340),
        'Görevlerin gönderiliyor',
        '340 görevden 120’si gönderildi',
      ),
      (
        const Geliyor(),
        'Görevlerin geliyor',
        'Beklerken yeni görev yazabilirsin.',
      ),
      (
        const Bekliyor(3, internetYok: true),
        '3 değişiklik bekliyor',
        'İnternet gelince gönderilir',
      ),
      (
        const Bekliyor(3, internetYok: false),
        '3 değişiklik bekliyor',
        'Sunucuya ulaşılınca gönderilir',
      ),
      (
        const Bekliyor(0, internetYok: true),
        'Görevlerin bekleniyor',
        'İnternet gelince gelir',
      ),
      (
        const Bekliyor(0, internetYok: false),
        'Görevlerin bekleniyor',
        'Sunucuya ulaşılınca gelir',
      ),
      (
        const SurumEski(),
        'Mim’i güncelle',
        'Bu sürüm artık eşitlenmiyor. Görevlerin bu telefonda duruyor.',
      ),
      (
        const Doldu(),
        'Hesabın doldu',
        'Yeni değişiklikler gitmiyor. Çöpü boşaltırsan yer açılır.',
      ),
      (
        const Cikarildi(),
        'Çıkış yapıldı',
        'Bu telefon hesaptan çıkarıldı. Görevlerin burada duruyor, '
            'eşitlenmiyor.',
      ),
      (
        const Acilamadi(),
        'Görevlerin açılamadı',
        'Anahtar hesabında bulunamadı. Eski telefonun duruyorsa orada Mim’i '
            'bir kez aç, anahtar geri gelir.',
      ),
    ]) {
      final d = esitlemeDurumu(hal, bugun: bugun);
      expect((d.baslik, d.metin), (baslik, metin));
    }
  });

  test('sunucunun saati telefonun saatine çevrilir', () {
    final d = esitlemeDurumu(Esitlendi(an.toUtc()), bugun: bugun);
    expect(d.metin, 'Bugün 14:20');
  });

  test('giriş neden başlamadı', () {
    for (final (neden, saglayici, metin) in [
      (
        GirisSorunu.baglanamadi,
        Saglayici.google,
        'Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.',
      ),
      (
        GirisSorunu.saglayici,
        Saglayici.google,
        'Google’a ulaşılamadı. Biraz sonra yeniden dene.',
      ),
      (
        GirisSorunu.saglayici,
        Saglayici.apple,
        'Apple’a ulaşılamadı. Biraz sonra yeniden dene.',
      ),
      (
        GirisSorunu.kayitKapali,
        Saglayici.google,
        'Mim şu an yeni hesap açmıyor.',
      ),
      (
        GirisSorunu.izinYok,
        Saglayici.google,
        'Drive izni verilmedi. Görevlerini açan anahtar orada durur; o '
            'olmadan yeni telefonda görevlerin gelmez.',
      ),
      (
        GirisSorunu.icloudKapali,
        Saglayici.apple,
        'iCloud kapalı. Görevlerini açan anahtar orada durur. Telefonun '
            'ayarlarından açıp yeniden dene.',
      ),
      (
        GirisSorunu.yerDolu,
        Saglayici.google,
        'Google hesabında yer kalmadı. Görevlerini açan anahtar orada durur; '
            'biraz yer açıp yeniden dene.',
      ),
      (
        GirisSorunu.yerDolu,
        Saglayici.apple,
        'iCloud’da yer kalmadı. Görevlerini açan anahtar orada durur; biraz '
            'yer açıp yeniden dene.',
      ),
      (
        GirisSorunu.kullaniliyor,
        Saglayici.google,
        'Bu Google hesabı başka bir Mim hesabında.',
      ),
      (
        GirisSorunu.guncelle,
        Saglayici.google,
        'Bu sürümle artık girilmiyor. Mim’i güncelleyip yeniden dene.',
      ),
      (
        GirisSorunu.telefon,
        Saglayici.google,
        'Telefonun giriş bilgisine ulaşılamadı. Yeniden dene.',
      ),
    ]) {
      expect(girisSorunuMetni(neden, saglayici), metin);
    }
  });

  test('telefonun adı ve son eşitlemesi', () {
    TelefonBilgisi t({
      String? ad,
      String? platform,
      DateTime? son,
      bool bu = false,
    }) => (cihaz: 'c', ad: ad, platform: platform, sonEsitleme: son, bu: bu);

    expect(telefonAdiMetni(t(ad: 'Redmi Note 15')), 'Redmi Note 15');
    expect(telefonAdiMetni(t(platform: 'ios')), 'iPhone');
    expect(telefonAdiMetni(t(platform: 'android')), 'Android telefon');
    expect(telefonAdiMetni(t()), 'Telefon');

    String alt(TelefonBilgisi t) => telefonAltMetni(t, bugun: bugun);
    expect(alt(t(bu: true, son: an)), 'Bu telefon');
    expect(alt(t(son: an)), 'Son eşitleme bugün 14:20');
    expect(
      alt(t(son: DateTime(2026, 12, 23, 21, 40).toUtc())),
      'Son eşitleme dün 21:40',
    );
    expect(
      alt(t(son: DateTime(2026, 12, 3, 9, 5))),
      'Son eşitleme 3 Aralık 09:05',
    );
    expect(alt(t()), 'Son eşitleme bilinmiyor');
  });

  test('birleşme sorusu görev sayısını söyler', () {
    expect(
      birlesmeMetni(23),
      'Bu telefondaki 23 görev hesabındakilerle birleşecek. Hiçbiri '
      'silinmez, aynı adlı listeler tek liste olur.',
    );
  });
}
