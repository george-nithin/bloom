import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../theme/bloom_theme.dart';

/// Attribution for the adapted educational illustrations shown in Bloom.
class IllustrationCreditsDialog extends StatelessWidget {
  const IllustrationCreditsDialog({super.key});

  static final Uri sourceUrl = Uri.parse('https://smart.servier.com/');
  static final Uri licenseUrl = Uri.parse(
    'https://creativecommons.org/licenses/by/4.0/',
  );

  Widget _creditLink(Uri uri) {
    return Link(
      uri: uri,
      target: LinkTarget.blank,
      builder: (context, followLink) => TextButton(
        onPressed: followLink,
        style: TextButton.styleFrom(
          foregroundColor: BloomColors.textDark,
          alignment: Alignment.centerLeft,
        ),
        child: Text(
          uri.toString(),
          style: const TextStyle(decoration: TextDecoration.underline),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Illustration Credits',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: BloomColors.textDark,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Selected educational illustrations are adapted from Servier '
              'Medical Art and licensed under Creative Commons Attribution '
              '4.0 International (CC BY 4.0).',
            ),
            _creditLink(sourceUrl),
            _creditLink(licenseUrl),
            const SizedBox(height: 12),
            const Text(
              'Adaptations include cropping, colour and background changes, '
              'and WebP conversion. Use of these illustrations does not imply '
              'endorsement of Bloom by Servier Medical Art.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
