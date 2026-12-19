import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/auth/act_onboarding.dart';
import 'package:bloom/models/account_type.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ({
    BloomState bloom,
    PartnerState partner,
    CycleState cycle,
    PregnancyState pregnancy,
  }) buildState() {
    final bloom = BloomState();
    final cycle = CycleState();
    final pregnancy = PregnancyState();
    final partner = PartnerState();
    bloom.attachControllers(
      cycle: cycle,
      pregnancy: pregnancy,
      journal: JournalState(),
      partner: partner,
      yoga: YogaState(),
      assessment: AssessmentState(),
    );
    return (
      bloom: bloom,
      partner: partner,
      cycle: cycle,
      pregnancy: pregnancy,
    );
  }

  group('Account Selection (1-5)', () {
    testWidgets('1-4. UI explains both account types, starts with no implicit selection, and allows selecting Individual or Partner', (tester) async {
      final s = buildState();
      s.bloom.testAuthenticatedUserId = 'uid-new-1';
      s.bloom.testAuthenticatedUserEmail = 'new@example.com';
      Map<String, dynamic>? savedPayload;
      s.bloom.profileFetchOverride = (_) async => null;
      s.bloom.profileInsertOverride = (p) async => savedPayload = p;

      await tester.pumpWidget(
        ChangeNotifierProvider<BloomState>.value(
          value: s.bloom,
          child: const MaterialApp(home: AccountTypeSelectionScreen()),
        ),
      );

      expect(find.text('How would you like to use Bloom?'), findsOneWidget);
      expect(find.text('Individual'), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);
      expect(
        find.text('Track your cycle, pregnancy & daily wellness.'),
        findsOneWidget,
      );
      expect(
        find.text('Join with an invite code and support your partner.'),
        findsOneWidget,
      );

      // No implicit account type assigned
      expect(s.bloom.accountType, isNull);
      expect(find.text('Select an Account Type'), findsOneWidget);

      // Select Individual and confirm
      await tester.tap(find.text('Individual'));
      await tester.pump();
      expect(find.text('Confirm Individual Account'), findsOneWidget);

      final confirmBtn = find.text('Confirm Individual Account');
      await tester.ensureVisible(confirmBtn);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(confirmBtn);
      await tester.pump(const Duration(milliseconds: 100));

      expect(savedPayload?['account_type'], 'individual');
      expect(savedPayload?['id'], 'uid-new-1');
      expect(s.bloom.accountType, AccountType.individual);
    });

    test('5. Existing account with saved role skips account-type selection', () {
      final destIndividual = resolveAppDestination(
        isInitialized: true,
        isAuthenticated: true,
        isGuest: false,
        isProfileLoading: false,
        profileLoadError: null,
        accountType: AccountType.individual,
        hasCompletedOnboarding: true,
        isPartnerConnected: false,
      );
      final destPartnerConnected = resolveAppDestination(
        isInitialized: true,
        isAuthenticated: true,
        isGuest: false,
        isProfileLoading: false,
        profileLoadError: null,
        accountType: AccountType.partner,
        hasCompletedOnboarding: true,
        isPartnerConnected: true,
      );
      expect(destIndividual, AppRouteDestination.individualHome);
      expect(destPartnerConnected, AppRouteDestination.partnerHome);
    });
  });

  group('Individual Flow (6-9)', () {
    test('6-9. Individual selection persists to Supabase, routes to regular onboarding -> home without partner-code gate, and preserves code generation', () async {
      final s = buildState();
      s.bloom.testAuthenticatedUserId = 'uid-ind-1';
      s.bloom.testAuthenticatedUserEmail = 'ind@example.com';
      Map<String, dynamic>? inserted;
      s.bloom.profileFetchOverride = (_) async => null;
      s.bloom.profileInsertOverride = (p) async => inserted = p;

      final res = await s.bloom.assignAccountType(AccountType.individual);
      expect(res.ok, isTrue);
      expect(inserted?['account_type'], 'individual');
      expect(s.bloom.accountType, AccountType.individual);
      expect(s.bloom.hasCompletedOnboarding, isFalse);

      // Before Individual onboarding completes -> individualOnboarding (never partnerPairingRequired)
      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: false,
          profileLoadError: null,
          accountType: s.bloom.accountType,
          hasCompletedOnboarding: s.bloom.hasCompletedOnboarding,
          isPartnerConnected: s.partner.hasPartner,
        ),
        AppRouteDestination.individualOnboarding,
      );

      // After Individual onboarding completes -> individualHome
      s.bloom.completeOnboarding();
      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: false,
          profileLoadError: null,
          accountType: s.bloom.accountType,
          hasCompletedOnboarding: s.bloom.hasCompletedOnboarding,
          isPartnerConnected: s.partner.hasPartner,
        ),
        AppRouteDestination.individualHome,
      );

      // Individual users can generate a partner invitation code
      final code = await s.bloom.generatePartnerCode();
      expect(code.length, 6);
    });
  });

  group('Partner Flow (10-17)', () {
    test('10-12. Partner selection persists BEFORE pairing RPC; successful pairing routes to Partner home', () async {
      final s = buildState();
      final callOrder = <String>[];
      final cloudStore = <String, Map<String, dynamic>>{};

      s.bloom.testAuthenticatedUserId = 'uid-partner-1';
      s.bloom.testAuthenticatedUserEmail = 'partner@example.com';
      s.bloom.profileFetchOverride = (uid) async => cloudStore[uid];
      s.bloom.profileInsertOverride = (payload) async {
        callOrder.add('persist_partner_role');
        cloudStore[payload['id'] as String] = Map<String, dynamic>.from(payload);
      };
      s.partner.acceptPairingRpcOverride = (code) async {
        callOrder.add('accept_partner_pairing');
        // Verify partner role is already persisted in cloudStore before RPC runs
        expect(cloudStore['uid-partner-1']?['account_type'], 'partner');
        return {
          'ok': true,
          'pairing_id': 'pair-1',
          'partner_user_id': 'uid-ind-1',
          'pairing_code': code,
        };
      };

      final ok = await s.partner.completePartnerOnboarding('ABC234', 'Alex', 'Maya');
      expect(ok, isTrue);
      expect(callOrder, ['persist_partner_role', 'accept_partner_pairing']);
      expect(s.bloom.accountType, AccountType.partner);
      expect(s.partner.hasPartner, isTrue);

      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: false,
          profileLoadError: null,
          accountType: s.bloom.accountType,
          hasCompletedOnboarding: s.bloom.hasCompletedOnboarding,
          isPartnerConnected: s.partner.hasPartner,
        ),
        AppRouteDestination.partnerHome,
      );
    });

    test('13-17. Invalid, expired, and same-role codes display errors, do not mark onboarding complete, and keep Partner out of Partner home', () async {
      final s = buildState();
      final cloudStore = <String, Map<String, dynamic>>{};
      s.bloom.testAuthenticatedUserId = 'uid-partner-2';
      s.bloom.profileFetchOverride = (uid) async => cloudStore[uid];
      s.bloom.profileInsertOverride = (p) async => cloudStore[p['id'] as String] = p;

      for (final errMsg in [
        'Invalid or expired pairing code',
        'Pairing requires one Individual account and one Partner account.',
      ]) {
        s.partner.acceptPairingRpcOverride = (_) async => {
              'ok': false,
              'error': errMsg,
            };

        await expectLater(
          () => s.partner.completePartnerOnboarding('BAD999', 'Alex', 'Maya'),
          throwsA(predicate((e) => e.toString().contains(errMsg))),
        );
        expect(s.partner.lastPairingError, errMsg);
        // Account type remains partner, onboarding is NOT complete, Partner home is blocked
        expect(s.bloom.accountType, AccountType.partner);
        expect(s.bloom.hasCompletedOnboarding, isFalse);
        expect(s.partner.hasPartner, isFalse);
        expect(
          resolveAppDestination(
            isInitialized: true,
            isAuthenticated: true,
            isGuest: false,
            isProfileLoading: false,
            profileLoadError: null,
            accountType: s.bloom.accountType,
            hasCompletedOnboarding: s.bloom.hasCompletedOnboarding,
            isPartnerConnected: s.partner.hasPartner,
          ),
          AppRouteDestination.partnerPairingRequired,
        );
      }
    });
  });

  group('Permanent Account Type & Immutability (18-26)', () {
    test('18-23. Reinstall / cleared local data / another device restores permanent Individual and Partner roles from Supabase', () async {
      // Simulate reinstall / new device (empty SharedPreferences) for Individual
      SharedPreferences.setMockInitialValues({});
      final indState = buildState();
      indState.bloom.testAuthenticatedUserId = 'uid-ind-perm';
      indState.bloom.profileFetchOverride = (_) async => {
            'id': 'uid-ind-perm',
            'name': 'Demo User',
            'account_type': 'individual',
            'has_completed_onboarding': true,
          };
      await indState.bloom.refreshAccountProfile();
      expect(indState.bloom.accountType, AccountType.individual);
      expect(indState.bloom.hasCompletedOnboarding, isTrue);
      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: indState.bloom.isAccountTypeLoading,
          profileLoadError: indState.bloom.profileLoadError,
          accountType: indState.bloom.accountType,
          hasCompletedOnboarding: indState.bloom.hasCompletedOnboarding,
          isPartnerConnected: indState.partner.hasPartner,
        ),
        AppRouteDestination.individualHome,
      );

      // Simulate reinstall / new device for Partner (unconnected -> pairing screen, never role select)
      SharedPreferences.setMockInitialValues({});
      final partnerState = buildState();
      partnerState.bloom.testAuthenticatedUserId = 'uid-partner-perm';
      partnerState.bloom.profileFetchOverride = (_) async => {
            'id': 'uid-partner-perm',
            'name': 'Partner User',
            'account_type': 'partner',
            'has_completed_onboarding': false,
          };
      await partnerState.bloom.refreshAccountProfile();
      expect(partnerState.bloom.accountType, AccountType.partner);
      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: partnerState.bloom.isAccountTypeLoading,
          profileLoadError: partnerState.bloom.profileLoadError,
          accountType: partnerState.bloom.accountType,
          hasCompletedOnboarding: partnerState.bloom.hasCompletedOnboarding,
          isPartnerConnected: partnerState.partner.hasPartner,
        ),
        AppRouteDestination.partnerPairingRequired,
      );
    });

    test('24-26. Existing account cannot change role through onboarding; repeated same-role assignment is idempotent', () async {
      final s = buildState();
      var writeCount = 0;
      s.bloom.testAuthenticatedUserId = 'uid-immutable';
      s.bloom.profileFetchOverride = (_) async => {
            'id': 'uid-immutable',
            'account_type': 'individual',
            'has_completed_onboarding': true,
          };
      s.bloom.profileInsertOverride = (_) async => writeCount++;

      // Attempting to switch from Individual -> Partner is rejected with immutable conflict
      final conflict = await s.bloom.assignAccountType(AccountType.partner);
      expect(conflict.ok, isFalse);
      expect(conflict.isImmutableConflict, isTrue);
      expect(conflict.assignedType, AccountType.individual);
      expect(s.bloom.accountType, AccountType.individual);
      expect(writeCount, 0);

      // Repeated assignment of the same role ('individual') succeeds safely without rewriting
      final same = await s.bloom.assignAccountType(AccountType.individual);
      expect(same.ok, isTrue);
      expect(same.assignedType, AccountType.individual);
      expect(writeCount, 0);
    });
  });

  group('Account Isolation (27-30)', () {
    test('27-30. Switching between Individual and Partner and signing out clears cached roles cleanly', () async {
      final s = buildState();
      s.bloom.isolateCacheForUser('user-ind');
      s.bloom.applyCloudProfileSnapshot({
        'name': 'Individual A',
        'account_type': 'individual',
        'has_completed_onboarding': true,
      });
      expect(s.bloom.accountType, AccountType.individual);

      // Switch to Partner user -> previous Individual role cleared immediately
      s.bloom.isolateCacheForUser('user-partner');
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.isPartnerUser, isFalse);
      expect(s.bloom.hasCompletedOnboarding, isFalse);

      s.bloom.applyCloudProfileSnapshot({
        'name': 'Partner B',
        'account_type': 'partner',
      });
      expect(s.bloom.accountType, AccountType.partner);
      expect(s.bloom.isPartnerUser, isTrue);

      // Switch back to Individual user -> previous Partner role cleared
      s.bloom.isolateCacheForUser('user-ind-2');
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.isPartnerUser, isFalse);

      // Sign out clears user-specific cached state
      await s.bloom.signOut();
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.isPartnerUser, isFalse);
    });
  });

  group('Error Handling & Recovery (31-34)', () {
    test('31-34. Failed persistence does not complete onboarding and allows retry; network error on profile retrieval routes to profileRecovery instead of creating a new role', () async {
      final s = buildState();
      s.bloom.testAuthenticatedUserId = 'uid-err-1';

      // 32. Network failure during profile retrieval -> profileRecovery (never assigns a role)
      s.bloom.profileFetchOverride = (_) async => throw Exception('Network offline');
      await s.bloom.refreshAccountProfile();
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.profileLoadError, isNotNull);
      expect(
        resolveAppDestination(
          isInitialized: true,
          isAuthenticated: true,
          isGuest: false,
          isProfileLoading: false,
          profileLoadError: s.bloom.profileLoadError,
          accountType: s.bloom.accountType,
          hasCompletedOnboarding: s.bloom.hasCompletedOnboarding,
          isPartnerConnected: false,
        ),
        AppRouteDestination.profileRecovery,
      );

      // 31 & 34. Failed account-type persistence does not complete onboarding and allows safe retry
      s.bloom.profileFetchOverride = (_) async => null;
      s.bloom.profileInsertOverride = (_) async => throw Exception('DB timeout');
      final failRes = await s.bloom.assignAccountType(AccountType.individual);
      expect(failRes.ok, isFalse);
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.hasCompletedOnboarding, isFalse);

      // Retry succeeds
      Map<String, dynamic>? saved;
      s.bloom.profileInsertOverride = (p) async => saved = p;
      final retryRes = await s.bloom.assignAccountType(AccountType.individual);
      expect(retryRes.ok, isTrue);
      expect(saved?['account_type'], 'individual');
      expect(s.bloom.accountType, AccountType.individual);
    });

    test('Partner pairing is NOT attempted if profile persistence fails; profile sync & null/invalid role handling fail safely', () async {
      final s = buildState();
      s.bloom.testAuthenticatedUserId = 'uid-partner-fail';
      s.bloom.profileFetchOverride = (_) async => null;
      s.bloom.profileInsertOverride = (_) async => throw Exception('profiles upsert failed');

      var rpcCalled = false;
      s.partner.acceptPairingRpcOverride = (_) async {
        rpcCalled = true;
        return {'ok': true};
      };

      final ok = await s.partner.completePartnerOnboarding('ABC234', 'Alex', 'Maya');
      expect(ok, isFalse);
      expect(rpcCalled, isFalse);
      expect(s.bloom.accountType, isNull);
      expect(s.bloom.hasCompletedOnboarding, isFalse);

      // Profile sync payload omits account_type when unassigned
      final payloadUnassigned = s.bloom.buildProfileSyncPayload('uid-partner-fail');
      expect(payloadUnassigned.containsKey('account_type'), isFalse);

      // Null or invalid cloud account_type is NOT silently converted to individual
      s.bloom.applyCloudProfileSnapshot({'account_type': null});
      expect(s.bloom.accountType, isNull);
      s.bloom.applyCloudProfileSnapshot({'account_type': 'superuser'});
      expect(s.bloom.accountType, isNull);

      // Valid cloud account_type is restored and preserved against subsequent null/invalid snapshots
      s.bloom.applyCloudProfileSnapshot({'account_type': 'partner'});
      expect(s.bloom.accountType, AccountType.partner);
      expect(
        s.bloom.buildProfileSyncPayload('uid-partner-fail')['account_type'],
        'partner',
      );
      s.bloom.applyCloudProfileSnapshot({'account_type': 'invalid_value'});
      expect(s.bloom.accountType, AccountType.partner);
    });
  });
}
