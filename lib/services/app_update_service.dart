import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_update_dialog.dart';

class AppUpdateInfo {
  final String latestVersion;
  final int latestBuildNumber;
  final String currentVersion;
  final int currentBuildNumber;
  final String title;
  final String message;
  final String storeUrl;
  final bool isForceUpdate;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.currentVersion,
    required this.currentBuildNumber,
    required this.title,
    required this.message,
    required this.storeUrl,
    required this.isForceUpdate,
  });

  String get versionKey => '$latestVersion+$latestBuildNumber';
}

/// Checks Supabase `app_version_config` on launch and prompts the user with
/// an in-app **Update / Cancel** dialog when a newer version is available.
class AppUpdateService {
  static const String _dismissedVersionKey = 'bloom_dismissed_update_version';
  static bool _hasCheckedThisSession = false;

  static const String _defaultAndroidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.bloom.app.bloom';
  static const Set<String> _allowedStoreHosts = {
    'play.google.com',
    'apps.apple.com',
    'itunes.apple.com',
  };
  static final RegExp _semVerRegex = RegExp(r'^\d+\.\d+\.\d+$');

  @visibleForTesting
  static bool isAllowedStoreUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasAuthority) return false;
    if (uri.scheme.toLowerCase() != 'https') return false;
    return _allowedStoreHosts.contains(uri.host.toLowerCase());
  }

  /// Fetches remote version info for the current platform and returns
  /// [AppUpdateInfo] if an update is available, or `null` otherwise.
  static Future<AppUpdateInfo?> fetchAvailableUpdate({
    bool respectDismissed = true,
  }) async {
    if (kIsWeb) return null;

    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => null,
    };
    if (platform == null) return null;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final row = await Supabase.instance.client
          .from('app_version_config')
          .select(
            'latest_version, latest_build_number, min_supported_build_number, store_url, title, message',
          )
          .eq('platform', platform)
          .eq('is_active', true)
          .maybeSingle();

      if (row == null) return null;

      final rawLatestVersion = (row['latest_version'] as String?)?.trim() ?? '';
      final latestVersion = _semVerRegex.hasMatch(rawLatestVersion)
          ? rawLatestVersion
          : currentVersion;
      final latestBuild = (row['latest_build_number'] as num?)?.toInt() ?? 0;
      final minSupportedBuild =
          (row['min_supported_build_number'] as num?)?.toInt() ?? 0;

      final isOutdated =
          latestBuild > currentBuild ||
          _compareSemVer(latestVersion, currentVersion) > 0;
      if (!isOutdated) return null;

      final isForceUpdate =
          minSupportedBuild > 0 && currentBuild < minSupportedBuild;
      final versionKey = '$latestVersion+$latestBuild';

      if (respectDismissed && !isForceUpdate) {
        final prefs = await SharedPreferences.getInstance();
        final dismissed = prefs.getString(_dismissedVersionKey);
        if (dismissed == versionKey) return null;
      }

      final storeUrl = (row['store_url'] as String?)?.trim();
      final String resolvedUrl;
      if (storeUrl != null && isAllowedStoreUrl(storeUrl)) {
        resolvedUrl = storeUrl;
      } else if (platform == 'android') {
        resolvedUrl = _defaultAndroidStoreUrl;
      } else {
        return null;
      }

      return AppUpdateInfo(
        latestVersion: latestVersion,
        latestBuildNumber: latestBuild,
        currentVersion: currentVersion,
        currentBuildNumber: currentBuild,
        title: (row['title'] as String?) ?? 'Update Available',
        message: (row['message'] as String?) ??
            'A new version of Bloom ($latestVersion) is available. Update now for the latest improvements and fixes.',
        storeUrl: resolvedUrl,
        isForceUpdate: isForceUpdate,
      );
    } catch (e) {
      debugPrint('[AppUpdateService] Version check failed: $e');
      return null;
    }
  }

  /// Checks once per app session and shows the Update / Cancel dialog.
  static Future<void> checkAndPromptUpdate(
    GlobalKey<NavigatorState> navigatorKey,
  ) async {
    if (_hasCheckedThisSession) return;
    _hasCheckedThisSession = true;

    final info = await fetchAvailableUpdate();
    if (info == null) return;

    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    await showAppUpdateDialog(context, info);
  }

  /// Marks a version as dismissed so pressing Cancel won't re-prompt for the
  /// same release.
  static Future<void> dismissVersion(String versionKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dismissedVersionKey, versionKey);
  }

  /// Opens the Play Store or App Store listing for the update.
  static Future<bool> openStore(String storeUrl) async {
    if (!isAllowedStoreUrl(storeUrl)) {
      debugPrint('[AppUpdateService] Blocked non-allowlisted store URL');
      return false;
    }
    final uri = Uri.tryParse(storeUrl);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static int _compareSemVer(String a, String b) {
    final aParts = a.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final bParts = b.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final maxLen = aParts.length > bParts.length ? aParts.length : bParts.length;
    for (var i = 0; i < maxLen; i++) {
      final av = i < aParts.length ? aParts[i] : 0;
      final bv = i < bParts.length ? bParts[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }
}
