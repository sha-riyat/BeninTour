import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:benin_tour/core/config/app_config.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({
    super.key,
    required this.onGooglePressed,
    required this.onFacebookPressed,
    this.isLoading = false,
  });

  final VoidCallback onGooglePressed;
  final VoidCallback onFacebookPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _GlassButton(
          label: 'Google',
          iconData: Icons.g_mobiledata,
          onPressed: isLoading ? null : onGooglePressed,
        ),
        const SizedBox(height: 16),
        _GlassButton(
          label: 'Facebook',
          iconData: Icons.facebook,
          onPressed: isLoading ? null : onFacebookPressed,
        ),
      ],
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.label,
    required this.iconData,
    this.onPressed,
  });

  final String label;
  final IconData iconData;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConfig.defaultRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(AppConfig.defaultRadius),
              border: Border.all(color: AppConfig.glassBorderColor, width: 1.2),
            ),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                textStyle: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              onPressed: onPressed,
              icon: Icon(iconData, size: 22),
              label: Text('Continuer avec $label'),
            ),
          ),
        ),
      ),
    );
  }
}
