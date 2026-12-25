import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import 'package:benin_tour/core/routing/routes.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';
import 'package:benin_tour/features/auth/domain/entities/auth_session.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import '../widgets/google_color_logo.dart';

/// Ouverture vidéo cinéma systématique à chaque lancement à froid :
/// - ~92 % de vidéo libre (zéro titre lourd, zéro paragraphe, zéro mur noir)
/// - Son actif avec fondu d'entrée (700 ms) et fondu de sortie soyeux (320 ms)
/// - Pastille égaliseur animée + anneau fin de progression en haut à gauche
/// - Capsule « Entrer → » symétrique en haut à droite
/// - Piste en verre dépoli « Glisser pour se connecter » avec le G Google 4 couleurs en bas
/// - Tap au centre de la vidéo pour masquer/afficher l'interface et admirer l'image à 100 %
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  bool _isMuted = false;
  bool _chromeVisible = true;
  bool _isTransitioningOut = false;
  int _volumeRampGeneration = 0;

  late final AnimationController _eqController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initVideoWithAudioFadeIn();
  }

  Future<void> _initVideoWithAudioFadeIn() async {
    try {
      final controller = VideoPlayerController.asset(
        'assets/video/vidloginscreen.mp4',
      );
      _videoController = controller;
      await controller.setLooping(true);
      await controller.setVolume(0.0);
      await controller.initialize();
      if (!mounted) return;
      setState(() => _videoReady = true);
      await controller.play();
      // Fondu d'entrée doux (0.0 -> 1.0 en 700 ms)
      unawaited(_rampVolumeTo(1.0, durationMs: 700));
    } catch (_) {
      // Fallback visuel sobre si le décodeur vidéo est indisponible
    }
  }

  Future<void> _rampVolumeTo(double target, {required int durationMs}) async {
    final controller = _videoController;
    if (controller == null || !_videoReady) return;

    final gen = ++_volumeRampGeneration;
    final start = controller.value.volume;
    const steps = 12;
    final stepDelay = math.max(10, durationMs ~/ steps);

    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(Duration(milliseconds: stepDelay));
      if (!mounted || gen != _volumeRampGeneration) return;
      final t = i / steps;
      final eased = Curves.easeInOut.transform(t);
      final v = (start + (target - start) * eased).clamp(0.0, 1.0);
      try {
        await controller.setVolume(v);
      } catch (_) {
        return;
      }
    }
  }

  void _toggleMute() {
    final nextMuted = !_isMuted;
    setState(() => _isMuted = nextMuted);
    unawaited(_rampVolumeTo(nextMuted ? 0.0 : 1.0, durationMs: 220));
  }

  void _toggleCinemaMode() {
    HapticFeedback.selectionClick();
    setState(() => _chromeVisible = !_chromeVisible);
  }

  Future<void> _fadeOutAudioAndStop() async {
    if (_videoController == null || !_videoReady) return;
    if (!_isMuted) {
      await _rampVolumeTo(0.0, durationMs: 320);
    }
    try {
      await _videoController?.pause();
    } catch (_) {}
  }

  Future<void> _handleEnterFreely() async {
    if (_isTransitioningOut) return;
    _isTransitioningOut = true;
    await _fadeOutAudioAndStop();
    if (!mounted) return;
    ref.read(authControllerProvider.notifier).enterAppFreely();
    context.go(Routes.explore);
  }

  Future<bool> _handleSlideCompleted(AuthSession session) async {
    if (_isTransitioningOut) return false;
    final authNotifier = ref.read(authControllerProvider.notifier);

    // Si déjà connecté avec Google au lancement à froid : entrée fluide directe
    if (session is AuthAuthenticated) {
      _isTransitioningOut = true;
      await _fadeOutAudioAndStop();
      if (!mounted) return true;
      authNotifier.enterAppFreely();
      context.go(Routes.explore);
      return true;
    }

    // Baisse momentanément la musique pendant la feuille système Google OAuth
    final wasUnmuted = !_isMuted;
    if (wasUnmuted) {
      unawaited(_rampVolumeTo(0.18, durationMs: 180));
    }

    final ok = await authNotifier.signInWithGoogle();
    if (!mounted) return ok;

    if (ok) {
      _isTransitioningOut = true;
      try {
        await _videoController?.setVolume(0.0);
        await _videoController?.pause();
      } catch (_) {}
      if (mounted) {
        context.go(Routes.explore);
      }
      return true;
    }

    // Annulé : remonte le son en douceur pour continuer à profiter de la vidéo
    if (wasUnmuted && !_isMuted) {
      unawaited(_rampVolumeTo(1.0, durationMs: 280));
    }
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _videoController;
    if (controller == null || !_videoReady || _isTransitioningOut) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.pause();
    } else if (state == AppLifecycleState.resumed) {
      controller.play();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _volumeRampGeneration++;
    _eqController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    final isAlreadySignedIn = session is AuthAuthenticated;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF070A08),
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // 1. Vidéo plein cadre 100 % bord-à-bord
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleCinemaMode,
              child: Stack(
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
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0xFF0F1A15),
                            Color(0xFF070A08),
                          ],
                        ),
                      ),
                    ),

                  // Micro-plume périphérique ultra-légère uniquement sur les 110 derniers px
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 240),
                        opacity: _chromeVisible ? 1.0 : 0.0,
                        child: Container(
                          height: 120,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Color(0x00000000),
                                Color(0x3D000000),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Chrome minimaliste symétrique (masquable au tap pour immersion 100 %)
            SafeArea(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                opacity: _chromeVisible ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !_chromeVisible,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(
                      children: <Widget>[
                        // Haut symétrique : Égaliseur audio + anneau progression (gauche) ↔ Entrer → (droite)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            _AnimatedAudioProgressOrb(
                              controller: _videoController,
                              eqAnimation: _eqController,
                              isMuted: _isMuted,
                              onTap: _toggleMute,
                            ),
                            PressableScale(
                              pressedScale: 0.93,
                              haptic: PressHaptic.light,
                              enabled: !session.isLoading,
                              onTap: _handleEnterFreely,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 18,
                                    sigmaY: 18,
                                  ),
                                  child: Container(
                                    height: 38,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x52101216),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.22,
                                        ),
                                        width: 0.85,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        const Text(
                                          'Entrer',
                                          style: TextStyle(
                                            fontFamily: 'PlusJakartaSans',
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.15,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 15.5,
                                          color: Colors.white.withValues(
                                            alpha: 0.88,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        if (session.errorMessage != null) ...<Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x66101216),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: Text(
                                  session.errorMessage!,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Bas : UNIQUEMENT le Slider en verre dépoli avec le G Google 4 couleurs
                        GoogleSlideToSignIn(
                          label: isAlreadySignedIn
                              ? 'Glisser pour entrer'
                              : 'Glisser pour se connecter',
                          avatarUrl: isAlreadySignedIn
                              ? session.user?.photoUrl
                              : null,
                          isLoading: session.isLoading,
                          onCompleted: () => _handleSlideCompleted(session),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastille ronde 38×38 px en verre dépoli combinant :
/// - un anneau extérieur ultra-fin (1.5 px) traçant la progression de la boucle vidéo
/// - 3 barres d'égaliseur oscillant organiquement quand le son est actif (ou icône muet)
class _AnimatedAudioProgressOrb extends StatelessWidget {
  const _AnimatedAudioProgressOrb({
    required this.controller,
    required this.eqAnimation,
    required this.isMuted,
    required this.onTap,
  });

  final VideoPlayerController? controller;
  final Animation<double> eqAnimation;
  final bool isMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vc = controller;

    return PressableScale(
      pressedScale: 0.90,
      haptic: PressHaptic.selection,
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0x52101216),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: 0.8,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: isMuted
                        ? Icon(
                            Icons.volume_off_rounded,
                            key: const ValueKey<String>('muted'),
                            size: 17,
                            color: Colors.white.withValues(alpha: 0.78),
                          )
                        : AnimatedBuilder(
                            key: const ValueKey<String>('unmuted'),
                            animation: eqAnimation,
                            builder: (context, _) {
                              final phase = eqAnimation.value * 2 * math.pi;
                              final h1 =
                                  6.0 + 6.5 * (0.5 + 0.5 * math.sin(phase));
                              final h2 =
                                  6.5 +
                                  8.0 * (0.5 + 0.5 * math.sin(phase + 1.9));
                              final h3 =
                                  5.5 +
                                  6.5 * (0.5 + 0.5 * math.sin(phase + 3.7));
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  _EqBar(height: h1),
                                  const SizedBox(width: 2.3),
                                  _EqBar(height: h2),
                                  const SizedBox(width: 2.3),
                                  _EqBar(height: h3),
                                ],
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),

            // Anneau circulaire fin de progression de la vidéo
            if (vc != null)
              IgnorePointer(
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: vc,
                  builder: (context, value, _) {
                    final totalMs = value.duration.inMilliseconds;
                    final posMs = value.position.inMilliseconds;
                    final progress = totalMs > 0
                        ? (posMs / totalMs).clamp(0.0, 1.0)
                        : 0.0;
                    return CustomPaint(
                      size: const Size(38, 38),
                      painter: _ProgressRingPainter(progress: progress),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EqBar extends StatelessWidget {
  const _EqBar({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.2,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect.deflate(0.7),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      (oldDelegate.progress - progress).abs() > 0.005;
}
