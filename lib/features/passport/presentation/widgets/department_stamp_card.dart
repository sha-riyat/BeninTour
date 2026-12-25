import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';

/// Case d'album sobre pour chacun des 12 départements du Bénin :
/// - Tamponné : empreinte circulaire physique à l'encre Vermillon (#E54826) légèrement inclinée
/// - Vierge : cercle fantôme discret en attente de visite
class DepartmentStampCard extends StatelessWidget {
  const DepartmentStampCard({
    super.key,
    required this.department,
    required this.visitedCount,
    required this.totalCount,
    required this.onTap,
  });

  final BeninDepartment department;
  final int visitedCount;
  final int totalCount;
  final VoidCallback onTap;

  bool get isUnlocked => visitedCount > 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Inclinaison naturelle déterministe pour un effet coup de tampon manuel
    final double stampAngle =
        ((department.index % 5) - 2) * 0.045; // ~ -5° à +5°

    return PressableScale(
      pressedScale: 0.95,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        decoration: BoxDecoration(
          color: isUnlocked ? palette.accentSoft : palette.canvasSubtle,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // Empreinte circulaire de tampon
            Expanded(
              child: Center(
                child: Transform.rotate(
                  angle: isUnlocked ? stampAngle : 0,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked
                            ? palette.accent
                            : palette.inkTertiary.withValues(alpha: 0.28),
                        width: isUnlocked ? 1.8 : 1.0,
                      ),
                    ),
                    padding: const EdgeInsets.all(3.5),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUnlocked
                              ? palette.accent.withValues(alpha: 0.45)
                              : Colors.transparent,
                          width: 0.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        department.stampCode,
                        style: AppTheme.tabular(
                          context,
                          fontSize: 13.5,
                          fontWeight: isUnlocked
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isUnlocked
                              ? palette.accent
                              : palette.inkTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              department.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontSize: 12.5,
                color: isUnlocked ? palette.ink : palette.inkSecondary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '$visitedCount / $totalCount',
              style: AppTheme.tabular(
                context,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isUnlocked ? palette.accent : palette.inkTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
