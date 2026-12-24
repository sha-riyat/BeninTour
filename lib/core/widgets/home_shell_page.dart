import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'floating_glass_dock.dart';

class HomeShellPage extends ConsumerWidget {
  const HomeShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount =
        ref.watch(favoritesControllerProvider).asData?.value.length ?? 0;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: FloatingGlassDock(
        currentIndex: navigationShell.currentIndex,
        onSelected: _onSelected,
        items: <FloatingDockItem>[
          const FloatingDockItem(
            label: 'Explorer',
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
          ),
          const FloatingDockItem(
            label: 'Carte',
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
          ),
          FloatingDockItem(
            label: 'Favoris',
            icon: Icons.bookmark_border_rounded,
            activeIcon: Icons.bookmark_rounded,
            badgeCount: favoritesCount,
          ),
          const FloatingDockItem(
            label: 'Passeport',
            icon: Icons.workspace_premium_outlined,
            activeIcon: Icons.workspace_premium_rounded,
          ),
        ],
      ),
    );
  }
}
