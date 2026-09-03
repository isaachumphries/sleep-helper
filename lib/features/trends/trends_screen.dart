import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/models/adherence.dart';
import '../../domain/models/sleep_night.dart';
import '../../domain/models/sleep_schedule.dart';
import '../../domain/models/trend.dart';
import '../../state/providers.dart';
import '../common/app_widgets.dart';
import '../log/log_night_sheet.dart';
import 'sleep_chart.dart';

/// The progress view: one point per night, plus the numbers that say whether
/// things are moving in the right direction.
class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider).value;
    final nights = ref.watch(nightsProvider).value ?? const <SleepNight>[];
    final series = ref.watch(chartSeriesProvider);
    final trend = ref.watch(trendProvider);
    final window = ref.watch(chartWindowProvider);
    final now = ref.watch(tickerProvider).value ?? DateTime.now();

    if (schedule == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasAny = nights.any((n) => n.isComplete);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Your trend', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            hasAny
                ? 'Each point is one night. The dashed line is your goal.'
                : 'Log a few nights and your shape will appear here.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (!hasAny)
            _EmptyChart(schedule: schedule)
          else ...[
            _WindowSelector(
              value: window,
              onChanged: (v) =>
                  ref.read(chartWindowOverrideProvider.notifier).state = v,
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.fromLTRB(8, 24, 20, 8),
              child: SizedBox(
                height: 230,
                child: SleepChart(
                  nights: series,
                  schedule: schedule,
                  today: now,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _TrendStats(trend: trend, schedule: schedule),
            if (trend.regularityBand != null) ...[
              const SizedBox(height: 16),
              _RegularityCard(trend: trend),
            ],
            const SizedBox(height: 28),
            const SectionLabel('History'),
            _History(nights: nights, schedule: schedule),
          ],
        ],
      ),
    );
  }
}

class _EmptyChart extends ConsumerWidget {
  const _EmptyChart({required this.schedule});

  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: EmptyState(
        icon: Icons.show_chart,
        title: 'No nights yet',
        message:
            'Once you log a night it lands here as a point. A week gives you '
            'a trend; three weeks show whether a habit is forming.',
        action: OutlinedButton.icon(
          onPressed: () =>
              ref.read(sleepActionsProvider).loadSampleData(schedule),
          icon: const Icon(Icons.auto_graph, size: 18),
          label: const Text('Fill with sample history'),
        ),
      ),
    );
  }
}

class _WindowSelector extends StatelessWidget {
  const _WindowSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  static const _options = [7, 14, 30];

  @override
  Widget build(BuildContext context) {
    // Sharing the width evenly keeps the row inside even the narrowest phone.
    return Row(
      children: [
        for (final option in _options) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == option
                      ? AppColors.accent.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: value == option ? AppColors.accent : AppColors.outline,
                  ),
                ),
                child: Text(
                  '$option nights',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: value == option
                        ? AppColors.accent
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
          if (option != _options.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _TrendStats extends StatelessWidget {
  const _TrendStats({required this.trend, required this.schedule});

  final SleepTrend trend;
  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final average = trend.averageDuration;
    final debt = trend.sleepDebt;
    final score = trend.averageScore;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Nightly average',
                value: average == null ? '—' : formatDuration(average),
                caption: 'over ${trend.recordedNights} nights',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                label: debt.isNegative ? 'Sleep debt' : 'Ahead of goal',
                value: debt.inMinutes == 0 ? 'Even' : formatDuration(debt),
                caption: debt.isNegative ? 'behind this week' : 'banked this week',
                valueColor:
                    debt.isNegative ? AppColors.drifting : AppColors.onTrack,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Adherence',
                value: score == null ? '—' : '${score.round()}',
                caption: score == null
                    ? 'no data'
                    : AdherenceBand.forScore(score).label,
                valueColor: score == null
                    ? null
                    : AppColors.forBand(AdherenceBand.forScore(score)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                label: 'Goal',
                value: formatDuration(schedule.goal),
                caption: '${schedule.bedtime.format()} → '
                    '${schedule.wakeTime.format()}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Regularity gets its own card because timing consistency matters about as
/// much as total hours, and it is the number people have never seen before.
class _RegularityCard extends StatelessWidget {
  const _RegularityCard({required this.trend});

  final SleepTrend trend;

  @override
  Widget build(BuildContext context) {
    final band = trend.regularityBand!;
    final colour = switch (band) {
      RegularityBand.veryConsistent => AppColors.onTrack,
      RegularityBand.consistent => AppColors.close,
      RegularityBand.variable => AppColors.drifting,
      RegularityBand.irregular => AppColors.offTrack,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // The title yields space to the chip rather than pushing it off
              // the card on a narrow screen.
              Expanded(
                child: Text(
                  'Consistency',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 12),
              BandChip(label: band.label, color: colour),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            band.detail,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your sleep midpoint moves by about '
            '${trend.regularity!.round()} minutes night to night.',
            style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}

class _History extends ConsumerWidget {
  const _History({required this.nights, required this.schedule});

  final List<SleepNight> nights;
  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complete = nights.where((n) => n.isComplete).take(10).toList();
    if (complete.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < complete.length; i++) ...[
            _HistoryRow(night: complete[i], schedule: schedule),
            if (i < complete.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(),
              ),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.night, required this.schedule});

  final SleepNight night;
  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adherence = adherenceFor(night, schedule);
    final colour = adherence == null
        ? AppColors.accent
        : AppColors.forBand(adherence.band);

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return InkWell(
      onTap: () => showLogNightSheet(
        context,
        nightOf: night.nightOf,
        schedule: schedule,
        existing: night,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                '${months[night.nightOf.month - 1]} ${night.nightOf.day}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDuration(night.duration!),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (adherence != null) ...[
              Text(
                formatSignedDuration(adherence.delta),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colour,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
