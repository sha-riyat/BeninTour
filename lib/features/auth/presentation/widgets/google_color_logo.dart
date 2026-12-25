import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:benin_tour/core/widgets/app_network_image.dart';

/// Logo vectoriel officiel « G » de Google en 4 couleurs (#4285F4, #34A853, #FBBC05, #EA4335),
/// dessiné par chemins géométriques exacts (ViewBox 24×24) pour une netteté parfaite à toute densité.
class GoogleColorLogo extends StatelessWidget {
  const GoogleColorLogo({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  static const Color _blue = Color(0xFF4285F4);
  static const Color _green = Color(0xFF34A853);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    // Chemins officiels 24×24 du monogramme Google « G »
    final bluePath = Path()
      ..moveTo(23.52, 12.27)
      ..cubicTo(23.52, 11.42, 23.44, 10.60, 23.30, 9.82)
      ..lineTo(12.0, 9.82)
      ..lineTo(12.0, 14.45)
      ..lineTo(18.46, 14.45)
      ..cubicTo(18.18, 15.95, 17.33, 17.22, 16.06, 18.07)
      ..lineTo(16.06, 21.08)
      ..lineTo(19.94, 21.08)
      ..cubicTo(22.21, 18.99, 23.52, 15.92, 23.52, 12.27)
      ..close();

    final greenPath = Path()
      ..moveTo(12.0, 24.0)
      ..cubicTo(15.24, 24.0, 17.96, 22.92, 19.94, 21.08)
      ..lineTo(16.06, 18.07)
      ..cubicTo(14.99, 18.79, 13.62, 19.22, 12.0, 19.22)
      ..cubicTo(8.87, 19.22, 6.22, 17.11, 5.28, 14.27)
      ..lineTo(1.27, 14.27)
      ..lineTo(1.27, 17.38)
      ..cubicTo(3.25, 21.31, 7.31, 24.0, 12.0, 24.0)
      ..close();

    final yellowPath = Path()
      ..moveTo(5.28, 14.27)
      ..cubicTo(5.04, 13.55, 4.90, 12.79, 4.90, 12.0)
      ..cubicTo(4.90, 11.21, 5.04, 10.45, 5.28, 9.73)
      ..lineTo(5.28, 6.62)
      ..lineTo(1.27, 6.62)
      ..cubicTo(0.46, 8.23, 0.0, 10.06, 0.0, 12.0)
      ..cubicTo(0.0, 13.94, 0.46, 15.77, 1.27, 17.38)
      ..lineTo(5.28, 14.27)
      ..close();

    final redPath = Path()
      ..moveTo(12.0, 4.78)
      ..cubicTo(13.76, 4.78, 15.34, 5.39, 16.58, 6.58)
      ..lineTo(20.02, 3.14)
      ..cubicTo(17.95, 1.21, 15.23, 0.0, 12.0, 0.0)
      ..cubicTo(7.31, 0.0, 3.25, 2.69, 1.27, 6.62)
      ..lineTo(5.28, 9.73)
      ..cubicTo(6.22, 6.89, 8.87, 4.78, 12.0, 4.78)
      ..close();

    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = _blue;
    canvas.drawPath(bluePath, paint);

    paint.color = _green;
    canvas.drawPath(greenPath, paint);

    paint.color = _yellow;
    canvas.drawPath(yellowPath, paint);

    paint.color = _red;
    canvas.drawPath(redPath, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Piste tactile en verre dépoli « Glisser pour Google » (règle d'usinage 4 px inset :
/// piste 60 px, pouce rond blanc pur 52×52 px portant le G Google coloré,
/// reflet directionnel subtil, cran haptique à 78 % et retour ressort).
class GoogleSlideToSignIn extends StatefulWidget {
  const GoogleSlideToSignIn({
    super.key,
    required this.label,
    required this.onCompleted,
    this.isLoading = false,
    this.avatarUrl,
  });

  final String label;
  final Future<bool> Function() onCompleted;
  final bool isLoading;
  final String? avatarUrl;

  @override
  State<GoogleSlideToSignIn> createState() => _GoogleSlideToSignInState();
}

class _GoogleSlideToSignInState extends State<GoogleSlideToSignIn>
    with TickerProviderStateMixin {
  static const double _trackHeight = 60.0;
  static const double _inset = 4.0;
  static const double _thumbSize = _trackHeight - (_inset * 2); // 52.0
  static const double _threshold = 0.78;

  double _dragX = 0.0;
  bool _isDragging = false;
  bool _crossedThreshold = false;
  bool _crossedMid = false;

  late final AnimationController _springController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  Animation<double>? _springAnim;

  late final AnimationController _shimmerController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2900),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _springController.addListener(() {
      if (_springAnim != null) {
        setState(() => _dragX = _springAnim!.value);
      }
    });
  }

  @override
  void dispose() {
    _springController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _animateTo(double target, {Curve curve = Curves.easeOutBack}) {
    _springAnim = Tween<double>(begin: _dragX, end: target).animate(
      CurvedAnimation(parent: _springController, curve: curve),
    );
    _springController.forward(from: 0);
  }

  Future<void> _completeSlide(double maxTravel) async {
    HapticFeedback.heavyImpact();
    _animateTo(maxTravel, curve: Curves.easeOutCubic);
    final ok = await widget.onCompleted();
    if (!mounted) return;
    if (!ok) {
      // Si l'utilisateur annule la boîte Google, le pouce revient élégamment à gauche
      setState(() {
        _crossedThreshold = false;
        _crossedMid = false;
      });
      _animateTo(0.0, curve: Curves.easeOutBack);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final maxTravel = math.max(
          1.0,
          trackWidth - _thumbSize - (_inset * 2),
        );
        final effectiveX = widget.isLoading
            ? maxTravel
            : _dragX.clamp(0.0, maxTravel);
        final progress = (effectiveX / maxTravel).clamp(0.0, 1.0);
        final labelOpacity = (1.0 - (progress / 0.42)).clamp(0.0, 1.0);

        return SizedBox(
          height: _trackHeight,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0x52101216),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                    width: 0.9,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: <Widget>[
                    // Remplissage lumineux progressif derrière le pouce pendant la glisse
                    if (progress > 0.005)
                      Positioned(
                        left: _inset,
                        top: _inset,
                        bottom: _inset,
                        width: _thumbSize + effectiveX,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: 0.14 + (0.16 * progress),
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),

                    // Texte centré optiquement dans l'espace libre à droite du pouce + reflet doux
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: _thumbSize + 14,
                          right: 22,
                        ),
                        child: Opacity(
                          opacity: widget.isLoading ? 0.0 : labelOpacity,
                          child: Transform.translate(
                            offset: Offset(effectiveX * 0.12, 0),
                            child: AnimatedBuilder(
                              animation: _shimmerController,
                              builder: (context, child) {
                                final t = _shimmerController.value;
                                return ShaderMask(
                                  blendMode: BlendMode.srcIn,
                                  shaderCallback: (bounds) {
                                    return LinearGradient(
                                      begin: Alignment(-1.8 + (3.6 * t), 0),
                                      end: Alignment(-0.8 + (3.6 * t), 0),
                                      colors: <Color>[
                                        Colors.white.withValues(alpha: 0.72),
                                        Colors.white,
                                        Colors.white.withValues(alpha: 0.72),
                                      ],
                                    ).createShader(bounds);
                                  },
                                  child: child,
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      widget.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.2,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Pouce circulaire blanc pur 52×52 px avec le G Google 4 couleurs
                    Positioned(
                      left: _inset + effectiveX,
                      top: _inset,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: widget.isLoading
                            ? null
                            : (_) {
                                _springController.stop();
                                HapticFeedback.selectionClick();
                                setState(() => _isDragging = true);
                              },
                        onHorizontalDragUpdate: widget.isLoading
                            ? null
                            : (details) {
                                final next = (_dragX + details.delta.dx).clamp(
                                  0.0,
                                  maxTravel,
                                );
                                final nextP = next / maxTravel;

                                if (!_crossedMid && nextP >= 0.45) {
                                  _crossedMid = true;
                                  HapticFeedback.selectionClick();
                                } else if (_crossedMid && nextP < 0.40) {
                                  _crossedMid = false;
                                }

                                if (!_crossedThreshold && nextP >= _threshold) {
                                  _crossedThreshold = true;
                                  HapticFeedback.mediumImpact();
                                } else if (_crossedThreshold &&
                                    nextP < (_threshold - 0.05)) {
                                  _crossedThreshold = false;
                                }

                                setState(() => _dragX = next);
                              },
                        onHorizontalDragEnd: widget.isLoading
                            ? null
                            : (details) {
                                setState(() => _isDragging = false);
                                final vx =
                                    details.velocity.pixelsPerSecond.dx;
                                final p = _dragX / maxTravel;
                                if (p >= _threshold ||
                                    (p >= 0.50 && vx > 750)) {
                                  _completeSlide(maxTravel);
                                } else {
                                  _crossedThreshold = false;
                                  _crossedMid = false;
                                  _animateTo(0.0, curve: Curves.easeOutBack);
                                }
                              },
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 120),
                          scale: _isDragging ? 1.04 : 1.0,
                          child: Container(
                            width: _thumbSize,
                            height: _thumbSize,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.24),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: widget.isLoading
                                ? const SizedBox(
                                    width: 19,
                                    height: 19,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Color(0xFF0F1115),
                                    ),
                                  )
                                : (widget.avatarUrl != null &&
                                      widget.avatarUrl!.trim().isNotEmpty)
                                ? Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: ClipOval(
                                      child: AppNetworkImage(
                                        imageUrl: widget.avatarUrl,
                                        fallbackIcon: Icons.person_rounded,
                                      ),
                                    ),
                                  )
                                : const GoogleColorLogo(size: 22),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
