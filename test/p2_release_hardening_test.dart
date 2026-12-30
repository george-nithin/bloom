import 'package:bloom/services/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('P2-30 AppUpdateService store URL allowlist', () {
    test('allows official HTTPS Google Play and Apple App Store URLs', () {
      expect(
        AppUpdateService.isAllowedStoreUrl(
          'https://play.google.com/store/apps/details?id=com.bloom.app.bloom',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isAllowedStoreUrl(
          'https://apps.apple.com/app/id1234567890',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isAllowedStoreUrl(
          'https://itunes.apple.com/app/id1234567890',
        ),
        isTrue,
      );
    });

    test('blocks non-HTTPS or non-store arbitrary URLs', () {
      expect(
        AppUpdateService.isAllowedStoreUrl(
          'http://play.google.com/store/apps/details?id=com.bloom.app.bloom',
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isAllowedStoreUrl('https://evil.example.com/apk'),
        isFalse,
      );
      expect(
        AppUpdateService.isAllowedStoreUrl('javascript:alert(1)'),
        isFalse,
      );
      expect(AppUpdateService.isAllowedStoreUrl(''), isFalse);
    });
  });
}
