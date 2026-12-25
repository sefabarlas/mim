@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/bilesenler/izin_adimi.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

void _hicbirSey() {}

/// Bileşenleri 390 genişlikte, solda açık sağda koyu temada çizer.
Future<void> _golden(
  String dosya,
  List<Widget> bilesenler, {
  double yazi = 1,
}) => goldenTest(
  dosya,
  fileName: dosya,
  constraints: const BoxConstraints(maxWidth: 780),
  builder: () => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final tema in [MimTema.acik(), MimTema.koyu()])
        Theme(
          data: tema,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(yazi)),
              child: Container(
                width: MimBoyut.ekranGenislik,
                color: context.mimRenkler.zemin,
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: bilesenler,
                ),
              ),
            ),
          ),
        ),
    ],
  ),
);

Widget _blok({
  required String ust,
  required String ad,
  String? alt,
  bool bekliyor = false,
}) => Padding(
  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
  child: SiradakiIs(
    ust: ust,
    ad: ad,
    alt: alt,
    bekliyor: bekliyor,
    onTamamla: () async {},
    onBirSaat: _hicbirSey,
    onYarin: _hicbirSey,
    onBas: _hicbirSey,
  ),
);

const _satirlar = [
  GorevSatiri(
    ad: 'Elektrik faturasını öde',
    zaman: 'Dün',
    geciken: true,
    etiketler: [(ad: 'fatura', renk: Renk.bal)],
    onHalka: _hicbirSey,
    onBas: _hicbirSey,
  ),
  GorevSatiri(
    ad: 'Market alışverişi',
    zaman: '18:30',
    durum: HalkaDurumu.bekliyor,
    tekrar: 'Her perşembe',
    oncelik: Oncelik.dusuk,
    altGorev: '2/5',
    liste: 'Ev',
    etiketler: [(ad: 'alışveriş', renk: Renk.cam)],
    onHalka: _hicbirSey,
    onBas: _hicbirSey,
  ),
  GorevSatiri(
    ad: 'Rapor gönder',
    zaman: 'Saatsiz',
    oncelik: Oncelik.yuksek,
    onHalka: _hicbirSey,
    onBas: _hicbirSey,
  ),
  GorevSatiri(
    ad: 'Kitap siparişi ver',
    zaman: '',
    durum: HalkaDurumu.tamam,
    onHalka: _hicbirSey,
    onBas: _hicbirSey,
  ),
  GorevSatiri(
    ad: 'Can’a doğum günü hediyesi seç ve kargoya ver',
    oncelik: Oncelik.orta,
    onHalka: _hicbirSey,
    onBas: _hicbirSey,
  ),
];

