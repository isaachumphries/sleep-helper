import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/models/sleep_schedule.dart';
import '../domain/services/schedule_calculator.dart';

/// Owns the platform notification plugin: permissions, channels, and the
/// rolling-window scheduling of nudges.
///
/// Everything here degrades rather than throws. A denied permission or a device
/// that refuses exact alarms must not break the rest of the app, since capture
/// and trends work perfectly well without any notifications at all.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final ScheduleCalculator _calculator = const ScheduleCalculator();

  bool _initialised = false;
  bool _permissionGranted = false;
  bool _exactAlarmsAllowed = false;

  bool get permissionGranted => _permissionGranted;

  /// False when the OS has denied exact alarms; nudges then fall back to
  /// inexact delivery, which can drift by several minutes.
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;

  Future<void> init() async {
    if (_initialised) return;

    try {
      tz_data.initializeTimeZones();
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name.identifier));
    } catch (error, stack) {
      // A wrong zone is far better than no notifications; UTC is the fallback.
      debugPrint('Timezone setup failed, falling back to UTC: $error\n$stack');
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Permission is asked for explicitly at the end of onboarding, not on
      // the first frame, so initialisation requests nothing here.
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _initialised = true;
  }

  /// Requests notification permission (Android 13+) and checks whether exact
  /// alarms are available (Android 12+).
  Future<bool> requestPermissions() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      _permissionGranted =
          await android.requestNotificationsPermission() ?? false;
      _exactAlarmsAllowed =
          await android.canScheduleExactNotifications() ?? false;
      return _permissionGranted;
    }

    final macOS = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();
    if (macOS != null) {
      _permissionGranted = await macOS.requestPermissions(
            alert: true,
            sound: true,
            badge: true,
          ) ??
          false;
      // Notification Center schedules its own delivery; there is no
      // exact-alarm concession to make on macOS.
      _exactAlarmsAllowed = true;
      return _permissionGranted;
    }

    return false;
  }

  /// Sends the user to the system "Alarms & reminders" screen.
  ///
  /// Deliberately never called automatically: the request leaves the app for a
  /// system settings page, which is a hostile thing to do during onboarding.
  /// Reminders work without it, just a few minutes less precisely, so this is
  /// offered in Settings for anyone who wants exact delivery.
  Future<bool> requestExactAlarms() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;

    await android.requestExactAlarmsPermission();
    _exactAlarmsAllowed = await android.canScheduleExactNotifications() ?? false;
    return _exactAlarmsAllowed;
  }

  /// Replaces all pending nudges with a fresh rolling window.
  ///
  /// Called on app start, whenever the schedule changes, and after a reboot,
  /// because Android clears every pending alarm on restart.
  Future<void> reschedule(SleepSchedule schedule, DateTime now) async {
    await init();
    await cancelAll();
    if (!_permissionGranted) return;

    final nudges = _calculator.nudgesForWindow(now, schedule);
    for (final nudge in nudges) {
      await _schedule(nudge);
    }
  }

  Future<void> _schedule(Nudge nudge) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        nudge.kind.channelId,
        _channelName(nudge.kind),
        channelDescription: _channelDescription(nudge.kind),
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      // macOS has no channels; the thread identifier is what groups a kind of
      // nudge together in Notification Center.
      macOS: DarwinNotificationDetails(
        threadIdentifier: nudge.kind.channelId,
        subtitle: _channelName(nudge.kind),
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: nudge.id,
        title: nudge.title,
        body: nudge.body,
        scheduledDate: tz.TZDateTime.from(nudge.at, tz.local),
        notificationDetails: details,
        androidScheduleMode: _exactAlarmsAllowed
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '${nudge.kind.name}:${nudge.nightOf.toIso8601String()}',
      );
    } catch (error, stack) {
      debugPrint('Could not schedule ${nudge.kind.name}: $error\n$stack');
    }
  }

  /// Drops a night's check-in once it has been answered, so a user who has
  /// already logged is not nagged.
  Future<void> cancelCheckIn(DateTime nightOf) async {
    await init();
    final id = Nudge(
      kind: NudgeKind.checkIn,
      at: nightOf,
      nightOf: nightOf,
      title: '',
      body: '',
    ).id;
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  String _channelName(NudgeKind kind) => switch (kind) {
        NudgeKind.windDown || NudgeKind.noScreens => 'Wind down',
        NudgeKind.bedtime => 'Bedtime',
        NudgeKind.checkIn => 'Morning check-in',
      };

  String _channelDescription(NudgeKind kind) => switch (kind) {
        NudgeKind.windDown ||
        NudgeKind.noScreens =>
          'Reminders in the hour before your bedtime.',
        NudgeKind.bedtime => 'A nudge at your chosen bedtime.',
        NudgeKind.checkIn => 'A prompt to log how you slept.',
      };
}
