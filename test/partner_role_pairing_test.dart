import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/state/partner_state.dart';

void main() {
  group('Partner Pairing Strict Role Separation', () {
    test('Individual user CANNOT enter another Individual user\'s code', () {
      final error = PartnerState.validatePairingRoles(
        currentUserIsPartner: false,
        codeCreatorIsPartner: false,
      );
      expect(error, isNotNull);
      expect(error, contains('another individual account'));
    });

    test('Individual user CAN enter a Partner account\'s code', () {
      final error = PartnerState.validatePairingRoles(
        currentUserIsPartner: false,
        codeCreatorIsPartner: true,
      );
      expect(error, isNull);
    });

    test('Partner user CANNOT enter another Partner account\'s code', () {
      final error = PartnerState.validatePairingRoles(
        currentUserIsPartner: true,
        codeCreatorIsPartner: true,
      );
      expect(error, isNotNull);
      expect(error, contains('another partner account'));
    });

    test('Partner user CAN enter an Individual user\'s code', () {
      final error = PartnerState.validatePairingRoles(
        currentUserIsPartner: true,
        codeCreatorIsPartner: false,
      );
      expect(error, isNull);
    });
  });
}
