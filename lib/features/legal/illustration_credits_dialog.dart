import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../theme/bloom_theme.dart';
import 'illustration_credit_catalog.dart';

/// Attribution for the adapted educational illustrations shown in Bloom.
class IllustrationCreditsDialog extends StatelessWidget {
  const IllustrationCreditsDialog({super.key});

  static final Uri sourceUrl = Uri.parse('https://smart.servier.com/');
  static final Uri licenseUrl = Uri.parse(
    'https://creativecommons.org/licenses/by/4.0/',
  );

  Widget _creditLink(Uri uri, {String? label}) {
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
          label ?? uri.toString(),
          style: const TextStyle(decoration: TextDecoration.underline),
        ),
      ),
    );
  }

  Widget _creditEntry(IllustrationCredit credit) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            credit.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text('For: ${credit.articleTitle}'),
          const SizedBox(height: 6),
          Text('Creator: ${credit.creator}'),
          _creditLink(Uri.parse(credit.sourceUrl), label: 'Source artwork'),
          _creditLink(Uri.parse(credit.licenseUrl), label: credit.license),
          if (credit.upstreamUrl != null)
            _creditLink(
              Uri.parse(credit.upstreamUrl!),
              label: credit.upstreamLabel ?? 'Original source',
            ),
          if (credit.policyUrl != null)
            _creditLink(
              Uri.parse(credit.policyUrl!),
              label: 'Illustration reuse policy',
            ),
          Text('Changes: ${credit.adaptations}'),
          if (credit.adaptedArtworkUrl != null) ...[
            Text(
              'The standalone adapted artwork is available under '
              '${credit.license}.',
            ),
            _creditLink(
              Uri.parse(credit.adaptedArtworkUrl!),
              label: 'Open or download adapted artwork',
            ),
          ],
          const Divider(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<IllustrationCredit>>{};
    for (final credit in illustrationCredits) {
      groups.putIfAbsent(credit.group, () => []).add(credit);
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Illustration Credits',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: BloomColors.textDark,
        ),
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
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
                'and WebP conversion. Use of illustrations does not imply '
                'endorsement of Bloom by their creators or agencies.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Individual artwork credits are listed below, including '
                'creator, source, applicable license or public-domain status, '
                'and changes. Illustrations may vary by content version.',
              ),
              const SizedBox(height: 8),
              for (final group in groups.entries)
                ExpansionTile(
                  key: ValueKey(group.key),
                  title: Text(group.key),
                  subtitle: Text('${group.value.length} artwork credits'),
                  children: [
                    for (final credit in group.value) _creditEntry(credit),
                  ],
                ),
            ],
          ),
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
