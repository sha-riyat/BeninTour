import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:benin_tour/features/places/presentation/controllers/places_controller.dart';
import 'package:benin_tour/features/places/presentation/widgets/spotlight_search_sheet.dart';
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
    final hasFavorites =
        (ref.watch(favoritesControllerProvider).asData?.value.isNotEmpty ??
        false);
    final filter = ref.watch(exploreFilterProvider);
    final hasSpotlightFilter =
        filter.query.isNotEmpty || filter.department != null;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: FloatingGlassDock(
        currentIndex: navigationShell.currentIndex,
        onSelected: _onSelected,
        orbActive: hasSpotlightFilter,
        onOrbTap: () => showSpotlightSearchSheet(context),
        items: <FloatingDockItem>[
          const FloatingDockItem(
            label: 'Accueil',
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
          ),
          const FloatingDockItem(
            label: 'Carte',
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
          ),
          FloatingDockItem(
            label: 'Carnet',
            icon: Icons.book_outlined,
            activeIcon: Icons.book_rounded,
            hasDot: hasFavorites,
          ),
        ],
      ),
    );
  }
}
