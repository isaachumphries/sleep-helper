import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../domain/models/sleep_schedule.dart';

/// The evening's three prompts laid out in order, so the plan is visible even
/// on a device where notifications are switched off.
class NudgeTimeline extends StatelessWidget {
  const NudgeTimeline({
    super.key,
    required this.schedule,
    required this.bedtime,
    required this.now,
  });

  final SleepSchedule schedule;
  final DateTime bedtime;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final steps = <_Step>[
      if (schedule.windDownEnabled)
        _Step(
          label: 'Wind down',
          at: bedtime.subtract(schedule.windDownLead),
          icon: Icons.self_improvement_outlined,
        ),
      if (schedule.noScreensEnabled)
        _Step(
          label: 'Screens off',
          at: bedtime.subtract(schedule.noScreensLead),
          icon: Icons.phonelink_erase_outlined,
        ),
      if (schedule.bedtimeEnabled)
        _Step(label: 'Bedtime', at: bedtime, icon: Icons.bedtime_outlined),
    ];

    if (steps.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(child: _StepView(step: steps[i], done: now.isAfter(steps[i].at))),
          if (i < steps.length - 1)
            Container(
              width: 18,
              height: 1,
              margin: const EdgeInsets.only(bottom: 22),
              color: AppColors.outline,
            ),
        ],
      ],
    );
  }
}

class _Step {
  const _Step({required this.label, required this.at, required this.icon});

  final String label;
  final DateTime at;
  final IconData icon;
}

class _StepView extends StatelessWidget {
  const _StepView({required this.step, required this.done});

  final _Step step;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.textTertiary : AppColors.accent;
    final hour = TimeOfDay.fromDateTime(step.at).format(context);

    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.14),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Icon(step.icon, size: 18, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          hour,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: done ? AppColors.textTertiary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          step.label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
        ),
      ],
    );
  }
}
