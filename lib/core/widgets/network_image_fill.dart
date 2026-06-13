import 'package:flutter/material.dart';

class NetworkImageFill extends StatelessWidget {
  const NetworkImageFill({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.backgroundColor,
  });

  final String url;

  /// How the image fills its box. Defaults to [BoxFit.cover]; use
  /// [BoxFit.contain] for low-resolution art that shouldn't be cropped/zoomed.
  final BoxFit fit;

  /// Which part of the image stays visible when [fit] crops it. A negative
  /// y (towards the top) shows more of the image's top.
  final AlignmentGeometry alignment;

  /// Painted behind the image — fills the letterbox gaps when [fit] is
  /// [BoxFit.contain]. Defaults to transparent.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url.trim();
    if (imageUrl.isEmpty) {
      return const _NetworkImageFallback();
    }

    final image = Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => const _NetworkImageFallback(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _NetworkImageLoading();
      },
    );

    if (backgroundColor == null) return image;
    return ColoredBox(color: backgroundColor!, child: image);
  }
}

class _NetworkImageLoading extends StatelessWidget {
  const _NetworkImageLoading();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF23232A), Color(0xFF17171B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _NetworkImageFallback extends StatelessWidget {
  const _NetworkImageFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4B2350), Color(0xFF0C4770)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Color(0x66FFFFFF),
          size: 34,
        ),
      ),
    );
  }
}
