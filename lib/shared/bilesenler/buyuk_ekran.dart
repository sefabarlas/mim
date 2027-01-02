import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Tek iş soran ekran: büyük başlık, ne olacağını anlatan paragraflar ve altta
/// düğmeler. Yazı büyükse düğmeler metinle birlikte kayar.
class BuyukEkran extends StatelessWidget {
  /// Ekranı kurar.
  const new({
    required this.baslik,
    required this.metinler,
    required this.alt,
    this.icerik = const [],
    super.key,
  });

  /// Büyük başlık.
  final String baslik;

  /// Başlığın altındaki paragraflar.
  final List<String> metinler;

  /// Paragrafların altındaki kartlar ve alanlar.
  final List<Widget> icerik;

  /// En alttaki düğmeler ve notlar.
  final List<Widget> alt;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final govde = MimYazi.govde.copyWith(color: r.metinIkincil);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const UstCubuk(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, yer) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: yer.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                MimBosluk.b5,
                                MimBosluk.b2,
                                MimBosluk.b5,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: MimBosluk.b3,
                                children: [
                                  Semantics(
                                    header: true,
                                    // Başlık zaten büyük; en uzun sözcük
                                    // bölünmesin.
                                    child: MediaQuery.withClampedTextScaling(
                                      maxScaleFactor: 1.6,
                                      child: Text(
                                        baslik,
                                        style: MimYazi.buyukBaslik.copyWith(
                                          color: r.metin,
                                        ),
                                      ),
                                    ),
                                  ),
                                  for (final m in metinler)
                                    Text(m, style: govde),
                                ],
                              ),
                            ),
                            if (icerik.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  MimBosluk.b3,
                                  MimBosluk.b6,
                                  MimBosluk.b3,
                                  0,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: MimBosluk.b5,
                                  children: icerik,
                                ),
                              ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            MimBosluk.b5,
                            MimBosluk.b6,
                            MimBosluk.b5,
                            max(
                              36,
                              MediaQuery.viewPaddingOf(context).bottom +
                                  MimBosluk.b3,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: MimBosluk.b3,
                            children: alt,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [BuyukEkran]ın düğmelerinin altındaki kısa not.
class AltNot extends StatelessWidget {
  /// Notu kurar.
  const new(this.metin, {super.key});

  /// Yazısı.
  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: MimBosluk.b1),
    child: Text(
      metin,
      style: MimYazi.ikincil.copyWith(color: context.mimRenkler.metinIkincil),
    ),
  );
}
