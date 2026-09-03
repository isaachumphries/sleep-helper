import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/models/clock_time.dart';
import '../../domain/models/sleep_schedule.dart';
import '../common/app_widgets.dart';

/// The goal / bedtime / wake controls, shared by onboarding and settings so the
/// two can never drift apart.
class ScheduleEditor extends StatelessWidget {
  const ScheduleEditor({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  final SleepSchedule schedule;
  final ValueChanged<SleepSchedule> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Sleep goal'),
        AppCard(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatDuration(schedule.goal),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (schedule.goal == SleepSchedule.recommendedGoal)
                    const BandChip(
                      label: 'Recommended',
                      color: AppColors.onTrack,
                    )
                  else
                    GestureDetector(
                      onTap: () => onChanged(
                        schedule.copyWith(goal: SleepSchedule.recommendedGoal),
                      ),
                      child: const BandChip(
                        label: 'Use 8h',
                        color: AppColors.accentSoft,
                        icon: Icons.refresh,
                      ),
                    ),
                ],
              ),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.accent,
                  inactiveTrackColor: AppColors.outline,
                  thumbColor: AppColors.accent,
                  overlayColor: AppColors.accent.withValues(alpha: 0.15),
                  valueIndicatorColor: AppColors.surfaceHigh,
                ),
                child: Slider(
                  value: schedule.goal.inMinutes.toDouble(),
                  min: SleepSchedule.minGoal.inMinutes.toDouble(),
                  max: SleepSchedule.maxGoal.inMinutes.toDouble(),
                  divisions:
                      (SleepSchedule.maxGoal - SleepSchedule.minGoal).inMinutes ~/ 15,
                  label: formatDuration(schedule.goal),
                  onChanged: (value) => onChanged(
                    schedule.copyWith(goal: Duration(minutes: value.round())),
                  ),
                ),
              ),
              const Text(
                'Eight hours suits most adults, but the number that matters is '
                'the one you can actually keep.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionLabel('Your window'),
        Row(
          children: [
            Expanded(
              child: _TimeCard(
                label: 'Bedtime',
                icon: Icons.bedtime_outlined,
                value: schedule.bedtime,
                onChanged: (v) => onChanged(schedule.copyWith(bedtime: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TimeCard(
                label: 'Wake up',
                icon: Icons.alarm,
                value: schedule.wakeTime,
                onChanged: (v) => onChanged(schedule.copyWith(wakeTime: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _WindowSummary(schedule: schedule),
      ],
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final ClockTime value;
  final ValueChanged<ClockTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: value.hour, minute: value.minute),
        );
        if (picked != null) {
          onChanged(ClockTime.of(picked.hour, picked.minute));
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value.format(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Says plainly whether the chosen window can actually hold the goal. Hiding
/// that mismatch would let someone set a plan that cannot succeed.
class _WindowSummary extends StatelessWidget {
  const _WindowSummary({required this.schedule});

  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final fits = schedule.windowFitsGoal;
    final colour = fits ? AppColors.onTrack : AppColors.drifting;
    final message = fits
        ? 'That window gives you ${formatDuration(schedule.window)} in bed, '
            'enough for your goal.'
        : 'That window only gives you ${formatDuration(schedule.window)}, '
            '${formatDuration(schedule.windowSlack)} short of your goal.';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(fits ? Icons.check_circle_outline : Icons.info_outline,
            size: 16, color: colour),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: TextStyle(fontSize: 12, height: 1.45, color: colour),
          ),
        ),
      ],
    );
  }
}
