import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';

/// Image réseau résiliente compatible `cached_network_image 4.x` (via `CachedNetworkImageProvider`)
/// avec User-Agent Wikimedia conforme, fondu fluide et fallback identitaire hors-ligne.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.fallbackColor,
    this.fallbackIcon = Icons.landscape_rounded,
    this.width,
    this.height,
  });

  final String? imageUrl;
  final BoxFit fit;
  final Color? fallbackColor;
  final IconData fallbackIcon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return _EditorialPlaceholder(
        color: fallbackColor ?? palette.surfaceVariant,
        icon: fallbackIcon,
        width: width,
        height: height,
      );
    }

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _EditorialPlaceholder(
          color: fallbackColor ?? palette.surfaceVariant,
          icon: fallbackIcon,
          width: width,
          height: height,
        ),
      );
    }

    return Image(
      image: CachedNetworkImageProvider(
        url,
        headers: AppConstants.imageHeaders,
      ),
      fit: fit,
      width: width,
      height: height,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOut,
          child: frame != null
              ? child
              : _EditorialPlaceholder(
                  color: fallbackColor ?? palette.surfaceVariant,
                  icon: fallbackIcon,
                  width: width,
                  height: height,
                  isLoading: true,
                ),
        );
      },
      errorBuilder: (_, _, _) => _EditorialPlaceholder(
        color: fallbackColor ?? palette.surfaceVariant,
        icon: fallbackIcon,
        width: width,
        height: height,
      ),
    );
  }
}

class _EditorialPlaceholder extends StatelessWidget {
  const _EditorialPlaceholder({
    required this.color,
    required this.icon,
    this.width,
    this.height,
    this.isLoading = false,
  });

  final Color color;
  final IconData icon;
  final double? width;
  final double? height;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            color.withValues(alpha: 0.25),
            palette.surfaceVariant,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: isLoading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.terracotta.withValues(alpha: 0.7),
              ),
            )
          : Icon(
              icon,
              size: 32,
              color: palette.inkMuted.withValues(alpha: 0.45),
            ),
    );
  }
}
