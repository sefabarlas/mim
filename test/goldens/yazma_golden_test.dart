@Tags(['golden'])
library;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

// 24 Aralık 2026 Perşembe, 15:05.
final _simdi = DateTime(2026, 12, 24, 15, 5);

class _HazirTaslak extends TaslakDenetimi {
  new(this._metin);
  final String _metin;

  @override
  Taslak build() => Taslak(metin: _metin);
}

Widget _yazma(String metin) => ProviderScope(
  overrides: [
    saatSaglayici.overrideWithValue(() => _simdi),
    taslakSaglayici.overrideWith(() => _HazirTaslak(metin)),
  ],
  child: const HizliEkleme(),
);

Future<void> _golden(String dosya, List<Widget> parcalar) => goldenTest(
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
            builder: (context) => Material(
              color: context.mimRenkler.zemin,
              child: SizedBox(
                width: MimBoyut.ekranGenislik,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final p in parcalar)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 640),
                        child: p,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  ),
);

Future<void> main() async {
  await _golden('hizli_ekleme', [
    _yazma(''),
    _yazma('yarın 10:30’da dişçi'),
    _yazma('pazartesi sunumu hazırla #iş !yüksek'),
    _yazma('bisiklet kaskı al'),
  ]);
  await _golden('zaman_sayfasi', [
    Builder(
      builder: (context) => Material(
        color: context.mimRenkler.zeminYukseltilmis,
        child: ZamanSayfasi(
          tarih: const Gun(2026, 12, 24),
          saat: const GunSaati(18, 30),
          simdi: _simdi,
        ),
      ),
    ),
  ]);
}
