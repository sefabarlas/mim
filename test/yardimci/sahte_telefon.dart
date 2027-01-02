import 'dart:convert';

import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/data/telefon_izinleri.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/shared/paylasim.dart';

import 'sahte_ses.dart';
import 'sahte_yedek.dart';

/// Bellekteki telefon: kurulan bildirimler ve izinler.
class SahteTelefon implements Bildirimler, TelefonIzinleri {
  /// [ayarlar] verilmezse her izin açık bir Xiaomi'dir.
  new({Map<Izin, bool>? ayarlar, this.kapasite = 390, SahteYedekKlasoru? yedek})
    : ayarlar = ayarlar ?? {for (final i in Izin.values) i: true},
      yedek = yedek ?? SahteYedekKlasoru();

  /// Paylaşma penceresi.
  final paylasim = SahtePaylasim();

  final Map<Izin, bool> ayarlar;

  @override
  final int kapasite;

  /// Widget, kutucuk ve kısayollar.
  final hizli = SahteHizliErisim();

  /// Yedek klasörü ve seçiciler.
  final SahteYedekKlasoru yedek;

  /// Mikrofon; istenmedikçe telefonda Türkçe tanıma yoktur.
  final ses = SahteSes(SesDurumu.yok);

  /// Kurulu bildirimler.
  final kurulu = <int, Bildirim>{};

  /// Ekranda duranlar.
  final ekranda = <int>{};

  /// Ekrana gelenlerin imzaları; iPhone'daki gibi geri okunur.
  final _imzalar = <int, String>{};

  /// Yapılanlar, sırasıyla: "kur Ayşe’yi ara 15:00", "kaldır 17".
  final islemler = <String>[];

  /// Bir bildirim kurulmadan hemen önce bir kez çalışır.
  Future<void> Function()? kurulurken;

  /// Bu numaralar kurulurken hata verir.
  final bozuk = <int>{};

  /// Verilirse kurulu bildirim sayısı hiçbir anda bunu geçmez.
  int? enCok;

  /// Açılan izinler.
  final acilan = <Izin>[];

  /// Uygulamayı açan bildirim.
  BildirimYaniti? acan;

  /// Rahatsız Etmeyin izni istenince verilsin mi.
  bool odakIzni = true;

  /// Kanala uygulanan son Rahatsız Etmeyin ayarı.
  bool? odakta;

  void Function(BildirimYaniti)? _onDokun;

  /// Bildirime dokunur.
  void dokun(BildirimYaniti y) => _onDokun!(y);

  /// Anı gelenleri ekrana taşır; yinelenen sıradaki anına kurulu kalır.
  void gelsin(DateTime an) {
    for (final b in [...kurulu.values]) {
      if (b.an.isAfter(an)) continue;
      kurulu.remove(b.no);
      ekranda.add(b.no);
      _imzalar[b.no] = b.imza;
      final aralik = switch (b.tekrar) {
        BildirimTekrari.gunluk => const Duration(days: 1),
        BildirimTekrari.haftalik => const Duration(days: 7),
        null => null,
      };
      if (aralik == null) continue;
      var sonraki = b.an;
      while (!sonraki.isAfter(an)) {
        sonraki = sonraki.add(aralik);
      }
      kurulu[b.no] = Bildirim(
        no: b.no,
        tur: b.tur,
        baslik: b.baslik,
        govde: b.govde,
        an: sonraki,
        kesin: b.kesin,
        tekrar: b.tekrar,
      );
    }
  }

  /// Kurulu bildirimler: "Ayşe’yi ara 15:00".
  List<String> get liste =>
      (kurulu.values.toList()..sort((a, b) => a.an.compareTo(b.an)))
          .map(_yaz)
          .toList();

  static String _yaz(Bildirim b) =>
      '${b.baslik} ${'${b.an.hour}'.padLeft(2, '0')}:'
      '${'${b.an.minute}'.padLeft(2, '0')}';

  @override
  Future<void> baslat({void Function(BildirimYaniti)? onDokun}) async =>
      _onDokun = onDokun;

  @override
  Future<BildirimYaniti?> acilis() async => acan;

  @override
  Future<bool> izinVar() async => ayarlar[Izin.bildirim]!;

  @override
  Future<bool> kesinOlur() async => ayarlar[Izin.alarm] ?? true;

