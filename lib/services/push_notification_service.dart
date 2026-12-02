import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../state/bloom_state.dart';
import '../models/partner_model.dart';
import '../widgets/journal_dialog.dart';
import '../features/cycle/act_cycle_insights.dart';
import '../features/partner/screens/partner_quiz_screen.dart';
import '../intelligence/health_intelligence_service.dart';
import '../intelligence/models/health_data_snapshot.dart';

// Important: Background message handler must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
  // Note: Firebase is already initialized here automatically by the SDK
}

class PushNotificationService {
  final GlobalKey<NavigatorState> navigatorKey;
  final BloomState appState;
  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  Timer? _reminderDebounce;
  String? _lastReminderFingerprint;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;

  PushNotificationService(this.navigatorKey, this.appState) {
    appState.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    if (!appState.initialized) return;
    final fp = '${appState.cycles.length}|${appState.cyLen}|${appState.pLen}|${appState.isPregnant}|${appState.reminders.length}|${appState.partner.status.name}|${appState.isPartnerUser}';
    if (fp == _lastReminderFingerprint) return;
    _lastReminderFingerprint = fp;
    _reminderDebounce?.cancel();
    _reminderDebounce = Timer(const Duration(seconds: 2), () {
      generateLocalReminders();
      scheduleDailyPartnerQuizNotification();
    });
  }

  void dispose() {
    _reminderDebounce?.cancel();
    _onMessageOpenedSub?.cancel();
    _onMessageSub?.cancel();
    appState.removeListener(_onAppStateChanged);
  }

