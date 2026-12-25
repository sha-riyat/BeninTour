import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import '../../domain/entities/passport_models.dart';
import '../controllers/passport_controller.dart';

/// Jeu photo culturel épuré « L'Œil du Bénin » (zéro badge « +15 XP » arcade).
Future<void> showBeninQuizDialog(
  BuildContext context,
  List<Place> places,
) async {
  final first = BeninQuizGenerator.generate(places);
  if (first == null) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.palette.scrim,
    builder: (_) => _BeninQuizSheet(places: places, initialQuestion: first),
  );
}

class _BeninQuizSheet extends ConsumerStatefulWidget {
  const _BeninQuizSheet({
    required this.places,
    required this.initialQuestion,
  });

  final List<Place> places;
  final QuizQuestion initialQuestion;

  @override
  ConsumerState<_BeninQuizSheet> createState() => _BeninQuizSheetState();
}

class _BeninQuizSheetState extends ConsumerState<_BeninQuizSheet> {
  late QuizQuestion _question;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _question = widget.initialQuestion;
  }

  void _pickOption(int idx) {
    if (_selectedIndex != null) return;
    final isCorrect = idx == _question.correctIndex;
    HapticFeedback.lightImpact();
    setState(() => _selectedIndex = idx);
    if (isCorrect) {
      ref.read(passportControllerProvider.notifier).recordQuizSuccess();
    }
  }

  void _nextQuestion() {
    final next = BeninQuizGenerator.generate(widget.places);
    if (next == null) return;
    setState(() {
      _question = next;
      _selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final answered = _selectedIndex != null;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPad + 20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.hairline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'L’Œil du Bénin',
                  style: AppTheme.headline(context, fontSize: 20),
                ),
                PressableScale(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: palette.canvasSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 1.65,
                child: AppNetworkImage(imageUrl: _question.place.heroImageUrl),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              _question.prompt,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            ...List<Widget>.generate(_question.options.length, (idx) {
              final option = _question.options[idx];
              final isTarget = idx == _question.correctIndex;
              final isPicked = idx == _selectedIndex;

              Color bg = palette.canvasSubtle;
              Color fg = palette.ink;
              IconData? icon;

              if (answered) {
                if (isTarget) {
                  bg = const Color(0xFF15803D).withValues(alpha: 0.14);
                  fg = const Color(0xFF15803D);
                  icon = Icons.check_rounded;
                } else if (isPicked) {
                  bg = palette.accentSoft;
                  fg = palette.accent;
                  icon = Icons.close_rounded;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PressableScale(
                  enabled: !answered,
                  pressedScale: 0.985,
                  onTap: () => _pickOption(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            option,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: fg),
                          ),
                        ),
                        if (icon != null) Icon(icon, size: 18, color: fg),
                      ],
                    ),
                  ),
                ),
              );
            }),

            if (answered) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                _question.funFact,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.inkSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PressableScale(
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push(
                          Routes.placeDetailPath(_question.place.id),
                          extra: _question.place,
                        );
                      },
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.canvasSubtle,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Voir la fiche',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PressableScale(
                      haptic: PressHaptic.light,
                      onTap: _nextQuestion,
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Suivante',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
