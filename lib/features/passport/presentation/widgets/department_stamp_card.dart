import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/features/places/domain/entities/benin_department.dart';

/// Timbre postal dentelé béninois pour chacun des 12 départements du Passeport.
/// Inspiré des carnets de collection (Stamp Collection / África do Sul).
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

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: ClipPath(
        clipper: const _PostageStampClipper(notchRadius: 4.5, notchStep: 14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isUnlocked
                ? department.color.withValues(alpha: 0.14)
                : palette.surfaceVariant.withValues(alpha: 0.72),
            border: Border.all(
              color: isUnlocked ? department.color : palette.hairline,
              width: isUnlocked ? 1.5 : 1,
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: (isUnlocked ? department.color : palette.hairline)
                    .withValues(alpha: 0.45),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      department.stampCode,
                      style: AppTheme.monoMeta(
                        context,
                        fontSize: 9,
                        color: isUnlocked ? department.color : palette.inkMuted,
                      ),
                    ),
                    Icon(
                      isUnlocked
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      size: 14,
                      color: isUnlocked ? department.color : palette.inkMuted,
                    ),
                  ],
                ),
                Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? department.color
                          : palette.surface.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      department.icon,
                      size: 20,
                      color: isUnlocked ? Colors.white : palette.inkMuted,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      department.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 12.5,
                        color: isUnlocked ? palette.ink : palette.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$visitedCount/$totalCount sites',
                      style: AppTheme.monoMeta(
                        context,
                        fontSize: 9.5,
                        color: isUnlocked ? department.color : palette.inkMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Découpe dentelée façon timbre postal authentique.
class _PostageStampClipper extends CustomClipper<Path> {
  const _PostageStampClipper({
    required this.notchRadius,
    required this.notchStep,
  });

  final double notchRadius;
  final double notchStep;

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holes = Path();

    for (double x = notchStep; x < size.width - notchRadius; x += notchStep) {
      holes.addOval(Rect.fromCircle(center: Offset(x, 0), radius: notchRadius));
      holes.addOval(
        Rect.fromCircle(center: Offset(x, size.height), radius: notchRadius),
      );
    }
    for (double y = notchStep; y < size.height - notchRadius; y += notchStep) {
      holes.addOval(Rect.fromCircle(center: Offset(0, y), radius: notchRadius));
      holes.addOval(
        Rect.fromCircle(center: Offset(size.width, y), radius: notchRadius),
      );
    }
    return Path.combine(PathOperation.difference, path, holes);
  }

  @override
  bool shouldReclip(covariant _PostageStampClipper oldClipper) => false;
}
