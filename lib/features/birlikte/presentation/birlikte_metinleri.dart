import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';

/// Karşı tarafta görünen ad en çok bu kadar harftir.
const adEnCok = 40;

/// "Ayşe ile birlikte"; adı daha gelmediyse "Birlikte".
String birlikteAdi(String? ad) => ad == null ? 'Birlikte' : '$ad ile birlikte';

/// Listenin adının altında, kiminle ortak olduğu veya neyin beklediği. Ortaklık
/// yoksa `null`.
///
/// [kopuk], bu telefon sunucuya ulaşamıyorsa son ulaştığı andır.
String? ortakYazisi(
  BirlikteBilgisi b, {
  required DateTime an,
  DateTime? kopuk,
}) => switch (b) {
  Yalniz() => null,
  Acilamiyor() => 'Açılamadı',
  DavetBekliyor(:final bitis) =>
    an.isBefore(bitis) ? 'Davet bekliyor' : davetDoldu,
  Birlikte() when kopuk != null && an.difference(kopuk) > kopukSuresi =>
    'Değişiklikler gitmiyor',
  Birlikte(:final ad) => birlikteAdi(ad),
};

/// Sunucuya bu kadar ulaşılamayınca ortak listede söylenir.
const kopukSuresi = Duration(days: 1);

/// Davet süresi dolunca.
const davetDoldu = 'Davetin süresi doldu';

/// Ayarlar'daki Birlikte satırının değeri.
String? birlikteDegeri(BirlikteBilgisi b) => switch (b) {
  Yalniz() => null,
  DavetBekliyor() => 'Davet bekliyor',
  Birlikte(:final ad) => ad,
  Acilamiyor() => 'Açılamadı',
};

/// Davetle giden mesaj; kişi paylaşma penceresinde değiştirebilir.
String davetMesaji(Uri baglanti) =>
    'Mim’de bir listeyi birlikte kullanalım. Bağlantı 24 saat geçerli:\n'
    '$baglanti';

/// Birlikte işi neden olmadı; beklenmeyen hatada `null`.
String? birlikteSorunu(Object hata) => switch (hata) {
  Ulasilamadi(internetYok: true) => 'İnternet yok. Bağlanınca yeniden dene.',
  ZatenBirlikte() =>
    'Birlikte kullanım başka telefonunda başlamış. Birazdan burada da görünür.',
  Yok() => 'Birlikte kullanım bitmiş. Liste yalnız sende duruyor.',
  AcilamadiHatasi() =>
    'Görevlerini açan anahtar yok. Ayarlar, Hesap içinden bakabilirsin.',
  AlanDolu() => 'Hesabın doldu. Çöpü boşaltırsan yer açılır.',
  _ => switch (Hesap.sorunu(hata)) {
    // Yalnız hesap girişinde seçilen hizmetin adı geçer.
    final GirisSorunu s => girisSorunuMetni(s, Saglayici.google),
    null => null,
  },
};

/// "6 görevi": görev yoksa "görevleri".
String gorevleri(int sayi) => sayi == 0 ? 'görevleri' : '$sayi görevi';

/// "6 görev"; listede görev yoksa "Görev yok".
String gorevSayisi(int sayi) => sayi == 0 ? 'Görev yok' : '$sayi görev';

/// Ortaklıktan çıkan listenin ve görevlerinin nerede kalacağı.
String listeKalirMetni(int sayi) =>
    'Liste${sayi == 0 ? '' : ' ve içindeki $sayi görev'} iki telefonda da '
    'kişisel olarak kalır. Sonraki değişiklikler gidip gelmez.';

/// Birlikte kullanma bitince [liste] ortak listeye ne olacağı.
String birakmaMetni(int liste) =>
    '${liste == 0 ? 'Hiçbir' : '$liste ortak liste iki telefonda da kişisel '
              'olarak kalır, hiçbir'} görev silinmez. Sonraki değişiklikler '
    'gidip gelmez.';

/// Katılan olduğunda Bugün'deki kartın metni; [listeler] ortak listelerin
/// adlarıdır.
String katildiMetni(List<String> listeler) =>
    '${switch (listeler) {
      [] => 'Artık birlikte kullanıyorsunuz.',
      [final ad] => '“$ad” listesini birlikte kullanıyorsunuz.',
      _ => '${listeler.length} listeyi birlikte kullanıyorsunuz.',
    }} Beklediğin kişi değilse hemen bırakabilirsin.';

/// Ad alanının altında: "Ayşe seni bu adla görür."
String adAciklamasi(String? kisi) =>
    '${kisi ?? 'Birlikte kullandığın kişi'} seni bu adla görür.';

/// Listeyi birlikte kullanmak isteyenin giriş ekranı.
const birlikteGirisBasligi = 'Birlikte kullanmak için gir';

const _girisNeden =
    'Ortak liste iki telefon arasında hesapla gidip gelir. Girince öbür '
    'görevlerin de şifreli olarak hesabınla eşitlenir.';
const _yalnizSen = 'Onları yalnız sen görürsün, Mim’in sunucusu da okuyamaz.';

/// [birlikteGirisBasligi]nın altı.
const List<String> birlikteGirisMetinleri = [_girisNeden, _yalnizSen];

/// Davet bağlantısına dokunup hesabı olmayanın giriş ekranı.
const katilGirisBasligi = 'Bir listeye davet edildin';

const _katilNeden =
    'Birlikte kullanmak için gir. Girince seni kimin davet ettiğini ve '
    'listenin adını görürsün.';
const _kendiGorevlerin =
    'Kendi görevlerin de şifreli olarak hesabınla eşitlenir. Onları yalnız '
    'sen görürsün.';

/// [katilGirisBasligi]nın altı.
const List<String> katilGirisMetinleri = [_katilNeden, _kendiGorevlerin];

/// Davet edilenin [sayi] açık işli listede neyi göreceği.
String neyiGorur(int sayi) =>
    'Davet ettiğin kişi bu listedeki ${gorevleri(sayi)} görür, değiştirir ve '
    'bitirir. Yeni görev de ekler.';

/// Davet edilene neyin gitmeyeceği.
const neGitmez =
    'Öbür listelerin yalnız sende kalır. Tamamlananlar ve çöptekiler de '
    'gitmez.';

/// Katılanın neyi göreceği.
const neyiPaylasir =
    'Bu listedeki görevleri ikiniz de görür, değiştirir ve bitirirsiniz. Öbür '
    'görevlerin yalnız sende kalır.';

/// Ortak olan ikinci listeden ne gideceği.
String ortakOlurMetni(int sayi, String? kisi) =>
    'Bu listedeki ${sayi == 0 ? 'görevler' : '$sayi görev'} '
    '${kisi == null ? '' : '$kisi ile '}ortak olur. Tamamlananlar ve '
    'çöptekiler gitmez.';
