import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/core/date_utils.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/domain/models/sleep_source.dart';
import 'package:sleep_helper/domain/services/sample_data.dart';
import 'package:sleep_helper/domain/services/trend_calculator.dart';

void main() {
  const generator = SampleDataGenerator();
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );
  final today = DateTime(2026, 9, 3);

  List<SleepNight> generate({int nights = 30}) =>
      generator.generate(today: today, schedule: schedule, nights: nights);

  group('shape of a generated month', () {
    test('covers the requested window minus the deliberate gaps', () {
      final nights = generate();

      // Four nights are skipped on purpose so the chart has real gaps to draw.
      expect(nights, hasLength(26));
      expect(nights.map((n) => n.nightOf).toSet(), hasLength(26));
    });

    test('the newest night is today and the oldest is 29 days back', () {
      final keys = generate().map((n) => n.nightOf).toList()..sort();

      expect(keys.last, dateOnly(today));
      expect(keys.first.isAfter(dateOnly(today).subtract(const Duration(days: 30))),
          isTrue);
    });

    test('leaves gaps rather than filling every night', () {
      final keys = generate().map((n) => n.nightOf).toSet();

      // Offsets 3, 11, 17 and 18 back from today are intentionally missing.
      for (final offset in [3, 11, 17, 18]) {
        expect(
          keys.contains(dateOnly(today).subtract(Duration(days: offset))),
          isFalse,
          reason: 'night $offset back should be a gap',
        );
      }
    });

    test('two of the gaps are adjacent, so a lost weekend is represented', () {
      final keys = generate().map((n) => n.nightOf).toSet();
      final seventeen = dateOnly(today).subtract(const Duration(days: 17));
      final eighteen = dateOnly(today).subtract(const Duration(days: 18));

      expect(keys.contains(seventeen), isFalse);
      expect(keys.contains(eighteen), isFalse);
    });
  });

  group('every generated night is usable', () {
    test('all nights are complete and positive', () {
      for (final night in generate()) {
        expect(night.isComplete, isTrue, reason: '${night.nightOf}');
        expect(night.duration!.isNegative, isFalse, reason: '${night.nightOf}');
        expect(night.duration!.inMinutes, greaterThan(0));
      }
    });

    test('durations stay inside the clamp the generator promises', () {
      for (final night in generate()) {
        expect(night.duration!.inMinutes, inInclusiveRange(180, 11 * 60));
      }
    });

    test('nobody wakes before they fall asleep', () {
      for (final night in generate()) {
        expect(night.wokeAt!.isAfter(night.asleepAt!), isTrue);
      }
    });

    test('the night key always matches the date the sleeper woke up', () {
      for (final night in generate()) {
        expect(night.nightOf, dateOnly(night.wokeAt!), reason: '${night.nightOf}');
      }
    });

    test('quality ratings stay on the 1-5 scale', () {
      for (final night in generate()) {
        expect(night.quality, isNotNull);
        expect(night.quality!, inInclusiveRange(1, 5));
      }
    });

    test('nights are tagged as sample data, not as the user\'s own', () {
      expect(
        generate().every((n) => n.source == SleepSource.demo),
        isTrue,
        reason: 'the UI labels the source, so demo data must not pose as real',
      );
    });
  });

  group('the arc tells the intended story', () {
    test('the last week sleeps better than the first', () {
      final nights = generate()..sort((a, b) => a.nightOf.compareTo(b.nightOf));
      double mean(Iterable<SleepNight> ns) =>
          ns.map((n) => n.hours!).reduce((a, b) => a + b) / ns.length;

      expect(mean(nights.take(7)), lessThan(mean(nights.skip(nights.length - 7))));
    });

    test('there is a genuinely bad night, so the worst case is on display', () {
      final shortest = generate()
          .map((n) => n.duration!.inMinutes)
          .reduce((a, b) => a < b ? a : b);

      expect(shortest, lessThan(4 * 60));
    });

    test('there is a catch-up night above the goal', () {
      final longest = generate()
          .map((n) => n.duration!.inMinutes)
          .reduce((a, b) => a > b ? a : b);

      expect(longest, greaterThan(schedule.goal.inMinutes));
    });

    test('timing varies enough for the regularity metric to have something to say',
        () {
      final regularity = const TrendCalculator().regularityMinutes(generate());

      expect(regularity, isNotNull);
      expect(regularity!, greaterThan(0));
    });
  });

  group('night counts other than the default', () {
    test('a single night does not divide by zero', () {
      // The rescale divides by (nights - 1); before it was guarded this threw
      // "Unsupported operation: Infinity or NaN toInt".
      expect(() => generate(nights: 1), returnsNormally);
      expect(generate(nights: 1), hasLength(1));
    });

    test('zero nights yields nothing rather than throwing', () {
      expect(generate(nights: 0), isEmpty);
    });

    test('shorter runs still produce complete, in-range nights', () {
      for (final count in [2, 7, 14, 21]) {
        final nights = generate(nights: count);

        expect(nights.length, lessThanOrEqualTo(count));
        expect(nights, isNotEmpty, reason: 'count $count');
        for (final night in nights) {
          expect(night.isComplete, isTrue, reason: 'count $count');
          expect(night.duration!.inMinutes, inInclusiveRange(180, 11 * 60));
        }
      }
    });

    test('a longer run than the arc was written for still interpolates', () {
      final nights = generate(nights: 45);

      expect(nights, isNotEmpty);
      for (final night in nights) {
        expect(night.duration!.inMinutes, inInclusiveRange(180, 11 * 60));
      }
    });
  });

  test('the fixed seed makes the demo reproducible', () {
    final first = generate();
    final second = generate();

    expect(first.length, second.length);
    for (var i = 0; i < first.length; i++) {
      expect(first[i].nightOf, second[i].nightOf);
      expect(first[i].asleepAt, second[i].asleepAt);
      expect(first[i].duration, second[i].duration);
      expect(first[i].quality, second[i].quality);
    }
  });
}