  Future<void> initialize() async {
    // 1. Setup local notifications & smart dynamic cycle reminders
    await _setupLocalNotifications();
    await generateLocalReminders();
    await scheduleDailyPartnerQuizNotification();

    if (Firebase.apps.isEmpty) {
      debugPrint('PushNotificationService: Firebase is not initialized, skipping FCM setup.');
      return;
    }

    _fcm = FirebaseMessaging.instance;

    // 2. Request permissions for iOS
    NotificationSettings settings = await _fcm!.requestPermission(
      alert: true,
      badge: true,
      sound: true);
    print('User granted permission: ${settings.authorizationStatus}');

    // 3. Register Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 4. Handle initial message if app was terminated and opened via push
    RemoteMessage? initialMessage = await _fcm!.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // 5. Handle message when app is in background and user taps it
    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

    // 6. Handle foreground messages
    _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      if (message.notification != null) {
        _showForegroundNotification(message);
      }
    });

    // 7. (Optional) Get device token to save to your DB for targeting users
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // Wait for APNs token before getting the FCM token on iOS
        String? apnsToken = await _fcm!.getAPNSToken();
        if (apnsToken == null) {
          print('APNS token not available. Push notifications might not work on this simulator/device.');
          return;
        }
      }
      String? token = await _fcm!.getToken();
      print('FCM Device Token: $token');
    } catch(e) {
      if (e.toString().contains('apns-token-not-set')) {
        print('APNS token not set. This is normal on an iOS Simulator. Use a physical device for Push Notifications.');
      } else {
        print('Failed to get FCM token (is Firebase configured?): $e');
      }
    }
  }

  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings initSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initSettingsIOS =
        DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS);
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == 'partner_quiz') {
          _navigateBasedOnRoute('partner_quiz', {});
        }
      });
  }

  void _showForegroundNotification(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      _localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'bloom_high_importance_channel', // id
            'Bloom Notifications', // title
            importance: Importance.max,
            priority: Priority.high)),
        // Pass payload so foreground tap can be routed
        payload: message.data.toString());
    }
  }

  void _handleMessage(RemoteMessage message) {
    print("Handling message payload: ${message.data}");
    
    // Example: {"page": "journal"} or {"page": "cycle_insights"}
    if (message.data.containsKey('page')) {
      final route = message.data['page'];
      
      if (navigatorKey.currentState != null) {
        _navigateBasedOnRoute(route, message.data);
      } else {
        Future.delayed(const Duration(milliseconds: 500), () {
          _navigateBasedOnRoute(route, message.data);
        });
      }
    }
  }

  void _navigateBasedOnRoute(String route, Map<String, dynamic> data) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    if (route == 'journal') {
      print('Navigating to Journal from push notification');
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => JournalDialog());
    } else if (route == 'cycle_insights') {
      print('Navigating to Cycle Insights from push notification');
      // Usually requires cycleDayNumber, phaseLabel etc.
      // But we can fallback to defaults if not in data payload
      final dayNumber = int.tryParse(data['day'] ?? '1') ?? 1;
      
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => CycleInsightsScreen(
            dayNumber: dayNumber,
            phase: 'Menstrual', // Default/placeholder
            phaseDateRange: 'Unknown',
            pregnancyChanceLabel: 'Unknown')));
    } else if (route == 'partner_quiz') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const PartnerDailyQuizScreen()),
      );
    } else {
      print('Unknown push route: $route');
    }
  }

  Future<void> generateLocalReminders() async {
    // Generate AI-powered notifications
    final snapshot = HealthDataSnapshot(
      cycles: appState.cycles,
      averageCycleLength: appState.cyLen > 0 ? appState.cyLen : 28,
      averagePeriodLength: appState.pLen > 0 ? appState.pLen : 5,
      dailyLogs: appState.dailyLogs,
      moodLogs: appState.moods,
      events: appState.events,
      userAge: appState.age,
      height: appState.height,
      weight: appState.weight,
      stressLevel: appState.stressLevel,
      dob: appState.dob,
      isPregnant: appState.isPregnant,
      pregnancyStartDate: appState.pregnancyStartDate,
      isPostpartum: appState.isPostpartum,
      postpartumStartDate: appState.postpartumStartDate,
      tryingToConceive: appState.tryingToConceive,
      createdAt: DateTime.now());

    final intelligenceService = HealthIntelligenceService.fromSnapshot(snapshot);
    final notifications = intelligenceService.notificationEngine.generateForToday();

    print('PushNotificationService: AI generated ${notifications.length} smart notifications for today.');

    final now = DateTime.now();
    int idCounter = 1000;

    for (final notif in notifications) {
      final delay = notif.scheduledTime.difference(now);
      
      // If it's in the past for today, we skip it or show immediately if it's very recent.
      // For demonstration, if it's in the future, we use Future.delayed.
      if (!delay.isNegative) {
        Future.delayed(delay, () {
          _localNotifications.show(
            id: idCounter++,
            title: notif.title,
            body: notif.body,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'bloom_smart_reminders',
                'Smart Reminders',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority),
              iOS: DarwinNotificationDetails()),
            payload: notif.actionRoute != null ? '{"page": "${notif.actionRoute!.replaceAll('/', '')}"}' : null);
        });
      }
    }
  }

  /// Automatically schedules a repeating daily notification for the Couple Quiz
  /// whenever the user is paired with a partner, keeping both partners engaged every day.
  Future<void> scheduleDailyPartnerQuizNotification() async {
    const int quizNotificationId = 9101;
    final isPaired = appState.partner.status == PartnerStatus.connected ||
        appState.isPartnerUser;

    try {
      if (!isPaired || !appState.notificationsEnabled) {
        await _localNotifications.cancel(id: quizNotificationId);
        return;
      }

      final todayQuiz = appState.currentDailyQuiz;
      await _localNotifications.periodicallyShow(
        id: quizNotificationId,
        title: 'Daily Couple Quiz is Ready',
        body: 'Today\'s question: ${todayQuiz.question}',
        repeatInterval: RepeatInterval.daily,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'bloom_partner_quiz',
            'Daily Couple Quiz',
            channelDescription: 'Daily randomized couple question to keep partners connected',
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
