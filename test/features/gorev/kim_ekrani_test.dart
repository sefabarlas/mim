import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/listeler/presentation/liste_ekrani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ortak_veri.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 9);
  const bugun = Gun(2026, 12, 24);
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() async {
    vt = bellekVeritabani();
    addTearDown(vt.close);
    depo = testDeposu(vt, () => simdi);
    await kontrolGorulsun(vt);
    await birlikteKur(vt);
    final listeler = testListeDeposu(vt, () => simdi);
    await listeler.listeAc('Ev', Renk.cam);
    await listeler.ortakYap('l1');
    await listeler.listeAc('İş', Renk.gok);
  });

  List<Override> ekler(BirlikteBilgisi b) => [
    birlikteBilgisiSaglayici.overrideWithValue(AsyncData(b)),
  ];
  const ayse = Birlikte('Ayşe', yeni: false, adim: 'Sefa');

  Future<void> ac(
    WidgetTester t,
    Widget ekran, {
    BirlikteBilgisi b = ayse,
  }) async {
    await uygulamaKur(t, ekran, vt: vt, simdi: () => simdi, ekler: ekler(b));
    await t.pumpAndSettle();
  }

  Future<void> ekle({Kisi? kim, String liste = 'l1'}) => depo.ekle(
    Cozum(
      ad: 'İlacı al',
      tarih: bugun,
      saat: const GunSaati(18, 0),
      liste: liste,
      kim: kim,
    ),
  );

  Future<void> yapacak(String kod) => vt
      .update(vt.gorevler)
      .write(GorevlerCompanion(yapacak: Value(Yapacak.coz(kod))));

  Future<Kimde?> kimde() async => (await depo.gorev('k1').first)!.kimde;

  testWidgets('kim yapacağı seçilir, seçenek ne olacağını söyler', (t) async {
    await ekle();
    await ac(t, const GorevEkrani(kimlik: 'k1'));
    expect(find.text('Belli değil'), findsOne);
    await t.tap(find.text('Kim yapacak'));
    await t.pumpAndSettle();
    expect(find.textContaining('Biri alana kadar ikinize de'), findsOne);
    await t.tap(find.text('Ayşe'));
    await t.pumpAndSettle();
    expect(await kimde(), Kimde.ondaUlasmadi);
    expect(find.text('Ayşe · henüz ulaşmadı'), findsOne);

    await t.tap(find.text('Kim yapacak'));
    await t.pumpAndSettle();
    expect(
      find.text('Onun Bugün’ünde durur, yalnız ona hatırlatır.'),
      findsOne,
    );
    await t.tap(find.text('Ben'));
    await t.pumpAndSettle();
    expect(await kimde(), Kimde.sende);
    expect(find.text('Ben'), findsOne);
  });

  testWidgets('verilen işte Aldım denir, şerit kalkar', (t) async {
    await ekle();
    await yapacak('$benUye/verildi');
    await ac(t, const GorevEkrani(kimlik: 'k1'));
    expect(find.text('Ayşe bu işi sana verdi'), findsOne);
    await t.tap(find.text('Aldım'));
    await t.pumpAndSettle();
    expect(find.text('Ayşe bu işi sana verdi'), findsNothing);
    expect(await kimde(), Kimde.sende);
    final k = await vt.select(vt.gorevler).getSingle();
    expect(k.yapacak!.hal, YapacakHali.alindi);
  });

  testWidgets('kişisel işte ve kimse katılmamışken sorulmaz', (t) async {
    await ekle(liste: 'l2');
    await ac(t, const GorevEkrani(kimlik: 'k1'));
    expect(find.text('Liste'), findsOne);
    expect(find.text('Kim yapacak'), findsNothing);
    await depo.listeyeTasi('k1', 'l1');
    await ac(
      t,
      const GorevEkrani(kimlik: 'k1'),
      b: DavetBekliyor(DateTime(2026, 12, 25)),
    );
    expect(find.text('Kim yapacak'), findsNothing);
  });

  testWidgets('bitmiş işte sorulmaz', (t) async {
    await ekle(kim: Kisi.ben);
    await depo.tamamla('k1');
    await ac(t, const GorevEkrani(kimlik: 'k1'));
    expect(find.text('Liste'), findsOne);
    expect(find.text('Kim yapacak'), findsNothing);
  });

  testWidgets('listede kimde olduğu yazar', (t) async {
    await ekle();
    await ac(t, const ListeEkrani(kimlik: 'l1'));
    expect(find.text('Sende'), findsNothing);
    for (final (kod, yazi) in [
      ('$benUye/verildi', 'Sende'),
      ('$benUye/kendi', 'Sende'),
      ('$karsiUye/alindi', 'Ayşe · henüz ulaşmadı'),
    ]) {
      await yapacak(kod);
      await t.pumpAndSettle();
      expect(find.text(yazi), findsOne, reason: kod);
    }
    await vt.delete(vt.degisiklikler).go();
    await t.pumpAndSettle();
    expect(find.text('Ayşe aldı'), findsOne);
    await yapacak('$karsiUye/verildi');
    await t.pumpAndSettle();
    expect(find.text('Ayşe'), findsOne);
  });

  group('yazarken', () {
    Future<void> yazmaAc(WidgetTester t, {BirlikteBilgisi b = ayse}) async {
      await ac(t, const ListeEkrani(kimlik: 'l1'), b: b);
      await t.tap(find.byIcon(LucideIcons300.plus));
      await t.pumpAndSettle();
    }

    testWidgets('ortak listede kişi seçilir, çipi kaldırılır', (t) async {
      await yazmaAc(t);
      await t.enterText(find.byType(TextField), 'ilacı al 18de');
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Kim yapacak'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ayşe'));
      await t.pumpAndSettle();
      expect(find.text('Ayşe'), findsOne);
      await t.tap(find.bySemanticsLabel('Kişiyi kaldır'));
      await t.pumpAndSettle();
      expect(find.text('Ayşe'), findsNothing);
      await t.tap(find.bySemanticsLabel('Kim yapacak'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ayşe'));
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Kaydet'));
      await t.pumpAndSettle();
      Future<Yapacak?> sonuncu() async =>
          (await vt.select(vt.gorevler).get()).last.yapacak;
      expect((await sonuncu())!.kod, '$karsiUye/verildi');
      // Sıradaki iş kimseye verilmiş değildir.
      await t.enterText(find.byType(TextField), 'çöpü çıkar');
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Kaydet'));
      await t.pumpAndSettle();
      expect(await vt.select(vt.gorevler).get(), hasLength(2));
      expect(await sonuncu(), isNull);
    });

    testWidgets('liste değişince kişi unutulur', (t) async {
      await yazmaAc(t);
      await t.enterText(find.byType(TextField), 'rapor');
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Kim yapacak'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ben'));
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Listeyi kaldır'));
      await t.pumpAndSettle();
      expect(find.text('Ben'), findsNothing);
      expect(find.bySemanticsLabel('Kim yapacak'), findsNothing);
      await t.tap(find.bySemanticsLabel('Liste seç'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ev').last);
      await t.pumpAndSettle();
      expect(find.text('Ben'), findsNothing);
      expect(find.bySemanticsLabel('Kim yapacak'), findsOne);
    });

    testWidgets('kimse katılmamışken sorulmaz', (t) async {
      await yazmaAc(t, b: DavetBekliyor(DateTime(2026, 12, 25)));
      expect(find.bySemanticsLabel('Kim yapacak'), findsNothing);
    });
  });

  testWidgets('alındı ve bitti haberleri kapatılır', (t) async {
    await ac(t, const KisiEkrani(ad: 'Ayşe', adim: 'Sefa', listeler: []));
    expect(await AyarDeposu(vt).acik(Ayar.haberler), isTrue);
    await t.tap(find.text('Alındı ve bitti haberleri'));
    await t.pumpAndSettle();
    expect(await AyarDeposu(vt).acik(Ayar.haberler), isFalse);
  });
}
