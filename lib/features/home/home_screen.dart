import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/models/adherence.dart';
import '../../domain/models/sleep_night.dart';
import '../../state/home_snapshot.dart';
import '../../state/providers.dart';
import '../common/app_widgets.dart';
import '../common/nudge_timeline.dart';
import '../common/sleep_ring.dart';
import '../log/log_night_sheet.dart';

/// "Tonight": what the plan is, what to do right now, and how last night went.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(homeSnapshotProvider);

    return snapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        message: '$error',
      ),
      data: (data) => _HomeBody(data: data),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _Greeting(now: data.now),
          const SizedBox(height: 24),
          _Hero(data: data),
          const SizedBox(height: 20),
          _PrimaryAction(data: data),
          const SizedBox(height: 28),
          const SectionLabel('Tonight\'s plan'),
          AppCard(
            child: Column(
              children: [
                NudgeTimeline(
                  schedule: data.schedule,
                  bedtime: data.tonightsBedtime,
                  now: data.now,
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 14),
                _PlanRow(data: data),
              ],
            ),
          ),
          if (data.lastNight != null) ...[
            const SizedBox(height: 28),
            const SectionLabel('Last night'),
            _LastNightCard(night: data.lastNight!, adherence: data.lastAdherence),
          ],
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final hour = now.hour;
    final greeting = switch (hour) {
      >= 5 && < 12 => 'Good morning',
      >= 12 && < 17 => 'Good afternoon',
      >= 17 && < 22 => 'Good evening',
      _ => 'Still up',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(greeting, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 2),
        Text(
          _formatDate(now),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  static String _formatDate(DateTime value) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${days[value.weekday - 1]}, ${months[value.month - 1]} ${value.day}';
  }
}

