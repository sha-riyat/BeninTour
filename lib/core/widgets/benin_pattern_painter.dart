import 'package:material_ui/material_ui.dart';

/// Motif géométrique subtil inspiré des tentures appliquées d'Abomey
/// et des frises architecturales des Tata Somba de l'Atacora.
class BeninGeometricPatternPainter extends CustomPainter {
  const BeninGeometricPatternPainter({
    required this.color,
    this.cellSize = 28,
    this.strokeWidth = 0.9,
  });

  final Color color;
  final double cellSize;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;
    final half = cellSize / 2;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * cellSize + (r.isOdd ? half : 0);
        final cy = r * cellSize;

        final diamond = Path()
          ..moveTo(cx, cy - half * 0.65)
          ..lineTo(cx + half * 0.65, cy)
          ..lineTo(cx, cy + half * 0.65)
          ..lineTo(cx - half * 0.65, cy)
          ..close();

        canvas.drawPath(diamond, paint);
        canvas.drawCircle(Offset(cx, cy), 1.4, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
      }
    }
  }

  @override
  bool shouldRepaint(covariant BeninGeometricPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Frise horizontale architecturale d'inspiration béninoise (séparateur éditorial).
class BeninEditorialDivider extends StatelessWidget {
  const BeninEditorialDivider({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final stroke = color ?? Theme.of(context).dividerColor;
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: CustomPaint(painter: _FriezePainter(stroke)),
    );
  }
}

class _FriezePainter extends CustomPainter {
  const _FriezePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final midY = size.height / 2;
    final centerX = size.width / 2;

    canvas.drawLine(Offset(0, midY), Offset(centerX - 18, midY), paint);
    canvas.drawLine(Offset(centerX + 18, midY), Offset(size.width, midY), paint);

    final diamond = Path()
      ..moveTo(centerX, midY - 4)
      ..lineTo(centerX + 6, midY)
      ..lineTo(centerX, midY + 4)
      ..lineTo(centerX - 6, midY)
      ..close();
    canvas.drawPath(diamond, paint);
  }

  @override
  bool shouldRepaint(covariant _FriezePainter oldDelegate) =>
      oldDelegate.color != color;
}
