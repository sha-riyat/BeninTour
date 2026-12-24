import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/widgets/home_shell_page.dart';
import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/auth/presentation/pages/welcome_page.dart';
import 'package:benin_tour/features/favorites/presentation/pages/favorites_page.dart';
import 'package:benin_tour/features/map/presentation/pages/map_page.dart';
import 'package:benin_tour/features/passport/presentation/pages/passport_page.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import 'package:benin_tour/features/places/presentation/pages/explore_page.dart';
import 'package:benin_tour/features/places/presentation/pages/place_detail_page.dart';
import 'package:benin_tour/features/profile/presentation/pages/about_page.dart';
import 'package:benin_tour/features/profile/presentation/pages/legal_page.dart';
import 'routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Instance unique de GoRouter (jamais recréée au changement d'auth grâce à `ref.listen`).
/// Corrige définitivement le blocage du mode invité (`AuthGuest` -> accès complet).
final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AuthSession>(authControllerProvider, (_, _) {
    refreshNotifier.value++;
  });

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.welcome,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final session = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final isWelcome = location == Routes.welcome;

      if (session is AuthUnknown) return null;

      // Invité ou connecté Google -> accès libre à l'app
      if (session.canEnterApp) {
        return isWelcome ? Routes.explore : null;
      }

      // Non authentifié -> retour écran de bienvenue
      return isWelcome ? null : Routes.welcome;
    },
    routes: <RouteBase>[
      GoRoute(
        path: Routes.welcome,
        name: Routes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShellPage(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            initialLocation: Routes.explore,
            routes: <RouteBase>[
              GoRoute(
                path: Routes.explore,
                name: Routes.explore,
                builder: (context, state) => const ExplorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: Routes.map,
            routes: <RouteBase>[
              GoRoute(
                path: Routes.map,
                name: Routes.map,
                builder: (context, state) => const MapPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: Routes.favorites,
            routes: <RouteBase>[
              GoRoute(
                path: Routes.favorites,
                name: Routes.favorites,
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: Routes.passport,
            routes: <RouteBase>[
              GoRoute(
                path: Routes.passport,
                name: Routes.passport,
                builder: (context, state) => const PassportPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.placeDetail,
        name: Routes.placeDetailName,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final extra = state.extra;
          return PlaceDetailPage(
            placeId: id,
            initialPlace: extra is Place ? extra : null,
          );
        },
      ),
      GoRoute(
        path: Routes.about,
        name: Routes.about,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: Routes.legal,
        name: Routes.legal,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LegalPage(),
      ),
    ],
  );
});
