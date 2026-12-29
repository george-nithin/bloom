import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../features/cycle/act_cycle_insights.dart';
import '../features/notifications/act_notifications.dart';
import '../features/partner/screens/partner_quiz_screen.dart';
import '../features/reminders/act_reminders.dart';
import '../intelligence/engines/notification_intelligence_engine.dart';
import '../intelligence/engines/pms_engine.dart';
import '../intelligence/models/health_data_snapshot.dart';
import '../models/partner_model.dart';
import '../state/bloom_state.dart';
import '../widgets/journal_dialog.dart';

// Important: Background message handler must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
}

class PushNotificationService {
  static const String _installationIdKey = 'bloom_installation_id';
  static const Set<String> _allowedRoutes = {
    'journal',
    'cycle_insights',
    'partner_quiz',
    'reminders',
    'notifications',
  };

  final GlobalKey<NavigatorState> navigatorKey;
  final BloomState appState;
  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final DateTime Function() _nowProvider;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
    String? payload,
  })?
  _onShowLocalNotification;
  final Future<void> Function(int id)? _onCancelLocalNotification;

  final List<Timer> _scheduledSmartTimers = [];
  final Set<int> _scheduledSmartIds = {};
  final Set<int> _scheduledUserReminderIds = {};
  Timer? _reminderDebounce;
  String? _lastReminderFingerprint;
  String? _lastRegisteredUserId;
  bool _tzInitialized = false;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  PushNotificationService(
    this.navigatorKey,
    this.appState, {
    DateTime Function()? nowProvider,
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      String? payload,
    })?
    onShowLocalNotification,
    Future<void> Function(int id)? onCancelLocalNotification,
  }) : _nowProvider = nowProvider ?? DateTime.now,
       _onShowLocalNotification = onShowLocalNotification,
       _onCancelLocalNotification = onCancelLocalNotification {
    appState.addListener(_onAppStateChanged);
  }

  @visibleForTesting
  int get activeScheduledTimerCount => _scheduledSmartTimers.length;

  @visibleForTesting
  Set<int> get scheduledSmartNotificationIds =>
      Set.unmodifiable(_scheduledSmartIds);

  @visibleForTesting
  String buildReminderFingerprint() {
    final reminderSig = appState.reminders
        .map(
          (r) =>
              '${r.id}:${r.scheduled_time}:${r.repeat_interval}:${r.notifications_enabled}:${r.is_active}',
        )
        .join(',');
    return '${appState.reproductiveDataRevision}|'
        '${appState.currentReproductiveDate.toIsoDateString()}|'
        '${appState.cycles.length}|'
        '${appState.isPregnant}|'
        '${appState.pregnancyStartDate?.toIso8601String()}|'
        '${appState.estimatedDueDate?.toIso8601String()}|'
        '${appState.isDueDateConfirmed}|'
        '${appState.isPostpartum}|'
        '${appState.postpartumStartDate?.toIso8601String()}|'
        '${appState.tryingToConceive}|'
        '${appState.notificationsEnabled}|'
        '$reminderSig|'
        '${appState.partner.status.name}|'
        '${appState.isPartnerUser}|'
        '${appState.currentUser?.id}';
  }

  void _onAppStateChanged() {
    if (!appState.initialized) return;

    // Deactivate device token registration if user signed out
    final currentUid = appState.currentUser?.id;
    if (_lastRegisteredUserId != null && currentUid == null) {
      final prevUid = _lastRegisteredUserId!;
      _lastRegisteredUserId = null;
      unawaited(deactivateDeviceToken(userId: prevUid));
    } else if (currentUid != null && currentUid != _lastRegisteredUserId) {
      _lastRegisteredUserId = currentUid;
      unawaited(_syncCurrentFcmToken());
    }

    final fp = buildReminderFingerprint();
    if (fp == _lastReminderFingerprint) return;
    _lastReminderFingerprint = fp;
    _reminderDebounce?.cancel();
    _reminderDebounce = Timer(const Duration(seconds: 2), () {
      generateLocalReminders();
      scheduleUserReminders();
      scheduleDailyPartnerQuizNotification();
    });
  }

  void _ensureTimezonesInitialized() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  /// Cancels all tracked smart reminder timers and OS-scheduled local
  /// notifications so stale alerts can never fire after state changes.
  Future<void> cancelAllSmartReminders() async {
    for (final timer in _scheduledSmartTimers) {
      timer.cancel();
    }
    _scheduledSmartTimers.clear();

    final idsToCancel = _scheduledSmartIds.toList();
    _scheduledSmartIds.clear();
    for (final id in idsToCancel) {
      await _cancelLocalNotification(id);
    }
  }

  Future<void> cancelAllUserReminders() async {
    final idsToCancel = _scheduledUserReminderIds.toList();
    _scheduledUserReminderIds.clear();
    for (final id in idsToCancel) {
      await _cancelLocalNotification(id);
    }
  }

  Future<void> _cancelLocalNotification(int id) async {
    try {
      if (_onCancelLocalNotification != null) {
        await _onCancelLocalNotification(id);
      } else {
        await _localNotifications.cancel(id: id);
      }
    } catch (e) {
      debugPrint('PushNotificationService: cancel($id) failed: $e');
    }
  }

  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (_onShowLocalNotification != null) {
      await _onShowLocalNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
      );
      return;
    }
    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'bloom_smart_reminders',
          'Smart Reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  void dispose() {
    _reminderDebounce?.cancel();
    for (final timer in _scheduledSmartTimers) {
      timer.cancel();
    }
    _scheduledSmartTimers.clear();
    _scheduledSmartIds.clear();
    _scheduledUserReminderIds.clear();
    _onMessageOpenedSub?.cancel();
    _onMessageSub?.cancel();
    _onTokenRefreshSub?.cancel();
    appState.removeListener(_onAppStateChanged);
  }

  Future<void> initialize() async {
    _ensureTimezonesInitialized();

    // 1. Setup local notifications, smart cycle reminders & custom user reminders
    await _setupLocalNotifications();
    await generateLocalReminders();
    await scheduleUserReminders();
    await scheduleDailyPartnerQuizNotification();

    if (Firebase.apps.isEmpty) {
      debugPrint(
        'PushNotificationService: Firebase is not initialized, skipping FCM setup.',
      );
      return;
    }

    _fcm = FirebaseMessaging.instance;

    // 2. Request OS notification permission only when user has notifications enabled
    if (appState.notificationsEnabled) {
      await _fcm!.requestPermission(alert: true, badge: true, sound: true);
    }

    // 3. Register Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 4. Handle initial message if app was terminated and opened via push
    final RemoteMessage? initialMessage = await _fcm!.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // 5. Handle message when app is in background and user taps it
    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleMessage,
    );

    // 6. Handle foreground messages (respects user opt-out)
    _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (!appState.notificationsEnabled) return;
      if (message.notification != null) {
        _showForegroundNotification(message);
      }
    });

    // 7. Register FCM token & keep refreshed tokens synced to Supabase
    _onTokenRefreshSub = _fcm!.onTokenRefresh.listen((newToken) {
      unawaited(_registerDeviceToken(newToken));
    });
    await _syncCurrentFcmToken();
  }

  Future<void> _syncCurrentFcmToken() async {
    if (_fcm == null || appState.currentUser == null) return;
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsToken = await _fcm!.getAPNSToken();
        if (apnsToken == null) return;
      }
      final token = await _fcm!.getToken();
      if (token != null && token.isNotEmpty) {
        await _registerDeviceToken(token);
      }
    } catch (e) {
      debugPrint('PushNotificationService: FCM token sync skipped: $e');
    }
  }

  Future<String> _getOrCreateInstallationId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_installationIdKey);
    if (id != null && id.isNotEmpty) return id;

    final rng = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    id = List.generate(24, (_) => chars[rng.nextInt(chars.length)]).join();
    await prefs.setString(_installationIdKey, id);
    return id;
  }

  Future<void> _registerDeviceToken(String fcmToken) async {
    final user = appState.currentUser;
    if (user == null || fcmToken.isEmpty) return;
    _lastRegisteredUserId = user.id;

    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'web',
    };

    try {
      final installationId = await _getOrCreateInstallationId();
      await Supabase.instance.client.from('notification_devices').upsert({
        'user_id': user.id,
        'installation_id': installationId,
        'platform': platform,
        'fcm_token': fcmToken,
        'timezone': DateTime.now().timeZoneName,
        'notifications_enabled': appState.notificationsEnabled,
        'is_active': true,
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id,installation_id');
    } catch (e) {
      debugPrint('PushNotificationService: device token upsert failed: $e');
    }
  }

  Future<void> deactivateDeviceToken({String? userId}) async {
    final uid = userId ?? appState.currentUser?.id;
    if (uid == null) return;
    try {
      final installationId = await _getOrCreateInstallationId();
      await Supabase.instance.client
          .from('notification_devices')
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('user_id', uid)
          .eq('installation_id', installationId);
    } catch (e) {
      debugPrint('PushNotificationService: device token deactivate failed: $e');
    }
  }

  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings initSettingsAndroid =
        AndroidInitializationSettings('@drawable/ic_notification');
    const DarwinInitializationSettings initSettingsIOS =
        DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationPayload(response.payload);
      },
    );
  }

  void _showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'bloom_high_importance_channel',
          'Bloom Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handleNotificationPayload(String? rawPayload) {
    if (rawPayload == null || rawPayload.trim().isEmpty) return;
    if (rawPayload == 'partner_quiz') {
      _scheduleNavigationWhenReady('partner_quiz', const {});
      return;
    }
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is Map<String, dynamic>) {
        final page = decoded['page']?.toString();
        if (page != null && page.isNotEmpty) {
          _scheduleNavigationWhenReady(page, decoded);
        }
      }
    } catch (_) {
      // Ignore malformed payloads
    }
  }

  void _handleMessage(RemoteMessage message) {
    final page = message.data['page']?.toString();
    if (page == null || page.isEmpty) return;
    _scheduleNavigationWhenReady(page, Map<String, dynamic>.from(message.data));
  }

  void _scheduleNavigationWhenReady(
    String route,
    Map<String, dynamic> data, {
    int attempt = 0,
  }) {
    if (!_allowedRoutes.contains(route)) return;

    if (!appState.initialized ||
        appState.currentUser == null ||
        navigatorKey.currentState == null) {
      if (attempt >= 15) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        _scheduleNavigationWhenReady(route, data, attempt: attempt + 1);
      });
      return;
    }

    _navigateBasedOnRoute(route, data);
  }

  void _navigateBasedOnRoute(String route, Map<String, dynamic> data) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    switch (route) {
      case 'journal':
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => JournalDialog(),
        );
        break;
      case 'cycle_insights':
        final info = appState.cycInfo();
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => CycleInsightsScreen(
              dayNumber: info.day > 0 ? info.day : 1,
              phase: info.phase,
              phaseDateRange: info.sub,
              pregnancyChanceLabel: info.status,
            ),
          ),
        );
        break;
      case 'partner_quiz':
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => const PartnerDailyQuizScreen()),
        );
        break;
      case 'reminders':
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => RemindersScreen()),
        );
        break;
      case 'notifications':
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        );
        break;
    }
  }

  /// Schedules today's smart reminders. Uses OS-level `zonedSchedule` in
  /// production (survives app termination) and tracked `Timer`s when an
  /// in-memory callback is injected in unit tests.
  Future<void> generateLocalReminders() async {
    await cancelAllSmartReminders();

    if (!appState.notificationsEnabled) {
      return;
    }

    final snapshot = HealthDataSnapshot.fromBloomState(appState);
    final notificationEngine = NotificationIntelligenceEngine(
      snapshot: snapshot,
      pmsEngine: PMSEngine(snapshot: snapshot),
    );
    final notifications = notificationEngine.generateForToday();

    final now = _nowProvider();
    int idCounter = 1000;

    for (final notif in notifications) {
      final delay = notif.scheduledTime.difference(now);
      if (delay.isNegative) continue;

      final notifId = idCounter++;
      _scheduledSmartIds.add(notifId);
      final routeName = notif.actionRoute?.replaceAll('/', '');
      final payload = (routeName != null && _allowedRoutes.contains(routeName))
          ? jsonEncode({'page': routeName})
          : null;

      if (_onShowLocalNotification != null) {
        final timer = Timer(delay, () {
          _scheduledSmartIds.remove(notifId);
          _showLocalNotification(
            id: notifId,
            title: notif.title,
            body: notif.body,
            payload: payload,
          );
        });
        _scheduledSmartTimers.add(timer);
      } else {
        try {
          _ensureTimezonesInitialized();
          final scheduledTz = tz.TZDateTime.from(notif.scheduledTime, tz.local);
          await _localNotifications.zonedSchedule(
            id: notifId,
            title: notif.title,
            body: notif.body,
            scheduledDate: scheduledTz,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'bloom_smart_reminders',
                'Smart Reminders',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: payload,
          );
        } catch (e) {
          debugPrint('PushNotificationService: zonedSchedule($notifId) failed: $e');
        }
      }
    }
  }

  /// Schedules all active user-created reminders (medication, hydration,
  /// self-care, movement) via OS-level `zonedSchedule`.
  Future<void> scheduleUserReminders() async {
    await cancelAllUserReminders();
    if (!appState.notificationsEnabled) return;
    if (_onShowLocalNotification != null) return; // Skip OS plugin in unit tests

    _ensureTimezonesInitialized();
    final now = _nowProvider();

    for (final r in appState.reminders) {
      if (!r.is_active || !r.notifications_enabled) continue;

      final parts = r.scheduled_time.split(':');
      final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final notifId = 20000 + (r.id.hashCode & 0x7FFF);
      _scheduledUserReminderIds.add(notifId);

      final DateTimeComponents? repeatMatch = switch (r.repeat_interval) {
        'daily' => DateTimeComponents.time,
        'weekly' => DateTimeComponents.dayOfWeekAndTime,
        'monthly' => DateTimeComponents.dayOfMonthAndTime,
        _ => null,
      };

      try {
        await _localNotifications.zonedSchedule(
          id: notifId,
          title: 'Bloom Reminder',
          body: r.title,
          scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'bloom_user_reminders',
              'Personal Reminders',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: repeatMatch,
          payload: jsonEncode({'page': 'reminders'}),
        );
      } catch (e) {
        debugPrint('PushNotificationService: scheduleUserReminders(${r.id}) failed: $e');
      }
    }
  }

  /// Automatically schedules a repeating daily notification for the Couple Quiz
  /// whenever the user is paired with a partner, using generic lock-screen text.
  Future<void> scheduleDailyPartnerQuizNotification() async {
    const int quizNotificationId = 9101;
    final isPaired =
        appState.partner.status == PartnerStatus.connected ||
        appState.isPartnerUser;

    try {
      if (!isPaired || !appState.notificationsEnabled) {
        await _localNotifications.cancel(id: quizNotificationId);
        return;
      }

      await _localNotifications.periodicallyShow(
        id: quizNotificationId,
        title: 'Daily Couple Quiz is Ready',
        body: 'Open Bloom to answer today\'s question with your partner.',
        repeatInterval: RepeatInterval.daily,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'bloom_partner_quiz',
            'Daily Couple Quiz',
            channelDescription:
                'Daily couple question to keep partners connected',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'partner_quiz',
      );
    } catch (e) {
      debugPrint('PushNotificationService: Daily quiz notification error: $e');
    }
  }
}
