import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/app/theme.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/features/trends/sleep_chart.dart';

void main() {
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  SleepNight night(int day, Duration slept) {
    final asleep = DateTime(2026, 9, day - 1, 23);
    return SleepNight(
      nightOf: DateTime(2026, 9, day),
      asleepAt: asleep,
      wokeAt: asleep.add(slept),
      recordedAt: asleep,
      updatedAt: asleep,
    );
  }

  Future<void> pumpChart(WidgetTester tester, List<SleepNight?> nights) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: SleepChart(
              nights: nights,
              schedule: schedule,
              today: DateTime(2026, 9, 7),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders a series of nights', (tester) async {
    await pumpChart(tester, [
      for (var d = 1; d <= 7; d++) night(d, const Duration(hours: 7)),
    ]);

    expect(find.byType(SleepChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders gaps for unrecorded nights without crashing',
      (tester) async {
    await pumpChart(tester, [
      night(1, const Duration(hours: 7)),
      null,
      null,
      night(4, const Duration(hours: 8)),
      null,
      night(6, const Duration(hours: 6)),
      night(7, const Duration(hours: 8)),
    ]);

    expect(tester.takeException(), isNull);
  });

  testWidgets('survives a window with no data at all', (tester) async {
    await pumpChart(tester, List<SleepNight?>.filled(7, null));

    expect(tester.takeException(), isNull);
  });

  testWidgets('survives a single recorded night', (tester) async {
    await pumpChart(tester, [
      night(1, const Duration(hours: 7)),
      ...List<SleepNight?>.filled(6, null),
    ]);

    expect(tester.takeException(), isNull);
  });
}
