import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'storage.dart';

const String kChannelId = 'water_reminders';
const String kActionDone = 'done';
const String kActionSnooze = 'snooze';
const String kIosCategory = 'water_actions';
const int kFirstReminderId = 100; // reminders use ids 100..139
const int kSnoozeId = 9000;
const int kTestId = 9001;
const Duration kSnoozeDelay = Duration(minutes: 10);

final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

/// Bumped when a notification button changed the data while the UI is alive.
final ValueNotifier<int> externalChange = ValueNotifier<int>(0);

bool _tzReady = false;

Future<void> _ensureTimezone(SharedPreferences prefs, {bool detect = false}) async {
  if (_tzReady && !detect) return;
  tzdata.initializeTimeZones();
  String? name;
  if (detect) {
    try {
      name = await FlutterTimezone.getLocalTimezone();
      await prefs.setString('tzName', name);
    } catch (_) {}
  }
  name ??= prefs.getString('tzName');
  try {
    tz.setLocalLocation(tz.getLocation(name ?? 'UTC'));
  } catch (_) {
    tz.setLocalLocation(tz.getLocation('UTC'));
  }
  _tzReady = true;
}

NotificationDetails _details() {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      kChannelId,
      'Water reminders',
      channelDescription: 'Reminders to drink water',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      actions: const <AndroidNotificationAction>[
        AndroidNotificationAction(
          kActionDone,
          'Done ✓',
          cancelNotification: true,
          showsUserInterface: false,
        ),
        AndroidNotificationAction(
          kActionSnooze,
          'Remind in 10 min',
          cancelNotification: true,
          showsUserInterface: false,
        ),
      ],
    ),
    iOS: const DarwinNotificationDetails(categoryIdentifier: kIosCategory),
  );
}

const List<String> _titles = [
  'Time to hydrate 💧',
  'Water break! 💧',
  'Sip sip 💦',
  'Your body says thanks 💧',
];

/// Runs when the user taps a button on the notification.
/// Works with the app closed (see notificationTapBackground below).
Future<void> handleNotificationResponse(NotificationResponse r) async {
  final action = r.actionId;
  if (action != kActionDone && action != kActionSnooze) return;

  final store = await WaterStore.open(reload: true);
  if (action == kActionDone) {
    await store.addEntry(store.profile.glassMl);
    await _plugin.cancel(kSnoozeId);
    await syncReminders(store);
  } else {
    await _scheduleSnooze(store.prefs);
  }
  externalChange.value++;
}

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse r) async {
  DartPluginRegistrant.ensureInitialized();
  await handleNotificationResponse(r);
}

Future<void> _scheduleSnooze(SharedPreferences prefs) async {
  await _ensureTimezone(prefs);
  // An absolute moment in time (UTC), so the local time zone does not matter.
  final when = tz.TZDateTime.now(tz.getLocation('UTC')).add(kSnoozeDelay);
  try {
    await _plugin.zonedSchedule(
      kSnoozeId,
      'Water reminder 💧',
      'Time for that glass of water.',
      when,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  } catch (e) {
    debugPrint('Snooze failed: $e');
  }
}

Future<void> initNotifications() async {
  final prefs = await SharedPreferences.getInstance();
  await _ensureTimezone(prefs, detect: true);

  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  final ios = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
    notificationCategories: [
      DarwinNotificationCategory(
        kIosCategory,
        actions: [
          DarwinNotificationAction.plain(kActionDone, 'Done'),
          DarwinNotificationAction.plain(kActionSnooze, 'Remind in 10 min'),
        ],
      ),
    ],
  );

  await _plugin.initialize(
    InitializationSettings(android: android, iOS: ios),
    onDidReceiveNotificationResponse: handleNotificationResponse,
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  await _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
        const AndroidNotificationChannel(
          kChannelId,
          'Water reminders',
          description: 'Reminders to drink water',
          importance: Importance.high,
        ),
      );
}

Future<bool> requestNotificationPermission() async {
  final android = _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  if (android != null) {
    return (await android.requestNotificationsPermission()) ?? false;
  }
  final ios = _plugin
      .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
  return (await ios?.requestPermissions(alert: true, badge: false, sound: true)) ?? false;
}

Future<bool> notificationsEnabled() async {
  final android = _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  if (android != null) {
    return (await android.areNotificationsEnabled()) ?? true;
  }
  return true;
}

Future<void> showTestNotification() async {
  await _plugin.show(
    kTestId,
    'Time to hydrate 💧',
    'This is a test. Try the buttons below!',
    _details(),
  );
}

/// (Re)schedules the daily reminders from wake-up to bedtime.
///
/// Reminders repeat every day at the same clock times. Once today's goal is
/// reached, the first run of each reminder is moved to tomorrow, so you are
/// not nagged after you are done.
Future<void> syncReminders(WaterStore store) async {
  try {
    await _ensureTimezone(store.prefs);
    for (var i = 0; i < maxReminders; i++) {
      await _plugin.cancel(kFirstReminderId + i);
    }
    final p = store.profile;
    if (!p.remindersOn) return;

    final skipToday = store.totalFor(DateTime.now()) >= p.goalMl;
    final now = tz.TZDateTime.now(tz.local);
    final times = p.reminderMinutes();

    for (var i = 0; i < times.length; i++) {
      final h = times[i] ~/ 60;
      final m = times[i] % 60;
      var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
      if (skipToday || !when.isAfter(now)) {
        when = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, h, m);
      }
      await _plugin.zonedSchedule(
        kFirstReminderId + i,
        _titles[i % _titles.length],
        'Have a glass of water, then tap Done.',
        when,
        _details(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  } catch (e) {
    debugPrint('Could not schedule reminders: $e');
  }
}
