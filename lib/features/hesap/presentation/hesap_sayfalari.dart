import 'package:material_ui/material_ui.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';

/// "iPhone hesaptan çıkarılsın mı?"
Widget telefonCikarOnayi(String ad) => OnaySayfasi(
  soru: '$ad hesaptan çıkarılsın mı?',
  metinler: const [
    TextSpan(
      text:
          'O telefonda eşitleme durur. Oradaki görevler silinmez, yeni '
          'yazdıkların gitmez.',
    ),
  ],
  eylem: 'Telefonu çıkar',
  tehlike: true,
);

/// "Hesap silinsin mi?" [birlikte], ortak liste kullanılıyorsa verilir.
Widget hesapSilOnayi({bool birlikte = false}) => OnaySayfasi(
  soru: 'Hesap silinsin mi?',
  metinler: [
    const TextSpan(
      text:
          'Sunucudaki kopya silinir ve telefonların artık eşitlenmez. Bu '
          'işlem geri alınamaz.',
    ),
    const TextSpan(text: 'Görevlerin telefonlarında kalır.'),
    if (birlikte)
      const TextSpan(
        text:
            'Birlikte kullanım da biter; ortak listeler iki telefonda kişisel '
            'olarak kalır.',
      ),
  ],
  eylem: 'Hesabı sil',
  tehlike: true,
);

/// "Hesaptaki görevler silinsin mi?"
Widget sifirlaOnayi() => const OnaySayfasi(
  soru: 'Hesaptaki görevler silinsin mi?',
  metinler: [
    TextSpan(
      text:
          'Açılamayan kopya sunucudan silinir, geri gelmez. Bu telefondaki '
          'görevler kalır.',
    ),
    TextSpan(
      text: 'Yedek dosyan varsa sonra Ayarlar, Yedek içinden yüklersin.',
    ),
  ],
  eylem: 'Sil ve sıfırdan başla',
  tehlike: true,
);

/// Çıkarken görevlere ne olacağı.
enum CikisSecimi {
  /// Bu telefonda dururlar.
  kalsin,

  /// Bu telefondan silinirler.
  sil,
}

/// Çıkış sorusu; [bekleyen] gönderilmemiş değişiklik varsa silmenin neyi
/// kaybettireceğini söyler. Seçimi döndürür.
Widget cikisSorusu(int bekleyen) => Builder(
  builder: (context) => SoruSayfasi(
    soru: bekleyen == 0
        ? 'Çıkınca görevler ne olsun?'
        : gonderilmediMetni(bekleyen),
    metinler: [
      TextSpan(
        text: bekleyen == 0
            ? 'Hesabında her durumda kalırlar, yeniden girince gelirler.'
            : 'Görevleri bu telefondan silersen bu değişiklikler kaybolur.',
      ),
    ],
    eylemler: [
      FilledButton(
        onPressed: () => Navigator.pop(context, CikisSecimi.kalsin),
        child: const Text('Bu telefonda kalsın'),
      ),
      TehlikeDugmesi(
        ad: bekleyen == 0 ? 'Bu telefondan sil' : 'Yine de sil',
        onBas: () => Navigator.pop(context, CikisSecimi.sil),
      ),
    ],
  ),
);
