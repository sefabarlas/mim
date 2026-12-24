import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bileşeni 390 genişlikte, Mim temasıyla açar.
Future<void> sahnele(
  WidgetTester tester,
  Widget bilesen, {
  double yazi = 1,
  double genislik = 390,
  bool hareketAz = false,
  bool ekranOkuyucu = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(genislik, 844);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MimTema.acik(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(yazi),
          disableAnimations: hareketAz,
          accessibleNavigation: ekranOkuyucu,
        ),
        child: child!,
      ),
      home: bilesen is Scaffold
          ? bilesen
          : Scaffold(
              body: Align(alignment: Alignment.topCenter, child: bilesen),
            ),
    ),
  );
}
