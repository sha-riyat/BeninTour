import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/theme/app_colors.dart';
import 'pressable_scale.dart';

class FloatingDockItem {
  const FloatingDockItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.hasDot = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool hasDot;
}

/// Navigation flottante translucide style Zeitgeist / Flighty :
/// - Capsule en verre dépoli à 3 onglets avec indicateur glissant continu
/// - Bouton rond détaché à droite (Spotlight Recherche & Découverte)
class FloatingGlassDock extends StatelessWidget {
  const FloatingGlassDock({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
    required this.onOrbTap,
    this.orbActive = false,
  });

  final List<FloatingDockItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onOrbTap;
  final bool orbActive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final double alignX = items.length <= 1
        ? 0.0
        : -1.0 + (2.0 * currentIndex / (items.length - 1));

    final shadow = BoxShadow(
      color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.09),
      blurRadius: 28,
      offset: const Offset(0, 10),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 12),
      child: Row(
        children: <Widget>[
          // Capsule 3 onglets à indicateur glissant continu
          Expanded(
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: <BoxShadow>[shadow],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: palette.glassFill,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: palette.glassBorder,
                        width: 0.85,
                      ),
                    ),
                    child: Stack(
                      children: <Widget>[
                        // Puits actif glissant en continu
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment(alignX, 0),
                          child: FractionallySizedBox(
                            widthFactor: 1 / items.length,
                            heightFactor: 1.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.ink.withValues(
                                  alpha: isDark ? 0.14 : 0.065,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: List<Widget>.generate(items.length, (idx) {
                            final item = items[idx];
                            final selected = idx == currentIndex;
                            return Expanded(
                              child: PressableScale(
                                pressedScale: 0.94,
                                onTap: () => onSelected(idx),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: <Widget>[
                                          Icon(
                                            selected
                                                ? item.activeIcon
                                                : item.icon,
                                            size: 21,
                                            color: selected
                                                ? palette.ink
                                                : palette.ink.withValues(
                                                    alpha: 0.44,
                                                  ),
                                          ),
                                          if (item.hasDot)
                                            Positioned(
                                              right: -5,
                                              top: -2,
                                              child: Container(
                                                width: 5.5,
                                                height: 5.5,
                                                decoration: BoxDecoration(
                                                  color: palette.accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      AnimatedDefaultTextStyle(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall!
                                            .copyWith(
                                              fontSize: 10.5,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              letterSpacing: -0.1,
                                              color: selected
                                                  ? palette.ink
                                                  : palette.ink.withValues(
                                                      alpha: 0.44,
                                                    ),
                                            ),
                                        child: Text(
                                          item.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Orb rond détaché à droite (Loupe Spotlight & Découverte rapide)
          PressableScale(
            pressedScale: 0.91,
            haptic: PressHaptic.light,
            onTap: onOrbTap,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[shadow],
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    decoration: BoxDecoration(
                      color: orbActive ? palette.accent : palette.glassFill,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: orbActive
                            ? palette.accent
                            : palette.glassBorder,
                        width: 0.85,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          size: 23,
                          color: orbActive ? Colors.white : palette.ink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
