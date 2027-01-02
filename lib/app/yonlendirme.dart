import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/features/arama/presentation/arama_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/ayar_bildirim_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/ayar_gun_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/presentation/birlikte_ekrani.dart';
import 'package:mim/features/birlikte/presentation/davet_ekrani.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/cop/presentation/cop_ekrani.dart';
import 'package:mim/features/gelen_kutusu/presentation/gelen_kutusu_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/haftalik/presentation/haftalik_ekrani.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/hesap_ekrani.dart';
import 'package:mim/features/listeler/presentation/liste_ekrani.dart';
import 'package:mim/features/listeler/presentation/listeler_ekrani.dart';
import 'package:mim/features/listeler/presentation/tamamlananlar_ekrani.dart';
import 'package:mim/features/yaklasan/presentation/yaklasan_ekrani.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';

/// Uygulamanın yolları. Sekmeler açık kalır; geçişte yerlerini korurlar.
final yonlendirmeSaglayici = Provider<GoRouter>((ref) {
  final yollar = GoRouter(
    routes: [
      GoRoute(
        path: '/gorev/:kimlik',
        // Sayfa türü verilmezse go_router geçişi ve iPhone'da kenardan geri
        // kaydırmayı kuramıyor.
        pageBuilder: (_, durum) => MaterialPage(
          key: durum.pageKey,
          child: GorevEkrani(
            kimlik: durum.pathParameters['kimlik']!,
            bildirimden: durum.uri.queryParameters.containsKey('bildirim'),
          ),
        ),
      ),
      GoRoute(
        path: '/liste/:kimlik',
        pageBuilder: (_, durum) => MaterialPage(
          key: durum.pageKey,
          child: ListeEkrani(kimlik: durum.pathParameters['kimlik']!),
        ),
      ),
      for (final yol in ['/birlikte', '/liste/:kimlik/birlikte'])
        GoRoute(
          path: yol,
          redirect: (_, _) =>
              ref.read(birlikteSaglayici) == null ? '/listeler' : null,
          pageBuilder: (_, durum) => MaterialPage(
            key: durum.pageKey,
            child: BirlikteEkrani(liste: durum.pathParameters['kimlik']),
          ),
        ),
      GoRoute(
        path: '/davet',
        redirect: (_, _) => ref.read(birlikteSaglayici) == null ? '/' : null,
        pageBuilder: (_, durum) =>
            MaterialPage(key: durum.pageKey, child: const DavetEkrani()),
      ),
      GoRoute(
        path: '/etiket/:kimlik',
        pageBuilder: (_, durum) => MaterialPage(
          key: durum.pageKey,
          child: EtiketEkrani(kimlik: durum.pathParameters['kimlik']!),
        ),
      ),
      GoRoute(
        path: '/tamamlananlar',
        pageBuilder: (_, durum) => MaterialPage(
          key: durum.pageKey,
          child: const TamamlananlarEkrani(),
        ),
      ),
      GoRoute(
        path: '/ara',
        pageBuilder: (_, durum) =>
            MaterialPage(key: durum.pageKey, child: const AramaEkrani()),
      ),
      for (final (yol, ekran) in const [
        ('/ayarlar', AyarlarEkrani()),
        ('/ayarlar/bildirimler', AyarBildirimEkrani()),
        ('/ayarlar/gun', AyarGunEkrani()),
        ('/yedek', YedekEkrani()),
        ('/cop', CopEkrani()),
      ])
        GoRoute(
          path: yol,
          pageBuilder: (_, durum) =>
              MaterialPage(key: durum.pageKey, child: ekran),
        ),
      GoRoute(
        path: '/hesap',
        // Hesapsız derlemede bu ekran yoktur.
        redirect: (_, _) =>
            ref.read(hesapSaglayici) == null ? '/ayarlar' : null,
        pageBuilder: (_, durum) =>
            MaterialPage(key: durum.pageKey, child: const HesapEkrani()),
      ),
      GoRoute(
        path: '/haftalik',
        pageBuilder: (_, durum) =>
            MaterialPage(key: durum.pageKey, child: const HaftalikEkrani()),
      ),
      GoRoute(
        path: '/kontrol',
        pageBuilder: (_, durum) => MaterialPage(
          key: durum.pageKey,
          child: HatirlatmaKontrolu(
            denemeGeldi: durum.uri.queryParameters.containsKey('geldi'),
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, durum, kabuk) => AnaKabuk(
          secili: kabuk.currentIndex,
          onSec: (i) =>
              kabuk.goBranch(i, initialLocation: i == kabuk.currentIndex),
          child: kabuk,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const BugunEkrani()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/gelen',
                builder: (_, _) => const GelenKutusuEkrani(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/yaklasan',
                builder: (_, _) => const YaklasanEkrani(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/listeler',
                builder: (_, _) => const ListelerEkrani(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(yollar.dispose);
  return yollar;
});
