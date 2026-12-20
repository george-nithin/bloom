import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Layer 2 — Transparent illustration renderer for Daily Stories v2.
///
/// Loads transparent WebP/PNG illustrations independently of educational text,
/// preserves aspect ratio and alpha channel, avoids full-screen loading
/// indicators or layout jumps, and degrades gracefully when URLs are missing
/// or fail to download.
class StoryIllustration extends StatelessWidget {
  final String? imageUrl;
  final String? altText;
  final Alignment alignment;
  final double scale;
  final BoxFit fit;
  final Color accentColor;
  final int maxDecodeDimension;
  final bool showSubtlePlaceholder;

  const StoryIllustration({
    super.key,
    required this.imageUrl,
    this.altText,
    this.alignment = Alignment.center,
    this.scale = 1.0,
    this.fit = BoxFit.contain,
    this.accentColor = Colors.white,
    this.maxDecodeDimension = 900,
    this.showSubtlePlaceholder = false,
  });

  /// Best-effort prefetch of upcoming transparent illustrations into disk/memory cache.
  static Future<void> prefetchUrls(
    BuildContext context,
    Iterable<String?> urls, {
    int maxCount = 2,
  }) async {
    var count = 0;
    for (final raw in urls) {
      if (count >= maxCount) break;
      final url = raw?.trim();
      if (url == null || url.isEmpty) continue;
      if (!url.startsWith('http://') && !url.startsWith('https://')) continue;
      count++;
      try {
        await precacheImage(
          CachedNetworkImageProvider(url),
          context,
        );
      } catch (_) {
        // Prefetch failures are non-fatal; story navigation never depends on images.
      }
    }
  }

  bool get _hasValidUrl {
    final trimmed = imageUrl?.trim();
    return trimmed != null && trimmed.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasValidUrl) {
      return _buildGracefulFallback();
    }

    final url = imageUrl!.trim();
    final safeScale = scale.clamp(0.4, 2.5);

    Widget imageWidget;
    if (url.startsWith('assets/')) {
      imageWidget = Image.asset(
        url,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _buildGracefulFallback(),
      );
    } else {
      imageWidget = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        alignment: alignment,
        memCacheWidth: maxDecodeDimension,
        fadeInDuration: const Duration(milliseconds: 220),
        fadeOutDuration: const Duration(milliseconds: 120),
        placeholder: (_, __) => _buildLoadingGhost(),
        errorWidget: (_, __, ___) => _buildGracefulFallback(),
      );
    }

    if (safeScale != 1.0) {
      imageWidget = Transform.scale(
        scale: safeScale,
        alignment: alignment,
        child: imageWidget,
      );
    }

    return Semantics(
      label: (altText ?? '').trim().isNotEmpty ? altText!.trim() : null,
      image: true,
      excludeSemantics: (altText ?? '').trim().isEmpty,
      child: Align(
        alignment: alignment,
        child: imageWidget,
      ),
    );
  }

  Widget _buildLoadingGhost() {
    if (!showSubtlePlaceholder) {
      return const SizedBox.expand();
    }
    return Center(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accentColor.withValues(alpha: 0.12),
        ),
      ),
    );
  }

  Widget _buildGracefulFallback() {
    // Non-blocking, zero-clutter empty box so native background & educational
    // content shine without error icons or layout jumps.
    return Semantics(
      label: (altText ?? '').trim().isNotEmpty ? altText!.trim() : null,
      child: const SizedBox.expand(),
    );
  }
}
