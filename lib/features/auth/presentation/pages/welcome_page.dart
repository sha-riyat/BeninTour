import 'package:benin_tour/core/config/app_config.dart';
import 'package:benin_tour/core/routing/app_router.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';
import 'package:benin_tour/features/auth/presentation/widgets/social_login_buttons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:video_player/video_player.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  late final VideoPlayerController _videoController;
  bool _videoReady = false;
  bool _hasScheduledNavigation = false;

  @override
  void initState() {
    super.initState();
    _videoController =
        VideoPlayerController.asset('assets/video/vidloginscreen.mp4')
          ..setLooping(true)
          ..initialize().then((_) {
            setState(() => _videoReady = true);
            _videoController.play();
          });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);

    if (authState.status == AuthStatus.authenticated &&
        !_hasScheduledNavigation) {
      _hasScheduledNavigation = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.go(Routes.explore);
      });
    } else if (authState.status != AuthStatus.authenticated &&
        _hasScheduledNavigation) {
      _hasScheduledNavigation = false;
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (_videoReady)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController.value.size.width,
                height: _videoController.value.size.height,
                child: VideoPlayer(_videoController),
              ),
            )
          else
            Container(color: AppConfig.backgroundDark),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  const Color(0x88041018),
                  const Color(0x66041018),
                  const Color(0x33041018),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: SafeArea(
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Mi kwabô',
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Votre voyage au cœur du Bénin commence ici',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SocialLoginButtons(
                    isLoading: authState.isLoading,
                    onGooglePressed: authController.signInWithGoogle,
                    onFacebookPressed: authController.signInWithFacebook,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () async {
                      await authController.continueAsGuest();
                      if (!context.mounted) return;
                      context.go(Routes.explore);
                    },
                    child: const Text(
                      'Continuer sans se connecter',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  if (authState.errorMessage != null)
                    Text(
                      authState.errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
