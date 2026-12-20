import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Backward-compatible renderer for Version 1 (legacy) full-screen image stories.
class LegacyStoryRenderer extends StatelessWidget {
  final String imageUrl;

  const LegacyStoryRenderer({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        errorWidget: (context, url, error) => const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.white70, size: 36),
        ),
      ),
    );
  }
}