/// The single biggest element on screen: either the night in progress, the
/// outstanding check-in, or how last night measured up.
class _Hero extends StatelessWidget {
  const _Hero({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context) {
    if (data.isAsleep) return _AsleepHero(data: data);
    if (data.needsCheckIn) return _CheckInHero(data: data);
    return _LastNightHero(data: data);
  }
}

class _AsleepHero extends StatelessWidget {
  const _AsleepHero({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context) {
    final asleepAt = data.nightInProgress!.asleepAt!;
    final elapsed = data.now.difference(asleepAt);
    final progress = elapsed.inMinutes / data.schedule.goal.inMinutes;

    return Center(
      child: SleepRing(
        progress: progress,
        color: AppColors.accent,
        centre: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatDuration(elapsed),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 44),
            ),
            const SizedBox(height: 4),
            const Text(
              'in bed so far',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        caption: BandChip(
          label: 'Since ${TimeOfDay.fromDateTime(asleepAt).format(context)}',
          color: AppColors.accent,
          icon: Icons.nightlight_round,
        ),
      ),
    );
  }
}

class _CheckInHero extends StatelessWidget {
  const _CheckInHero({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SleepRing(
        progress: 0,
        color: AppColors.accent,
        centre: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wb_twilight, size: 34, color: AppColors.accent),
              SizedBox(height: 10),
              Text(
                'How did you\nsleep?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        caption: const BandChip(
          label: 'Check-in waiting',
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _LastNightHero extends StatelessWidget {
  const _LastNightHero({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context) {
    final night = data.lastNight;
    final adherence = data.lastAdherence;

    if (night == null || adherence == null) {
      return Center(
        child: SleepRing(
          progress: 0,
          color: AppColors.accentSoft,
          centre: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'No nights\nlogged yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                height: 1.3,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    final color = AppColors.forBand(adherence.band);
    return Center(
      child: SleepRing(
        progress: night.duration!.inMinutes / data.schedule.goal.inMinutes,
        color: color,
        centre: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatDuration(night.duration!),
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 2),
            Text(
              '${formatSignedDuration(adherence.delta)} vs '
              '${formatDuration(data.schedule.goal)} goal',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        caption: BandChip(label: adherence.band.label, color: color),
      ),
    );
  }
}

/// The one thing the app wants the user to do right now.
class _PrimaryAction extends ConsumerWidget {
  const _PrimaryAction({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(sleepActionsProvider);

    if (data.isAsleep) {
      final night = data.nightInProgress!;
      return Column(
        children: [
          FilledButton.icon(
            onPressed: () => actions.endSleep(night),
            icon: const Icon(Icons.wb_sunny_outlined),
            label: const Text('I\'m up'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => actions.cancelSleep(night),
            child: const Text(
              'Cancel, I\'m still up',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
        ],
      );
    }

    if (data.needsCheckIn) {
      return Column(
        children: [
          FilledButton.icon(
            onPressed: () => _openCheckIn(context, ref),
            icon: const Icon(Icons.edit_calendar_outlined),
            label: const Text('Log last night'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _skipCheckIn(context, ref),
            child: const Text(
              'Skip this night',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
        ],
      );
    }

    final until = data.untilBedtime;
    final label = until.isNegative
        ? 'Past your bedtime by ${formatDuration(until)}'
        : 'Bedtime in ${formatDuration(until)}';

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: data.isPastBedtime || data.isWindingDown
                ? AppColors.drifting
                : AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => actions.startSleep(),
          icon: const Icon(Icons.bedtime_outlined),
          label: const Text('I\'m going to bed'),
        ),
      ],
    );
  }

  Future<void> _openCheckIn(BuildContext context, WidgetRef ref) async {
    await showLogNightSheet(
      context,
      nightOf: data.pendingCheckInNight!,
      schedule: data.schedule,
    );
  }

  Future<void> _skipCheckIn(BuildContext context, WidgetRef ref) async {
    // Recording an empty night marks the prompt as handled without inventing a
    // duration; the chart will show it as a gap.
    final now = ref.read(clockProvider).now();
    await ref.read(nightRepositoryProvider).upsert(
          SleepNight(
            nightOf: data.pendingCheckInNight!,
            recordedAt: now,
            updatedAt: now,
          ),
        );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.data});

  final HomeSnapshot data;

  @override
  Widget build(BuildContext context) {
    final schedule = data.schedule;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _PlanItem(
                icon: Icons.bedtime_outlined,
                label: 'Bedtime',
                value: schedule.bedtime.format(),
              ),
            ),
            Expanded(
              child: _PlanItem(
                icon: Icons.alarm,
                label: 'Wake',
                value: schedule.wakeTime.format(),
              ),
            ),
            Expanded(
              child: _PlanItem(
                icon: Icons.flag_outlined,
                label: 'Goal',
                value: formatDuration(schedule.goal),
              ),
            ),
          ],
        ),
        if (!schedule.windowFitsGoal) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: AppColors.drifting),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'That window only allows ${formatDuration(schedule.window)}, '
                  '${formatDuration(schedule.windowSlack)} short of your goal.',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.drifting,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PlanItem extends StatelessWidget {
  const _PlanItem({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textTertiary),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
      ],
    );
  }
}

class _LastNightCard extends StatelessWidget {
  const _LastNightCard({required this.night, required this.adherence});

  final SleepNight night;
  final Adherence? adherence;

  @override
  Widget build(BuildContext context) {
    final band = adherence?.band;
    final color = band == null ? AppColors.accent : AppColors.forBand(band);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${TimeOfDay.fromDateTime(night.asleepAt!).format(context)}'
                  '  →  '
                  '${TimeOfDay.fromDateTime(night.wokeAt!).format(context)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (adherence != null)
                Text(
                  '${adherence!.score.round()}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            band?.encouragement ?? 'Logged.',
            style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              BandChip(label: night.source.label, color: AppColors.accentSoft),
              if (night.quality != null) ...[
                const SizedBox(width: 8),
                BandChip(
                  label: '${night.quality}/5 felt',
                  color: AppColors.accentSoft,
                  icon: Icons.star_outline,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
