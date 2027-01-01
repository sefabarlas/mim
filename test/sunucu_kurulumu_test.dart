import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `sunucu/kurulum/`: sunucuda çalışan betikler. Docker, curl ve flock
/// yerine çağrıları kaydeden sahteleri konur; gerçekleri elle denenir.
void main() {
  final commit = 'a' * 40;
  final ozet = 'sha256:${'1' * 64}';
  final eski = 'sha256:${'2' * 64}';
  final dahaEski = 'sha256:${'3' * 64}';
  String imaj(String ozet) => 'ghcr.io/sefabarlas/mim-sunucu@$ozet';
  String ayar(String ozet) =>
      'MIM_COMMIT=${'b' * 40}\nMIM_IMAJ=${imaj(ozet)}\n';

  late Directory kok;
  File dosya(String ad) => File('${kok.path}/$ad');
  List<String> cagrilar() => dosya('cagrilar').existsSync()
      ? dosya('cagrilar').readAsLinesSync()
      : const [];

  /// Sahte komutlar `dus` dosyasındaki parçayı içeren çağrıda düşer.
  setUp(() {
    kok = Directory.systemTemp.createTempSync('mim_kurulum');
    for (final k in ['bin', 'sahte', 'yedek']) {
      Directory('${kok.path}/$k').createSync();
    }
    dosya('mim.env').writeAsStringSync('MIM_DB_PAROLASI=x\n');
    dosya('compose.yml').writeAsStringSync('');
    dosya('durum').writeAsStringSync('ahead');
    dosya('etiket').writeAsStringSync(commit);
    for (final b in ['dagit', 'yedekle', 'geri-yukle', 'durum']) {
      final kaynak = File('sunucu/kurulum/$b.sh');
      if (kaynak.existsSync()) kaynak.copySync('${kok.path}/bin/$b');
    }
    dosya('sahte/docker').writeAsStringSync(r'''
#!/bin/bash
c="$*"; c="${c#compose -f $MIM_KOK/compose.yml --env-file $MIM_KOK/mim.env --env-file $MIM_KOK/imaj.env }"
echo "docker $c${MIM_DB_ADI:+ [$MIM_DB_ADI]}" >> "$MIM_KOK/cagrilar"
case "$c" in *up\ *) grep -h MIM_IMAJ "$MIM_KOK/imaj.env" >> "$MIM_KOK/acilan" ;; esac
if [ -s "$MIM_KOK/dus" ]; then while read -r parca; do case "$c" in *"$parca"*)
  # "bir" ile başlayan yalnız ilk seferde düşer.
  [ -e "$MIM_KOK/bir" ] && rm "$MIM_KOK/bir" "$MIM_KOK/dus"
  exit 1 ;; esac; done < "$MIM_KOK/dus"; fi
case "$c" in
  "image inspect"*) cat "$MIM_KOK/etiket" ;;
  *pg_dump*) printf 'yedek' ;;
esac
''');
    dosya('sahte/curl').writeAsStringSync(r'''
#!/bin/bash
echo "curl $*" >> "$MIM_KOK/cagrilar"
printf '{"base_commit":{"status":"x"},"status":"%s"}' "$(cat "$MIM_KOK/durum")"
''');
    dosya('sahte/flock').writeAsStringSync(r'''
#!/bin/bash
[ ! -e "$MIM_KOK/kilitli" ]
''');
    Process.runSync('chmod', [
      '-R',
      '+x',
      '${kok.path}/bin',
      '${kok.path}/sahte',
    ]);
  });
  tearDown(() => kok.deleteSync(recursive: true));

  ProcessResult calistir(String betik, List<String> girdi) => Process.runSync(
    'bash',
    ['${kok.path}/bin/$betik', ...girdi],
    environment: {
      'MIM_KOK': kok.path,
      'PATH': '${kok.path}/sahte:${Platform.environment['PATH']}',
    },
  );

  void duser(String parca, {bool bir = false}) {
    dosya('dus').writeAsStringSync('$parca\n');
    if (bir) dosya('bir').writeAsStringSync('');
  }

  void kurulu() {
    dosya('imaj.env').writeAsStringSync(ayar(eski));
    dosya('onceki.env').writeAsStringSync(ayar(dahaEski));
  }

  group('dağıtım', () {
    test('biçimi bozuk istek hiçbir şey çalıştırmaz', () {
      kurulu();
      for (final bozuk in [
        <String>[],
        [''],
        [commit],
        ['${commit.substring(1)} $ozet'],
        ['$commit latest'],
        ['$commit $ozet; id'],
        ['$commit $ozet\nid'],
        ['$commit $ozet', 'id'],
        ['${commit.toUpperCase()} $ozet'],
      ]) {
        expect(calistir('dagit', bozuk).exitCode, 2, reason: '$bozuk');
      }
      expect(cagrilar(), isEmpty);
      expect(dosya('imaj.env').readAsStringSync(), ayar(eski));
    });

    test('aynı anda ikinci dağıtım olmaz', () {
      dosya('kilitli').writeAsStringSync('');
      expect(calistir('dagit', ['$commit $ozet']).exitCode, 3);
      expect(cagrilar(), isEmpty);
    });

    test('ana dalda olmayan commit reddedilir', () {
      for (final durum in ['behind', 'diverged', '']) {
        dosya('durum').writeAsStringSync(durum);
        expect(calistir('dagit', ['$commit $ozet']).exitCode, 4);
      }
      expect(cagrilar().where((c) => c.startsWith('docker')), isEmpty);
    });

    test('etiketi tutmayan imaj reddedilir', () {
      kurulu();
      dosya('etiket').writeAsStringSync('c' * 40);
      expect(calistir('dagit', ['$commit $ozet']).exitCode, isNot(0));
      expect(cagrilar().where((c) => c.contains(' up ')), isEmpty);
      expect(dosya('imaj.env').readAsStringSync(), ayar(eski));
    });

    test('yedek düşerse dağıtılmaz', () {
      kurulu();
      duser('pg_dump');
      expect(calistir('dagit', ['$commit $ozet']).exitCode, isNot(0));
      expect(cagrilar().where((c) => c.contains('up -d')), isEmpty);
      expect(dosya('imaj.env').readAsStringSync(), ayar(eski));
    });

    test('yeni sürüm: önce yedek, sonra açılış; iki sürüm önceki silinir', () {
      kurulu();
      final r = calistir('dagit', ['$commit $ozet']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final c = cagrilar();
      expect(
        c.indexWhere((s) => s.contains('pg_dump')),
        inExclusiveRange(
          c.indexOf('docker pull -q ${imaj(ozet)}'),
          c.indexWhere((s) => s.contains('up -d')),
        ),
      );
      expect(c, contains('docker image rm ${imaj(dahaEski)}'));
      expect(c, isNot(contains('docker image rm ${imaj(eski)}')));
      expect(
        dosya('imaj.env').readAsStringSync(),
        'MIM_COMMIT=$commit\nMIM_IMAJ=${imaj(ozet)}\n',
      );
      expect(dosya('onceki.env').readAsStringSync(), ayar(eski));
    });

    test('açılmayan sürümde eskisi geri gelir', () {
      kurulu();
      duser('up -d', bir: true);
      final r = calistir('dagit', ['$commit $ozet']);
      expect(r.exitCode, 1);
      expect(r.stderr, contains('Önceki sürüm geri açıldı'));
      // Çıktı herkese açık iş akışı günlüğüne düşer.
      expect(cagrilar().where((c) => c.contains('logs')), isEmpty);
      expect(dosya('acilan').readAsLinesSync(), [
        'MIM_IMAJ=${imaj(ozet)}',
        'MIM_IMAJ=${imaj(eski)}',
      ]);
      expect(dosya('imaj.env').readAsStringSync(), ayar(eski));
    });

    test('eskisi de açılmazsa bunu söyler', () {
      kurulu();
      duser('up -d');
      final r = calistir('dagit', ['$commit $ozet']);
      expect(r.exitCode, 1);
      expect(r.stderr, contains('Önceki sürüm de açılmadı'));
    });

    test('ilk kurulumda yedek ve önceki aranmaz', () {
      final r = calistir('dagit', ['$commit $ozet']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(cagrilar().where((c) => c.contains('pg_dump')), isEmpty);
      expect(dosya('onceki.env').existsSync(), isFalse);
    });

    test('açılmayan ilk kurulum yeniden denenebilir', () {
      duser('up -d', bir: true);
      expect(calistir('dagit', ['$commit $ozet']).exitCode, 1);
      expect(dosya('imaj.env').existsSync(), isFalse);
      expect(calistir('dagit', ['$commit $ozet']).exitCode, 0);
    });
  });

  group('yedek', () {
    List<String> yedekler() =>
        Directory('${kok.path}/yedek')
            .listSync()
            .map((e) => e.uri.pathSegments.last)
            .toList()
          ..sort();
    void yas(String ad, int gun) => dosya('yedek/$ad')
      ..writeAsStringSync('eski')
      ..setLastModifiedSync(
        DateTime.timestamp().subtract(Duration(days: gun, hours: 1)),
      );

    setUp(kurulu);

    test('alınamayan yedek eskileri silmez, yarım dosya bırakmaz', () {
      yas('mim-eski.dump', 40);
      for (final parca in ['pg_dump', 'pg_restore --list']) {
        duser(parca);
        expect(calistir('yedekle', []).exitCode, isNot(0), reason: parca);
        expect(yedekler(), ['mim-eski.dump'], reason: parca);
      }
    });

    test('14 günü dolan silinir, yenisi yalnız sahibine açıktır', () {
      yas('mim-a.dump', 13);
      yas('mim-b.dump', 14);
      yas('baska.dump', 40);
      final r = calistir('yedekle', []);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final y = yedekler();
      expect(y, hasLength(3));
      expect(y, containsAll(['baska.dump', 'mim-a.dump']));
      final yeni = dosya('yedek/${y.firstWhere((a) => a.startsWith('mim-2'))}');
      expect(yeni.readAsStringSync(), 'yedek');
      expect(yeni.statSync().modeString(), 'rw-------');
    });
  });

  group('geri yükleme', () {
    setUp(() {
      kurulu();
      dosya('yedek/mim-a.dump').writeAsStringSync('yedek');
    });

    int yer(String parca) {
      final i = cagrilar().indexWhere((c) => c.contains(parca));
      expect(i, isNonNegative, reason: parca);
      return i;
    }

    void apiAcildi() => expect(cagrilar().last, contains('up -d'));

    test('nesil, veri yerine geçmeden yenilenir', () {
      final r = calistir('geri-yukle', ['${kok.path}/yedek/mim-a.dump']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final sira = [
        yer('stop mim-api'),
        yer('pg_dump'),
        yer('pg_restore -U mim -d mim_yeni'),
        yer('run --rm -T mim-api nesil-yenile [mim_yeni]'),
        yer('rename to mim_eski'),
        yer('up -d'),
      ];
      expect(sira, [...sira]..sort());
      apiAcildi();
    });

    test('yarıda düşerse eski veri yerindedir ve sunucu yine açılır', () {
      for (final parca in ['pg_restore -U', 'nesil-yenile']) {
        dosya('cagrilar').writeAsStringSync('');
        duser(parca);
        final r = calistir('geri-yukle', ['${kok.path}/yedek/mim-a.dump']);
        expect(r.exitCode, isNot(0), reason: parca);
        expect(
          cagrilar().where((c) => c.contains('rename to')),
          isEmpty,
          reason: parca,
        );
        // Yarım kopya kalmaz: silinen hesap onda yaşamaya devam ederdi.
        expect(cagrilar().reversed.skip(1).first, contains('exists mim_yeni'));
        apiAcildi();
      }
    });

    test('bugünkü hâl yedeklenemezse durur; istenirse yedeksiz sürer', () {
      duser('pg_dump');
      final dosyaYolu = '${kok.path}/yedek/mim-a.dump';
      final r = calistir('geri-yukle', [dosyaYolu]);
      expect(r.exitCode, isNot(0));
      expect(r.stderr, contains('--yedeksiz'));
      expect(cagrilar().where((c) => c.contains('rename to')), isEmpty);
      apiAcildi();
      expect(calistir('geri-yukle', [dosyaYolu, '--yedeksiz']).exitCode, 0);
    });

    test('dosya yoksa veya dağıtım sürüyorsa sunucuya dokunulmaz', () {
      expect(calistir('geri-yukle', []).exitCode, 2);
      expect(calistir('geri-yukle', ['${kok.path}/yok.dump']).exitCode, 2);
      dosya('kilitli').writeAsStringSync('');
      expect(
        calistir('geri-yukle', ['${kok.path}/yedek/mim-a.dump']).exitCode,
        3,
      );
      expect(cagrilar(), isEmpty);
    });
  });

  group('durum', () {
    setUp(kurulu);

    test('yedek yoksa veya 26 saatten eskiyse söyler', () {
      expect('${calistir('durum', []).stdout}', contains('Yedek: YOK'));
      final y = dosya('yedek/mim-a.dump')..writeAsStringSync('');
      expect('${calistir('durum', []).stdout}', contains('Yedek: mim-a.dump'));
      y.setLastModifiedSync(
        DateTime.timestamp().subtract(const Duration(hours: 27)),
      );
      final r = calistir('durum', []);
      expect('${r.stdout}', contains('Yedek: ESKİ, mim-a.dump'));
      expect('${r.stdout}', contains('Sürüm: ${'b' * 12}'));
    });
  });
}
