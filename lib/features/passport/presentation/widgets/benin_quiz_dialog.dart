import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/app_network_image.dart';
import 'package:benin_tour/features/places/domain/entities/place.dart';
import '../../domain/entities/passport_models.dart';
import '../controllers/passport_controller.dart';

/// Mini-Quiz culturel interactif « Connais-tu le Bénin ? » (+15 XP par bonne réponse).
Future<void> showBeninQuizDialog(
  BuildContext context,
  List<Place> places,
) async {
  final first = BeninQuizGenerator.generate(places);
  if (first == null) return;
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xCC12110F),
    builder: (_) => _BeninQuizDialog(places: places, initialQuestion: first),
  );
}

class _BeninQuizDialog extends ConsumerStatefulWidget {
  const _BeninQuizDialog({
    required this.places,
    required this.initialQuestion,
  });

  final List<Place> places;
  final QuizQuestion initialQuestion;

  @override
  ConsumerState<_BeninQuizDialog> createState() => _BeninQuizDialogState();
}

class _BeninQuizDialogState extends ConsumerState<_BeninQuizDialog> {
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
    HapticFeedback.mediumImpact();
    setState(() => _selectedIndex = idx);
    if (isCorrect) {
      ref.read(passportControllerProvider.notifier).recordQuizSuccess();
    }
  }

  void _nextQuestion() {
    final next = BeninQuizGenerator.generate(widget.places);
    if (next == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _question = next;
      _selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final answered = _selectedIndex != null;
    final isCorrect = _selectedIndex == _question.correctIndex;

    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: palette.hairline),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 185,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  AppNetworkImage(
                    imageUrl: _question.place.heroImageUrl,
                    fallbackColor: _question.place.category.color,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Color(0x6612110F), Colors.transparent],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: palette.forest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'QUIZ CULTUREL • +15 XP',
                        style: AppTheme.monoMeta(
                          context,
                          color: const Color(0xFFE5B34A),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0x7712110F),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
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
                    _question.prompt,
                    style: AppTheme.editorialSerif(context, fontSize: 20),
                  ),
                  const SizedBox(height: 14),

                  ...List<Widget>.generate(_question.options.length, (idx) {
                    final option = _question.options[idx];
                    Color borderColor = palette.hairline;
                    Color bg = palette.surfaceVariant;
                    IconData? trailingIcon;

                    if (answered) {
                      if (idx == _question.correctIndex) {
                        borderColor = const Color(0xFF2E9A6E);
                        bg = const Color(0xFF2E9A6E).withValues(alpha: 0.16);
                        trailingIcon = Icons.check_circle_rounded;
                      } else if (idx == _selectedIndex) {
                        borderColor = const Color(0xFFC63D2F);
                        bg = const Color(0xFFC63D2F).withValues(alpha: 0.16);
                        trailingIcon = Icons.cancel_rounded;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => _pickOption(idx),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor, width: 1.2),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  option,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              if (trailingIcon != null)
                                Icon(
                                  trailingIcon,
                                  size: 20,
                                  color: borderColor,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  if (answered) ...<Widget>[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (isCorrect
                                ? const Color(0xFF2E9A6E)
                                : palette.terracotta)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            isCorrect
                                ? 'Magnifique ! +15 XP gagnés'
                                : 'Presque ! Découvre ce site :',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: isCorrect
                                      ? const Color(0xFF2E9A6E)
                                      : palette.terracotta,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _question.funFact,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: palette.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              context.push(
                                Routes.placeDetailPath(_question.place.id),
                                extra: _question.place,
                              );
                            },
                            child: const Text('Voir la fiche'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: _nextQuestion,
                            child: const Text('Question suivante'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
