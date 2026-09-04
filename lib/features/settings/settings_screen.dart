import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/models/sleep_schedule.dart';
import '../../state/providers.dart';
import '../common/app_widgets.dart';
import 'schedule_editor.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider).value;
    if (schedule == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final actions = ref.read(sleepActionsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          ScheduleEditor(
            schedule: schedule,
            onChanged: actions.saveSchedule,
          ),
          const SizedBox(height: 24),
          const SectionLabel('Reminders'),
          _ReminderSettings(schedule: schedule, onChanged: actions.saveSchedule),
          const SizedBox(height: 24),
          const SectionLabel('Data'),
          _DataSettings(schedule: schedule),
          const SizedBox(height: 24),
          const _AboutCard(),
        ],
      ),
    );
  }
}

class _ReminderSettings extends ConsumerWidget {
  const _ReminderSettings({required this.schedule, required this.onChanged});

  final SleepSchedule schedule;
  final ValueChanged<SleepSchedule> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          _ToggleRow(
            title: 'Wind down',
            subtitle:
                '${formatDuration(schedule.windDownLead)} before bedtime',
            value: schedule.windDownEnabled,
            onChanged: (v) => onChanged(schedule.copyWith(windDownEnabled: v)),
          ),
          const _RowDivider(),
          _ToggleRow(
            title: 'Screens off',
            subtitle:
                '${formatDuration(schedule.noScreensLead)} before bedtime',
            value: schedule.noScreensEnabled,
            onChanged: (v) => onChanged(schedule.copyWith(noScreensEnabled: v)),
          ),
          const _RowDivider(),
          _ToggleRow(
            title: 'Bedtime',
            subtitle: 'At ${schedule.bedtime.format()}',
            value: schedule.bedtimeEnabled,
            onChanged: (v) => onChanged(schedule.copyWith(bedtimeEnabled: v)),
          ),
          const _RowDivider(),
          _ToggleRow(
            title: 'Morning check-in',
            subtitle:
                '${formatDuration(schedule.checkInDelay)} after your wake time',
            value: schedule.checkInEnabled,
            onChanged: (v) => onChanged(schedule.copyWith(checkInEnabled: v)),
          ),
          const _RowDivider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18),
            title: const Text(
              'Allow notifications',
              style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
            ),
            subtitle: const Text(
              'Reminders need permission from the system.',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            onTap: () async {
              final service = ref.read(notificationServiceProvider);
              await service.requestPermissions();
              await service.reschedule(schedule, ref.read(clockProvider).now());
            },
          ),
          // Exact alarms are an Android restriction. Every other platform
          // schedules precisely on its own, so the row would be a dead control.
          if (defaultTargetPlatform == TargetPlatform.android) ...[
            const _RowDivider(),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 18),
              title: const Text(
                'Exact reminder times',
                style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
              ),
              subtitle: const Text(
                'Optional. Without it reminders can arrive a few minutes late.',
                style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
              ),
              trailing: const Icon(Icons.open_in_new,
                  size: 18, color: AppColors.textTertiary),
              onTap: () async {
                final service = ref.read(notificationServiceProvider);
                await service.requestExactAlarms();
                await service.reschedule(
                    schedule, ref.read(clockProvider).now());
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _DataSettings extends ConsumerWidget {
  const _DataSettings({required this.schedule});

  final SleepSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(sleepActionsProvider);

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18),
            leading: const Icon(Icons.auto_graph, color: AppColors.accent),
            title: const Text(
              'Load sample history',
              style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
            ),
            subtitle: const Text(
              'Three weeks of example nights.',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
            onTap: () async {
              await actions.loadSampleData(schedule);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sample history loaded')),
                );
              }
            },
          ),
          const _RowDivider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18),
            leading: const Icon(Icons.delete_outline, color: AppColors.textTertiary),
            title: const Text(
              'Clear all nights',
              style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
            ),
            subtitle: const Text(
              'Keeps your schedule, removes the history.',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
            onTap: () => _confirmClear(context, actions),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, SleepActions actions) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('Clear all nights?'),
        content: const Text('Every logged night is removed. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await actions.clearHistory();
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.accent,
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: Divider(),
      );
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How the score works',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Each night is scored on two things: how close the total was to '
            'your goal, and how close your bedtime and wake time were to your '
            'plan. Sleeping a little over goal is never penalised, and a short '
            'night is never marked as a failure — sleep anxiety makes sleep '
            'worse, not better.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
