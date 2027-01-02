import 'package:mim/features/hatirlatma/domain/bildirim.dart';

/// Telefonun bildirimleri. Uygulama bildirim paketini yalnız buradan kullanır;
/// testler sahtesini verir.
abstract interface class Bildirimler {
  /// Görev hatırlatmalarına ayrılan yer. Bunun dışında en çok 10 bildirim
  /// kurulur: 7 sabah özeti, akşam sorusu, haftalık bakış ve "Mim’i bir kez
  /// aç".
  int get kapasite;

  /// Bildirimleri hazırlar; uygulama açıkken dokunulan bildirim [onDokun] ile
  /// gelir.
  Future<void> baslat({void Function(BildirimYaniti)? onDokun});

  /// Uygulamayı açan bildirim; yoksa `null`.
  Future<BildirimYaniti?> acilis();

  /// Bildirim gösterilebiliyor mu.
  Future<bool> izinVar();

  /// Tam dakikasında kurulabiliyor mu.
  Future<bool> kesinOlur();

  /// Kurulu bildirimler: numara ve imza.
  Future<Map<int, String>> bekleyenler();

  /// Ekranda duran bildirimler: numara ve imza. Android imzayı geri vermez.
  Future<Map<int, String>> gorunenler();

  /// Ekranda duran haberler: numara ve haberin sırası.
  Future<Map<int, int>> haberler();

  /// Haberi hemen gösterir; aynı numaralı varsa yerine geçer.
  Future<void> goster(Bildirim b);

  /// Bildirimi kurar; aynı numaralı varsa yerine geçer.
  Future<void> kur(Bildirim b);

  /// Kurulu veya ekranda olan bildirimi kaldırır.
  Future<void> kaldir(int no);

  /// Kurulu bildirimleri telefona yeniden verir. Android, uygulama durmaya
  /// zorlanınca ve telefon kapanınca alarmları siler.
  Future<void> tazele();
}
