import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class CalendarUtils {
  /// Syncs an event to the appropriate calendar based on the platform.
  /// - On Android, uses the Google Calendar Web URL (per requirements).
  /// - On iOS, uses the native Apple Calendar integration (via add_2_calendar).
  static Future<bool> syncEvent({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    String? location,
    String? recurrenceRule, // Optional recurrence rule (e.g. 'FREQ=DAILY')
  }) async {
    if (kIsWeb || Platform.isAndroid) {
      // Use Google Calendar Web for Android/Web
      return _syncToGoogleCalendarWeb(
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        location: location,
        recurrenceRule: recurrenceRule,
      );
    } else {
      // Use Apple Calendar / Native calendar for iOS
      return _syncToNativeCalendar(
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        location: location,
        recurrenceRule: recurrenceRule,
      );
    }
  }

  static Future<bool> _syncToGoogleCalendarWeb({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    String? location,
    String? recurrenceRule,
  }) async {
    final fmtDate = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(startDate.toUtc());
    final fmtEndDate = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(endDate.toUtc());

    String recurParam = "";
    if (recurrenceRule != null && recurrenceRule.isNotEmpty) {
      recurParam = '&recur=RRULE:$recurrenceRule';
    }

    String detailsParam = description.isNotEmpty ? '&details=${Uri.encodeComponent(description)}' : '';
    String locationParam = location != null && location.isNotEmpty ? '&location=${Uri.encodeComponent(location)}' : '';

    final uri = Uri.parse(
      'https://calendar.google.com/calendar/render'
      '?action=TEMPLATE'
      '&text=${Uri.encodeComponent(title)}'
      '&dates=$fmtDate/$fmtEndDate'
      '$detailsParam'
      '$locationParam'
      '$recurParam'
    );

    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(uri);
      }
    } catch (e) {
      debugPrint("Failed to launch Google Calendar Web: $e");
      return false;
    }
  }

  static Future<bool> _syncToNativeCalendar({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    String? location,
    String? recurrenceRule,
  }) async {
    Recurrence? recurrence;
    if (recurrenceRule != null) {
      if (recurrenceRule.contains('FREQ=DAILY')) {
        recurrence = Recurrence(frequency: Frequency.daily);
      } else if (recurrenceRule.contains('FREQ=WEEKLY')) {
        recurrence = Recurrence(frequency: Frequency.weekly);
      } else if (recurrenceRule.contains('FREQ=MONTHLY')) {
        recurrence = Recurrence(frequency: Frequency.monthly);
      } else if (recurrenceRule.contains('FREQ=YEARLY')) {
        recurrence = Recurrence(frequency: Frequency.yearly);
      }
    }

    final Event event = Event(
      title: title,
      description: description,
      location: location ?? '',
      startDate: startDate,
      endDate: endDate,
      iosParams: const IOSParams(
        reminder: Duration(minutes: 30),
      ),
      recurrence: recurrence,
    );

    try {
      return await Add2Calendar.addEvent2Cal(event);
    } catch (e) {
      debugPrint("Failed to add event to native calendar: $e");
      return false;
    }
  }
}
