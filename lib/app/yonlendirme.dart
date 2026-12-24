import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/ana_kabuk.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/gelen_kutusu/presentation/gelen_kutusu_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';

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
          child: GorevEkrani(kimlik: durum.pathParameters['kimlik']!),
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
        ],
      ),
    ],
  );
  ref.onDispose(yollar.dispose);
  return yollar;
});
