import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:benin_tour/core/widgets/home_shell_page.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/auth/presentation/pages/welcome_page.dart';
import 'package:benin_tour/features/explore/presentation/pages/explore_page.dart';
import 'package:benin_tour/features/map/presentation/pages/map_page.dart';
import 'package:benin_tour/features/favorites/presentation/pages/favorites_page.dart';
import 'package:benin_tour/features/profile/presentation/pages/profile_page.dart';
import 'package:benin_tour/features/profile/presentation/pages/about_page.dart';
import 'package:benin_tour/features/place_detail/presentation/pages/place_detail_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(this._stream) {
    _subscription = _stream.listen((_) {
      notifyListeners();
    });
  }

  final Stream _stream;
  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.welcome,
    refreshListenable: _AuthStateListenable(
      ref.watch(authControllerProvider.notifier).stream,
    ),
    redirect: (context, state) {
      final isSplash = state.fullPath == null;
      final isWelcome = state.fullPath == Routes.welcome;

      // Tant que le statut n'est pas connu, on ne redirige pas.
      if (authState.status == AuthStatus.unknown || isSplash) {
        return null;
      }

      final isAuthenticated = authState.status == AuthStatus.authenticated;

      // Utilisateur non connecté -> forcer l'écran de bienvenue.
      if (!isAuthenticated && !isWelcome) {
        return Routes.welcome;
      }

      // Utilisateur connecté qui essaie d'aller sur /welcome -> envoyer vers l'accueil (explore).
      if (isAuthenticated && isWelcome) {
        return Routes.explore;
      }

      return null;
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
            initialLocation: Routes.profile,
            routes: <RouteBase>[
              GoRoute(
                path: Routes.profile,
                name: Routes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.placeDetail,
        name: Routes.placeDetailName,
        builder: (context, state) {
          final placeId = state.pathParameters['id'] ?? '';
          return PlaceDetailPage(placeId: placeId, place: state.extra);
        },
      ),
      GoRoute(
        path: Routes.about,
        name: Routes.about,
        builder: (context, state) => const AboutPage(),
      ),
    ],
  );
});

class Routes {
  const Routes._();

  static const String welcome = '/welcome';
  static const String explore = '/explore';
  static const String map = '/map';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String placeDetail = '/place/:id';
  static const String placeDetailName = 'place-detail';
  static const String about = '/about';

  static String placeDetailPath(String id) => '/place/$id';
}
