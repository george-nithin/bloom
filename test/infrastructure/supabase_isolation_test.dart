import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Supabase initializes with isolated HTTP transport', () async {
    SharedPreferences.setMockInitialValues({});

    final requests = <String>[];

    final client = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');

      return http.Response(
        '{"code":"42501","message":"Unconfigured test endpoint","details":"Network access is blocked in tests","hint":"Configure an explicit test fixture"}',
        403,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    });

    addTearDown(client.close);

    final supabase = await Supabase.initialize(
      url: 'https://bloom-test.invalid',
      publishableKey: 'bloom-test-only-key',
      httpClient: client,
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
    );

    addTearDown(supabase.dispose);

    expect(supabase.isInitialized, isTrue);
    expect(supabase.client.auth.currentUser, isNull);
    expect(supabase.client.auth.currentSession, isNull);

    await expectLater(
      supabase.client.from('test_isolation_probe').select(),
      throwsA(isA<PostgrestException>()),
    );

    expect(requests, contains('GET /rest/v1/test_isolation_probe'));
  });
}
