import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/shared/zaman/gun.dart';

/// iPhone'da kapalı Mim'in haberini `MimBildirim` eklentisi açar ve
/// hatırlatmayı o kurar. Aynı dosyayı `HaberTests.swift` de okur: iki kod aynı
/// bildirimi çıkarmazsa biri düşer.
void main() {
  final dosya = jsonDecode(
    File('test/features/esitleme/ornekler/haber.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final alan = dosya['alan']! as String;
  final ornekler = (dosya['ornekler']! as List).cast<Map<String, Object?>>();
  List<int> coz(Object? m) =>
      base64Url.decode(base64Url.normalize(m! as String));

  // Örneklerin saati Türkiye'nindir; testin koştuğu yerin değil.
  DateTime an(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms! as int);
  Gun bugun(int ms) {
    final t = DateTime.fromMillisecondsSinceEpoch(
      ms,
      isUtc: true,
    ).add(const Duration(hours: 3));
    return Gun(t.year, t.month, t.day);
  }

  test('şifreli içerik bağımsız kitaplığınkiyle aynıdır', () async {
    final s = await Sifreleme.kur(
      Uint8List.fromList(coz(dosya['ortakAnahtar'])),
    );
    expect(s.bildirimAnahtari, coz(dosya['bildirimAnahtari']));
    for (final o in ornekler) {
      final kayit = Uint8List.fromList(coz(o['kayit']));
      final icerik = haberCoz(o['icerik'])!;
      expect(haberJson(icerik), o['icerik']);
      expect(
        await s.bildirimSifrele(
          alan,
          kayit,
          haberJson(icerik),
          iv: Uint8List.fromList(coz(o['iv'])),
        ),
        coz(o['veri']),
      );
      expect(
        await s.bildirimCoz(alan, kayit, Uint8List.fromList(coz(o['veri']))),
        o['icerik'],
      );
    }
  });

  test('bildirimin numarası, metni ve hatırlatmaları aynıdır', () {
    for (final o in ornekler) {
      final h = haberCoz(o['icerik'])!;
      final gizli = o['gizli']! as bool;
      final gun = bugun(o['simdi']! as int);
      final b = Bildirim.haber(
        h,
        sira: 1,
        an: DateTime(gun.yil, gun.ay, gun.gun, 12),
        gizli: gizli,
        karsiAd: o['karsiAd'] as String?,
      );
      expect((b.no, b.baslik, b.govde), (o['no'], o['baslik'], o['govde']));

      final plan = o['gorevAni'] == null
          ? const <Hatirlatma>[]
          : planla(
              [(kimlik: h.gorev, ad: h.ad, an: an(o['gorevAni']))],
              simdi: an(o['simdi']),
              kapasite: 54,
            ).kurulacak;
      final kurulan = [
        for (final k in plan)
          Bildirim.gorevden(
            k,
            kesin: true,
            odakta: o['odakta']! as bool,
            gizli: gizli,
          ),
      ]..sort((a, b) => a.an.compareTo(b.an));
      final eklentinin = (o['hatirlatmalar']! as List)
          .cast<Map<String, Object?>>();
      for (final e in eklentinin) {
        expect(
          eklentininKurdugu(bildirimImzasi('ad', null, e['veri']! as String)),
          (gorev: h.gorev, sira: 7),
        );
      }
      expect(
        [
          for (final k in kurulan)
            {
              'no': k.no,
              'an': k.an.millisecondsSinceEpoch,
              'baslik': k.baslik,
              'veri': k.veri,
            },
        ],
        [
          for (final e in eklentinin)
            {...e, 'veri': '${e['veri']}'.replaceFirst(',"sira":7}', '}')},
        ],
      );
      // Mim'in kurduğunda sıra yoktur.
      for (final k in kurulan) {
        expect(eklentininKurdugu(k.imza), isNull);
      }
    }
  });
}
