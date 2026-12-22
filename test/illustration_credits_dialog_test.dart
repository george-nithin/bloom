import 'package:bloom/features/legal/illustration_credit_catalog.dart';
import 'package:bloom/features/legal/illustration_credits_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/link.dart';

void main() {
  test('all catalogue entries have exact source and license links', () {
    final uniqueEntries = <String>{};
    expect(illustrationCredits, isNotEmpty);
    for (final credit in illustrationCredits) {
      expect(credit.creator, isNotEmpty);
      expect(credit.title, isNotEmpty);
      expect(credit.articleTitle, isNotEmpty);
      expect(credit.adaptations, isNotEmpty);
      expect(Uri.parse(credit.sourceUrl).scheme, 'https');
      expect(Uri.parse(credit.licenseUrl).scheme, 'https');
      final licenseUrls = <String, String>{
        'CC BY 4.0': 'https://creativecommons.org/licenses/by/4.0/',
        'CC BY-SA 4.0': 'https://creativecommons.org/licenses/by-sa/4.0/',
        'CC BY 3.0 Unported': 'https://creativecommons.org/licenses/by/3.0/',
        'CC BY 2.0 Generic': 'https://creativecommons.org/licenses/by/2.0/',
        'Public Domain Mark 1.0': 'https://creativecommons.org/publicdomain/mark/1.0/',
      };
      expect(credit.licenseUrl, licenseUrls[credit.license]);
      if (credit.upstreamUrl != null) {
        expect(Uri.parse(credit.upstreamUrl!).scheme, 'https');
      }
      if (credit.policyUrl != null) {
        expect(Uri.parse(credit.policyUrl!).scheme, 'https');
      }
      if (credit.license.startsWith('CC BY-SA')) {
        expect(credit.adaptedArtworkUrl, isNotNull);
        final derivative = Uri.parse(credit.adaptedArtworkUrl!);
        expect(derivative.scheme, 'https');
        expect(derivative.path, contains('/storage/v1/object/public/'));
        expect(derivative.path, contains('bloom-cover-sa-'));
        expect(derivative.path, endsWith('.webp'));
        expect(derivative.hasQuery, isFalse);
      }
      expect(uniqueEntries.add('${credit.articleTitle}|${credit.sourceUrl}'),
          isTrue);
    }
    expect(
      illustrationCredits.map((credit) => credit.group),
      containsAll(<String>[
        'Servier Medical Art',
        'Database Center for Life Science (DBCLS)',
        'Blausen Medical',
        'National Cancer Institute (NCI)',
        'Independent medical illustrators',
        'Reactome',
        'SciDraw',
        'Institute for Reproductive Health (Georgetown)',
        'Gynuity Health Projects',
        'National Institute of Allergy and Infectious Diseases (NIAID)',
        'ShareAlike artwork',
        'Explorer’s Guide to Biology (Explore Biology)',
      ]),
    );
  });

  testWidgets('credits show source, license, and adaptations', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const IllustrationCreditsDialog(),
              ),
              child: const Text('Open credits'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open credits'));
    await tester.pumpAndSettle();

    expect(find.text('Illustration Credits'), findsOneWidget);
    expect(find.textContaining('Servier Medical Art and licensed'), findsOneWidget);
    expect(find.textContaining('CC BY 4.0'), findsOneWidget);
    expect(find.textContaining('WebP conversion'), findsOneWidget);
    expect(find.textContaining('does not imply endorsement'), findsOneWidget);

    final links = tester.widgetList<Link>(find.byType(Link));
    expect(
      links.map((link) => link.uri.toString()),
      containsAll(<String>[
        'https://smart.servier.com/',
        'https://creativecommons.org/licenses/by/4.0/',
      ]),
    );

    final dbcls = find.text('Database Center for Life Science (DBCLS)');
    await tester.ensureVisible(dbcls);
    await tester.tap(dbcls);
    await tester.pumpAndSettle();

    final first = illustrationCredits.firstWhere(
      (credit) => credit.group == 'Database Center for Life Science (DBCLS)',
    );
    final sourceTitle = find.text(first.title);
    await tester.ensureVisible(sourceTitle);
    expect(sourceTitle, findsOneWidget);
    expect(find.text('Creator: ${first.creator}'), findsWidgets);
    expect(
      tester.widgetList<Link>(find.byType(Link)).map((link) => link.uri.toString()),
      contains(first.sourceUrl),
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(IllustrationCreditsDialog), findsNothing);
  });
}
