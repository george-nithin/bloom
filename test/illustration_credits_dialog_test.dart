import 'package:bloom/features/legal/illustration_credits_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/link.dart';

void main() {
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

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(IllustrationCreditsDialog), findsNothing);
  });
}
