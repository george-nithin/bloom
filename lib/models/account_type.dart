/// Authoritative account types supported by Bloom.
///
/// Every authenticated Supabase account must explicitly select exactly one
/// account type during initial onboarding. No default account type is ever
/// assigned implicitly.
enum AccountType {
  individual('individual'),
  partner('partner');

  final String value;
  const AccountType(this.value);

  /// Parses an authoritative string value (`'individual'` or `'partner'`).
  /// Returns `null` for null, empty, or unrecognized values — never defaults.
  static AccountType? fromString(String? raw) {
    if (raw == null) return null;
    switch (raw.trim().toLowerCase()) {
      case 'individual':
        return AccountType.individual;
      case 'partner':
        return AccountType.partner;
      default:
        return null;
    }
  }
}

/// Outcome of an explicit account-type assignment request.
class AccountTypeAssignmentResult {
  final bool ok;
  final AccountType? assignedType;
  final bool isImmutableConflict;
  final String? error;

  const AccountTypeAssignmentResult._({
    required this.ok,
    this.assignedType,
    this.isImmutableConflict = false,
    this.error,
  });

  const AccountTypeAssignmentResult.success(AccountType type)
      : this._(ok: true, assignedType: type);

  const AccountTypeAssignmentResult.immutableConflict(AccountType existing)
      : this._(
          ok: false,
          assignedType: existing,
          isImmutableConflict: true,
          error:
              'Your account is already permanently registered as ${existing == AccountType.individual ? "Individual" : "Partner"} and cannot be changed.',
        );

  const AccountTypeAssignmentResult.failure(String message)
      : this._(ok: false, error: message);
}

/// Centralized top-level application route destinations.
enum AppRouteDestination {
  loading,
  login,
  profileRecovery,
  accountTypeSelection,
  individualOnboarding,
  individualHome,
  partnerPairingRequired,
  partnerHome,
}

/// Single authoritative routing decision for Bloom across registration,
/// onboarding, login, restart, reinstall, session restoration, and account
/// switching.
AppRouteDestination resolveAppDestination({
  required bool isInitialized,
  required bool isAuthenticated,
  required bool isGuest,
  required bool isProfileLoading,
  required String? profileLoadError,
  required AccountType? accountType,
  required bool hasCompletedOnboarding,
  required bool isPartnerConnected,
}) {
  if (!isInitialized) {
    return AppRouteDestination.loading;
  }

  if (!isAuthenticated && !isGuest) {
    return AppRouteDestination.login;
  }

  if (isAuthenticated && isProfileLoading) {
    return AppRouteDestination.loading;
  }

  // Network/server failure during profile retrieval must NEVER silently create
  // or default an account type; route to explicit recovery with retry.
  if (isAuthenticated && profileLoadError != null && accountType == null) {
    return AppRouteDestination.profileRecovery;
  }

  // Explicit account-type selection is mandatory when no role is assigned.
  if (accountType == null) {
    return AppRouteDestination.accountTypeSelection;
  }

  if (accountType == AccountType.individual) {
    return hasCompletedOnboarding
        ? AppRouteDestination.individualHome
        : AppRouteDestination.individualOnboarding;
  }

  // Partner account: must have an active connection before opening Partner home.
  return isPartnerConnected
      ? AppRouteDestination.partnerHome
      : AppRouteDestination.partnerPairingRequired;
}
