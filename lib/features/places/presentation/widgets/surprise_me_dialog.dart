import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import '../../domain/entities/place.dart';

/// Boîte de dialogue ludique « Surprends-moi » inspirée du pattern Rare Card Reveal :
/// retourne une carte en 3D pour révéler une pépite aléatoire du Bénin.
Future<void> showSurpriseMeDialog(
  BuildContext context,
  List<Place> allPlaces,
) async {
  if (allPlaces.isEmpty) return;
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xCC12110F),
    builder: (context) => _SurpriseMeDialog(places: allPlaces),
  );
}

class _SurpriseMeDialog extends StatefulWidget {
  const _SurpriseMeDialog({required this.places});

  final List<Place> places;

  @override
  State<_SurpriseMeDialog> createState() => _SurpriseMeDialogState();
}

class _SurpriseMeDialogState extends State<_SurpriseMeDialog> {
  final math.Random _rng = math.Random();
  late Place _current;
  int _flipKey = 0;

  @override
  void initState() {
    super.initState();
    _current = widget.places[_rng.nextInt(widget.places.length)];
  }

  void _rollAnother() {
    HapticFeedback.mediumImpact();
    setState(() {
      _current = widget.places[_rng.nextInt(widget.places.length)];
      _flipKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: TweenAnimationBuilder<double>(
        key: ValueKey<int>(_flipKey),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          final angle = (1.0 - value.clamp(0.0, 1.0)) * (math.pi / 2);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: child,
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: palette.royalGold, width: 1.4),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Photo Hero + Ruban rareté
              SizedBox(
                height: 230,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    AppNetworkImage(
                      imageUrl: _current.heroImageUrl,
                      fallbackColor: _current.category.color,
                      fallbackIcon: _current.category.icon,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0x5512110F),
                            Colors.transparent,
                            Color(0xCC12110F),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _current.unesco
                              ? palette.royalGold
                              : palette.terracotta,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '★ ${_current.rarityLabel}',
                          style: AppTheme.monoMeta(
                            context,
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0x7712110F),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 14,
                      child: Text(
                        '${_current.city.toUpperCase()} • ${_current.department.name.toUpperCase()}',
                        style: AppTheme.monoMeta(
                          context,
                          color: const Color(0xFFE5B34A),
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _current.name,
                      style: AppTheme.editorialSerif(context, fontSize: 23),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current.shortDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _rollAnother,
                            icon: const Icon(Icons.casino_rounded, size: 18),
                            label: const Text('Autre pépite'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              context.push(
                                Routes.placeDetailPath(_current.id),
                                extra: _current,
                              );
                            },
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: const Text('Découvrir'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
