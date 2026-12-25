import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import '../../domain/entities/place.dart';

/// Tirage « Surprends-moi » sous forme d'éventail de cartes manipulables au doigt :
/// balaye la carte du dessus à gauche ou à droite avec physique élastique pour révéler la suivante.
Future<void> showSurpriseMeDialog(
  BuildContext context,
  List<Place> allPlaces,
) async {
  if (allPlaces.isEmpty) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.palette.scrim,
    builder: (_) => _TactileCardFanSheet(places: allPlaces),
  );
}

class _TactileCardFanSheet extends StatefulWidget {
  const _TactileCardFanSheet({required this.places});

  final List<Place> places;

  @override
  State<_TactileCardFanSheet> createState() => _TactileCardFanSheetState();
}

class _TactileCardFanSheetState extends State<_TactileCardFanSheet>
    with SingleTickerProviderStateMixin {
  late final List<Place> _deck;
  int _topIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  Animation<Offset>? _reboundAnimation;

  @override
  void initState() {
    super.initState();
    _deck = List<Place>.of(widget.places)..shuffle(math.Random());
    _animController.addListener(() {
      if (_reboundAnimation != null) {
        setState(() => _dragOffset = _reboundAnimation!.value);
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Place _cardAt(int offset) => _deck[(_topIndex + offset) % _deck.length];

  void _advanceCard({double exitDirection = 1.0}) {
    HapticFeedback.lightImpact();
    _reboundAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(exitDirection * 420, _dragOffset.dy * 0.4),
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInCubic),
    );
    _animController.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _topIndex = (_topIndex + 1) % _deck.length;
        _dragOffset = Offset.zero;
        _reboundAnimation = null;
      });
    });
  }

  void _snapBack() {
    _reboundAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dragProgress = (_dragOffset.dx.abs() / 160).clamp(0.0, 1.0);

    final topPlace = _cardAt(0);
    final secondPlace = _cardAt(1);
    final thirdPlace = _cardAt(2);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: palette.hairline,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Découverte au hasard',
                      style: AppTheme.headline(context, fontSize: 21),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Balaye la carte au doigt pour tirer un autre lieu',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PressableScale(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: palette.canvasSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: palette.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Éventail de 3 cartes empilées en perspective
          SizedBox(
            height: 368,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: <Widget>[
                // 3ᵉ carte en fond d'éventail
                Transform.translate(
                  offset: Offset(0, 18 - (6 * dragProgress)),
                  child: Transform.rotate(
                    angle: -0.055 * (1 - dragProgress * 0.4),
                    child: Transform.scale(
                      scale: 0.90 + (0.04 * dragProgress),
                      child: Opacity(
                        opacity: 0.55,
                        child: _FanPlaceCard(place: thirdPlace),
                      ),
                    ),
                  ),
                ),

                // 2ᵉ carte qui remonte au premier plan pendant le glissement
                Transform.translate(
                  offset: Offset(0, 9 * (1 - dragProgress)),
                  child: Transform.rotate(
                    angle: 0.038 * (1 - dragProgress),
                    child: Transform.scale(
                      scale: 0.95 + (0.05 * dragProgress),
                      child: Opacity(
                        opacity: 0.80 + (0.20 * dragProgress),
                        child: _FanPlaceCard(place: secondPlace),
                      ),
                    ),
                  ),
                ),

                // 1ʳᵉ carte interactive manipulable au doigt
                GestureDetector(
                  onPanStart: (_) {
                    _animController.stop();
                    setState(() => _isDragging = true);
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _dragOffset += details.delta;
                    });
                  },
                  onPanEnd: (details) {
                    setState(() => _isDragging = false);
                    final vx = details.velocity.pixelsPerSecond.dx;
                    if (_dragOffset.dx.abs() > 95 || vx.abs() > 650) {
                      final dir = _dragOffset.dx != 0
                          ? _dragOffset.dx.sign
                          : vx.sign;
                      _advanceCard(exitDirection: dir == 0 ? 1 : dir);
                    } else {
                      _snapBack();
                    }
                  },
                  child: Transform.translate(
                    offset: _dragOffset,
                    child: Transform.rotate(
                      angle: (_dragOffset.dx / 900).clamp(-0.25, 0.25),
                      child: _FanPlaceCard(
                        place: topPlace,
                        isElevated: _isDragging,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Actions nettes
          Row(
            children: <Widget>[
              Expanded(
                child: PressableScale(
                  onTap: () => _advanceCard(exitDirection: -1.0),
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.canvasSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Autre carte',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PressableScale(
                  haptic: PressHaptic.light,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(
                      Routes.placeDetailPath(topPlace.id),
                      extra: topPlace,
                    );
                  },
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Voir ce lieu',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FanPlaceCard extends StatelessWidget {
  const _FanPlaceCard({
    required this.place,
    this.isElevated = false,
  });

  final Place place;
  final bool isElevated;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.hairline, width: 0.9),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.45 : (isElevated ? 0.14 : 0.08),
            ),
            blurRadius: isElevated ? 32 : 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  AppNetworkImage(imageUrl: place.heroImageUrl),
                  if (place.unesco)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'UNESCO',
                          style: TextStyle(
                            color: Color(0xFF0F1115),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.headline(context, fontSize: 18.5),
                ),
                const SizedBox(height: 3),
                Text(
                  '${place.city} · ${place.department.name} · ${place.category.singularLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  place.shortDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