Future<void> main() async {
  await _golden('gorev_halkasi', const [
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GorevHalkasi(durum: HalkaDurumu.bos, onBas: _hicbirSey),
        GorevHalkasi(durum: HalkaDurumu.bekliyor, onBas: _hicbirSey),
        GorevHalkasi(durum: HalkaDurumu.tamam, onBas: _hicbirSey),
      ],
    ),
  ]);

  await _golden('gorev_satiri', _satirlar);
  await _golden('gorev_satiri_2x', _satirlar, yazi: 2);

  final bloklar = [
    _blok(ust: '15:00’te hatırlattı', ad: 'Ayşe’yi ara', bekliyor: true),
    _blok(
      ust: 'Dünden kaldı',
      ad: 'Elektrik faturasını öde',
      alt: 'Ev, fatura',
    ),
  ];
  await _golden('siradaki_is', bloklar);
  await _golden('siradaki_is_2x', bloklar, yazi: 2);

  for (final (ad, an) in [('oturma', 0.3), ('tamam', 1.0)]) {
    await _golden('siradaki_halka_$ad', [
      Builder(
        builder: (context) => ColoredBox(
          color: context.mimRenkler.zeminMarka,
          child: SiradakiHalka(
            hareket: AlwaysStoppedAnimation(an),
            bekliyor: true,
          ),
        ),
      ),
    ]);
  }

  // 390 genişlikte dört ikon da tam yarım piksele düşer; macOS ile Linux bunu
  // ayrı yöne yuvarlar. 388'de çeyrek piksele kayar, ikisi aynı çizer.
  await _golden('sekme_cubugu', const [
    Padding(
      padding: EdgeInsets.symmetric(horizontal: 1),
      child: SekmeCubugu(
        secili: 0,
        gelenSayisi: 4,
        onSec: _sec,
        onEkle: _hicbirSey,
      ),
    ),
    Padding(
      padding: EdgeInsets.symmetric(horizontal: 1),
      child: SekmeCubugu(secili: 1, onSec: _sec, onEkle: _hicbirSey),
    ),
  ]);

  await _golden('bolum_basligi', const [
    BolumBasligi(ad: 'Geciken', sayi: 2, geciken: true),
    BolumBasligi(ad: 'Yarın', sayi: 3),
  ]);

  await _golden('bos_durum', [
    BosDurum(
      baslik: 'Aklındakini buraya bırak',
      metin: 'Zamanını da yazarsan vakti gelince üç kez hatırlatır.',
      mim: true,
      eylem: FilledButton.icon(
        onPressed: _hicbirSey,
        icon: const Icon(LucideIcons.plus, size: 20),
        label: const Text('İlk görevi yaz'),
      ),
    ),
    const BosDurum(
      baslik: 'Bugünlük bu kadar',
      metin: 'Bugün 8 iş bitti. Yarın 2 iş var.',
      tamam: true,
    ),
  ]);

  final adimlar = [
    const IzinAdimi(
      no: 1,
      ad: 'Bildirim',
      neden: 'Hatırlatmayı gösterebilmek için.',
      dugme: 'İzin ver',
      onBas: _hicbirSey,
      acik: true,
    ),
    const IzinAdimi(
      no: 2,
      ad: 'Pil kısıtlaması',
      neden: 'Telefon arka planda durdurmasın diye “Kısıtlama yok” seç.',
      dugme: 'Aç',
      onBas: _hicbirSey,
    ),
  ];
  await _golden('izin_adimi', adimlar);
  await _golden('izin_adimi_2x', adimlar, yazi: 2);

  await _golden('ayar_satiri', [
    AyarGrubu(
      satirlar: [
        const OzellikSatiri(
          ikon: LucideIcons.bell,
          ad: 'Zaman',
          bosDeger: 'Yok',
          onBas: _hicbirSey,
        ),
        for (final acik in [false, true])
          AnahtarSatiri(
            ikon: LucideIcons.moon,
            ad: 'Rahatsız Etmeyin’de de göster',
            aciklama: 'İsteğe bağlı',
            acik: acik,
            onDegis: (_) {},
          ),
      ],
    ),
  ]);

  await _golden('uyari_seridi', const [
    UyariSeridi(
      ikon: LucideIcons.batteryWarning,
      baslik: 'Hatırlatmalar geç gelebilir',
      metin: 'Pil kısıtlaması açık. Telefon hatırlatmayı durdurabilir.',
      dugme: 'Ayarı düzelt',
      onBas: _hicbirSey,
    ),
    SizedBox(height: 12),
    UyariSeridi(
      baslik: '15:00’te hatırlattı',
      metin: 'Bir şey seçmezsen 15:10’da yeniden hatırlatır.',
    ),
  ]);

  await _golden('ekle_dugmesi', const [EkleDugmesi(onBas: _hicbirSey)]);

  await _golden('geri_al', const [
    Padding(
      padding: EdgeInsets.all(12),
      child: GeriAlCubugu(
        metin: 'Tamamlandı: Ayşe’yi ara',
        onGeriAl: _hicbirSey,
      ),
    ),
  ]);
}

void _sec(int sira) {}
