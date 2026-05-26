import 'package:flutter/material.dart';

class NetworkImageFill extends StatelessWidget {
  const NetworkImageFill({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url.trim();
    if (imageUrl.isEmpty) {
      return const _NetworkImageFallback();
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => const _NetworkImageFallback(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _NetworkImageLoading();
      },
    );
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
