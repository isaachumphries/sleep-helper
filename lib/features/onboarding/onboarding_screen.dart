import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/models/sleep_schedule.dart';
import '../../state/providers.dart';
import '../settings/schedule_editor.dart';

/// First run: set a goal and a window, and nothing else. Every other setting
/// has a sensible default and can wait.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  SleepSchedule _schedule = const SleepSchedule();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          const Icon(Icons.nightlight_round, size: 36, color: AppColors.accent),
          const SizedBox(height: 20),
          Text(
            'Let\'s set your\nsleep plan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 30,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Two decisions and you are done. You can change either of them at '
            'any time.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          ScheduleEditor(
            schedule: _schedule,
            onChanged: (value) => setState(() => _schedule = value),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _saving ? null : _start,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Start tracking'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _saving ? null : () => _start(withSampleData: true),
            child: const Text(
              'Start with sample history',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _start({bool withSampleData = false}) async {
    setState(() => _saving = true);

    // Everything is resolved before the first await: saving the schedule makes
    // the root swap this screen out for the main shell, which disposes this
    // State — and `ref` cannot be touched after that.
    final actions = ref.read(sleepActionsProvider);
    final notifications = ref.read(notificationServiceProvider);
    final now = ref.read(clockProvider).now();

    await actions.saveSchedule(_schedule);
    if (withSampleData) await actions.loadSampleData(_schedule);

    // Asked here rather than on the first home screen: finishing setup is the
    // moment the request makes sense, and it keeps the dashboard uninterrupted.
    await notifications.requestPermissions();
    await notifications.reschedule(_schedule, now);
  }
}
