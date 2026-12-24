import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  VideoPlayerController? _videoController;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final controller = VideoPlayerController.asset(
        'assets/video/vidloginscreen.mp4',
      );
      _videoController = controller;
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.initialize();
      if (!mounted) return;
      setState(() => _videoReady = true);
      await controller.play();
    } catch (_) {
      // Fallback visuel chaleureux si la vidéo ne peut pas être décodée
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final palette = context.palette;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1412),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (_videoReady && _videoController != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            )
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Color(0xFF173B2E),
                    Color(0xFF12110F),
                    Color(0xFF5A2A1A),
                  ],
                ),
              ),
            ),

          // Scrim cinématique asymétrique pour une lisibilité éditoriale parfaite
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.45, 0.78, 1.0],
                colors: <Color>[
                  Color(0x88100E0C),
                  Color(0x28100E0C),
                  Color(0xB3100E0C),
                  Color(0xF0100E0C),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // En-tête micro-éditorial
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Text(
                          'BENIN TOUR • 12 DÉPARTEMENTS',
                          style: AppTheme.monoMeta(
                            context,
                            color: const Color(0xFFF5F0E6),
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Text(
                        '101 SITES',
                        style: AppTheme.monoMeta(
                          context,
                          color: palette.royalGold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Salutation authentique en Fon
                  Text(
                    'MI KWABÔ • BIENVENUE AU BÉNIN',
                    style: AppTheme.monoMeta(
                      context,
                      color: const Color(0xFFE5B34A),
                      fontSize: 11,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Titre Display Serif avec accent italique (inspiration Savee/Cosmos)
                  RichText(
                    text: TextSpan(
                      style: AppTheme.editorialSerif(
                        context,
                        fontSize: 44,
                        color: const Color(0xFFF5F0E6),
                        height: 1.06,
                      ),
                      children: <TextSpan>[
                        const TextSpan(text: 'Le Bénin,\n'),
                        TextSpan(
                          text: 'autrement.',
                          style: AppTheme.editorialSerif(
                            context,
                            fontSize: 44,
                            fontStyle: FontStyle.italic,
                            color: const Color(0xFFE8A86C),
                            height: 1.06,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Des palais royaux d’Abomey aux chutes de Tanougou, collectionne les 12 tampons du pays et explore 101 trésors hors-ligne.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFF5F0E6).withValues(alpha: 0.88),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // CTA Principal — Google uniquement (zéro Facebook)
                  _GoogleGlassButton(
                    isLoading: session.isLoading,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      controller.signInWithGoogle();
                    },
                  ),
                  const SizedBox(height: 14),

                  // Mode Invité 100 % fonctionnel
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFF5F0E6),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: session.isLoading
                          ? null
                          : () async {
                              HapticFeedback.selectionClick();
                              await controller.continueAsGuest();
                              if (!context.mounted) return;
                              context.go(Routes.explore);
                            },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            'Explorer sans compte',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: const Color(0xFFF5F0E6)),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Color(0xFFE5B34A),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (session.errorMessage != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC63D2F).withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE07A54).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        session.errorMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFF5F0E6),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleGlassButton extends StatelessWidget {
  const _GoogleGlassButton({
    required this.onPressed,
    required this.isLoading,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: const Color(0xFFF5F0E6),
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Color(0xFF161412),
                        ),
                      )
                    else
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xFF161412),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'G',
                          style: TextStyle(
                            color: Color(0xFFF5F0E6),
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    Text(
                      isLoading
                          ? 'Connexion en cours…'
                          : 'Continuer avec Google',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: const Color(0xFF161412),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
