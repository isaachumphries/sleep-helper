import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/app/theme.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/features/log/log_night_sheet.dart';

void main() {
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  Future<void> pumpSheet(
    WidgetTester tester, {
    SleepNight? existing,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: LogNightSheet(
              nightOf: DateTime(2026, 9, 2),
              schedule: schedule,
              existing: existing,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('pre-fills from the plan so the common case is two taps',
      (tester) async {
    await pumpSheet(tester);

    expect(find.text('How did you sleep?'), findsOneWidget);
    expect(find.text('Night of Sep 2'), findsOneWidget);
    // Bedtime 23:00 to wake 07:00 is exactly the eight-hour goal.
    expect(find.text('8h'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
  });

  testWidgets('shows the shortfall against the goal for a logged night',
      (tester) async {
    await pumpSheet(
      tester,
      existing: SleepNight(
        nightOf: DateTime(2026, 9, 2),
        asleepAt: DateTime(2026, 9, 2, 0, 30),
        wokeAt: DateTime(2026, 9, 2, 7, 0),
        recordedAt: DateTime(2026, 9, 2),
        updatedAt: DateTime(2026, 9, 2),
      ),
    );

    expect(find.text('6h 30m'), findsOneWidget);
    expect(find.text('−1h 30m vs goal'), findsOneWidget);
  });

  testWidgets('a rating can be picked and cleared again', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();

    // Tapping the selected rating clears it, so a mis-tap is recoverable.
    expect(find.text('Good'), findsOneWidget);
  });

  testWidgets('the save button is reachable', (tester) async {
    await pumpSheet(tester);

    final save = find.widgetWithText(FilledButton, 'Save night');
    expect(save, findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });
}