  @override
  Future<Map<int, String>> bekleyenler() async => {
    for (final b in kurulu.values) b.no: b.imza,
  };

  @override
  Future<Map<int, String>> gorunenler() async => {
    for (final no in ekranda) no: _imzalar[no] ?? '',
  };

  /// Haber gösterilemesin.
  bool haberBozuk = false;

  /// Gösterilen haberler; kaldırılan çıkar.
  final gosterilen = <int, Bildirim>{};

  @override
  Future<Map<int, int>> haberler() async => {
    for (final b in gosterilen.values) b.no: b.sira!,
  };

  @override
  Future<void> goster(Bildirim b) async {
    if (haberBozuk) throw StateError('olmadı: ${b.govde}');
    islemler.add('göster ${b.baslik}');
    gosterilen[b.no] = b;
    ekranda.add(b.no);
    _imzalar[b.no] = b.imza;
  }

  @override
  Future<void> kur(Bildirim b) async {
    if (kurulurken case final yap?) {
      kurulurken = null;
      await yap();
    }
    if (bozuk.contains(b.no)) throw StateError('olmadı: ${b.baslik}');
    islemler.add('kur ${_yaz(b)}');
    kurulu[b.no] = b;
    if (enCok case final n? when kurulu.length > n) {
      throw StateError('$n aşıldı: ${kurulu.length}');
    }
  }

  @override
  Future<void> kaldir(int no) async {
    islemler.add('kaldır $no');
    kurulu.remove(no);
    gosterilen.remove(no);
    ekranda.remove(no);
  }

  @override
  Future<void> tazele() async => islemler.add('tazele');

  @override
  Future<Izinler> oku() async => Izinler({...ayarlar});

  @override
  Future<void> ac(Izin izin) async => acilan.add(izin);

  @override
  Future<bool> odagiAc() async => odakIzni;

  @override
  Future<void> odagiUygula({required bool acik}) async => odakta = acik;
}

/// Bellekteki widget ve kısayollar.
class SahteHizliErisim implements HizliErisim {
  /// Yazılan özetler, sırasıyla.
  final ozetler = <String>[];

  /// Özet yazılamasın.
  bool bozuk = false;

  /// Ana ekranda Mim widget'ı var mı.
  bool widget = false;

  /// Telefon widget ekleme penceresini açabiliyor mu.
  bool eklenir = true;

  /// Pencere kaç kez istendi.
  int eklemeIstegi = 0;

  /// Uygulama açılırken bekleyen istek.
  String? bekleyen;

  void Function()? _geldi;

  /// Widget'a veya kısayola uygulama açıkken dokunur.
  void iste(String istek) {
    bekleyen = istek;
    _geldi!();
  }

  /// Son özetteki ilk karenin iş adları.
  List<String> get adlar {
    final ozet = jsonDecode(ozetler.last) as Map<String, dynamic>;
    final kare = (ozet['kareler'] as List).first as Map<String, dynamic>;
    return [
      for (final i in kare['isler'] as List)
        (i as Map<String, dynamic>)['ad'] as String,
    ];
  }

  @override
  Future<void> ozetYaz(String ozet) async {
    if (bozuk) throw StateError('yazılamadı');
    ozetler.add(ozet);
  }

  /// Kapalıyken yapılan iş kaç kez gönderilmek istendi.
  int gonderme = 0;

  /// Gönderme isteği yazılamasın.
  bool gondermeBozuk = false;

  @override
  Future<void> gonderIste() async {
    if (gondermeBozuk) throw StateError('istenemedi');
    gonderme++;
  }

  @override
  void dinle(void Function() geldi) => _geldi = geldi;

  @override
  Future<bool> widgetVar() async => widget;

  @override
  Future<bool> widgetEkle() async {
    eklemeIstegi++;
    return eklenir;
  }

  @override
  Future<String?> istekAl() async {
    final istek = bekleyen;
    bekleyen = null;
    return istek;
  }
}

/// Bellekteki paylaşma penceresi.
class SahtePaylasim implements Paylasim {
  /// Pencerenin açıldığı metinler, sırasıyla.
  final metinler = <String>[];

  /// Pencere açılamasın.
  bool bozuk = false;

  @override
  Future<void> ac(String metin) async {
    if (bozuk) throw StateError(metin);
    metinler.add(metin);
  }
}
