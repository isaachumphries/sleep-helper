import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:sleep_helper/app/app.dart';
import 'package:sleep_helper/core/clock.dart';
import 'package:sleep_helper/data/db/app_database.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/features/trends/sleep_chart.dart';
import 'package:sleep_helper/notifications/notification_service.dart';
import 'package:sleep_helper/state/providers.dart';

/// Keeps the platform notification channels out of widget tests. The scheduling
/// arithmetic is covered directly in the domain suite.
class _SilentNotifications extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermissions() async => false;

  @override
  Future<void> reschedule(SleepSchedule schedule, DateTime now) async {}

  @override
  Future<void> cancelCheckIn(DateTime nightOf) async {}

  @override
  Future<void> cancelAll() async {}
}

void main() {
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// A phone-sized surface, so layout overflows fail here rather than on a
  /// projector during a demo.
  void usePhoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    bool seed = true,
  }) async {
    usePhoneSurface(tester);

    final now = DateTime(2026, 9, 2, 21, 0);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(_SilentNotifications()),
        clockProvider.overrideWithValue(FixedClock(now)),
        // The live ticker is a periodic stream, which would leave a pending
        // timer at the end of every widget test.
        tickerProvider.overrideWith((ref) => Stream.value(now)),
      ],
    );
    addTearDown(container.dispose);

    if (seed) {
      final actions = container.read(sleepActionsProvider);
      await actions.saveSchedule(schedule);
      await actions.loadSampleData(schedule);
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SleepHelperApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  /// Scrolls the nearest list until [finder] is on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 220, maxScrolls: 20);
    await tester.pumpAndSettle();
  }

  testWidgets('lists do not stretch their contents when overscrolled',
      (tester) async {
    await pumpApp(tester);

    // Material 3's Android default smears a whole screen of painted content
    // when you drag past the end of a list, which reads as the layout warping.
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('first run shows onboarding rather than an empty dashboard',
      (tester) async {
    await pumpApp(tester, seed: false);

    expect(find.text('Recommended'), findsOneWidget);
    await scrollTo(tester, find.text('Start tracking'));
    expect(find.text('Start tracking'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an evening with history shows the plan and a way to bed',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('Good evening'), findsOneWidget);
    expect(find.text('I\'m going to bed'), findsOneWidget);
    expect(find.text('Bedtime in 2h'), findsOneWidget);
    // The plan is visible even with notifications switched off.
    expect(find.text('Wind down'), findsOneWidget);
    expect(find.text('Screens off'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the trend tab renders the chart and its stats', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Trend'));
    await tester.pumpAndSettle();

    expect(find.byType(SleepChart), findsOneWidget);
    await scrollTo(tester, find.text('NIGHTLY AVERAGE'));
    await scrollTo(tester, find.text('ADHERENCE'));
    await scrollTo(tester, find.text('Consistency'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every chart window renders without overflowing', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Trend'));
    await tester.pumpAndSettle();

    for (final window in ['7 nights', '30 nights', '14 nights']) {
      await tester.tap(find.text(window));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'window $window');
    }
  });

  testWidgets('settings renders the full schedule editor', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('SLEEP GOAL'), findsOneWidget);
    await scrollTo(tester, find.text('Morning check-in'));
    await scrollTo(tester, find.text('Load sample history'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('going to bed swaps the home screen into its asleep state',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('I\'m going to bed'));
    await tester.pumpAndSettle();

    expect(find.text('I\'m up'), findsOneWidget);
    expect(find.text('in bed so far'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
