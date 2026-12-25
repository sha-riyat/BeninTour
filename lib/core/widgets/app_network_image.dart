import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';

/// Image réseau plein cadre (`CachedNetworkImageProvider` v4 + User-Agent Wikimedia),
/// garantissant un remplissage 100 % bord-à-bord dans tous les ratios (portrait, carré, paysage).
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_outlined,
    this.width,
    this.height,
  });

  final String? imageUrl;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final resolvedW = width ?? double.infinity;
    final resolvedH = height ?? double.infinity;

    if (url == null || url.isEmpty) {
      return _NeutralPhotoPlaceholder(
        icon: fallbackIcon,
        width: resolvedW,
        height: resolvedH,
      );
    }

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        width: resolvedW,
        height: resolvedH,
        errorBuilder: (_, _, _) => _NeutralPhotoPlaceholder(
          icon: fallbackIcon,
          width: resolvedW,
          height: resolvedH,
        ),
      );
    }

    return Image(
      image: CachedNetworkImageProvider(
        url,
        headers: AppConstants.imageHeaders,
      ),
      fit: fit,
      width: resolvedW,
      height: resolvedH,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ...previousChildren,
                ?currentChild,
              ],
            );
          },
          child: frame != null
              ? SizedBox.expand(key: const ValueKey<String>('img'), child: child)
              : _ShimmerPulsePlaceholder(
                  key: const ValueKey<String>('shimmer'),
                  width: resolvedW,
                  height: resolvedH,
                ),
        );
      },
      errorBuilder: (_, _, _) => _NeutralPhotoPlaceholder(
        icon: fallbackIcon,
        width: resolvedW,
        height: resolvedH,
      ),
    );
  }
}

class _ShimmerPulsePlaceholder extends StatefulWidget {
  const _ShimmerPulsePlaceholder({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<_ShimmerPulsePlaceholder> createState() =>
      _ShimmerPulsePlaceholderState();
}

class _ShimmerPulsePlaceholderState extends State<_ShimmerPulsePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          color: Color.lerp(
            palette.canvasSubtle,
            palette.hairline,
            _controller.value * 0.65,
          ),
        );
      },
    );
  }
}

class _NeutralPhotoPlaceholder extends StatelessWidget {
  const _NeutralPhotoPlaceholder({
    required this.icon,
    this.width,
    this.height,
  });

  final IconData icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: width,
      height: height,
      color: palette.canvasSubtle,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 26,
        color: palette.inkTertiary.withValues(alpha: 0.55),
      ),
    );
  }
}
