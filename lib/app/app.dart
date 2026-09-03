import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/sleep_schedule.dart';
import '../features/common/app_widgets.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/trends/trends_screen.dart';
import '../state/providers.dart';
import 'theme.dart';

class SleepHelperApp extends StatelessWidget {
  const SleepHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep Helper',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _Root(),
    );
  }
}

/// Shows onboarding until a schedule exists, then the main shell. The absence
/// of a stored schedule is the first-run signal, so there is no separate flag
/// that could disagree with the data.
class _Root extends ConsumerStatefulWidget {
  const _Root();

  @override
  ConsumerState<_Root> createState() => _RootState();
}

class _RootState extends ConsumerState<_Root> {
  bool _nudgesArmed = false;

  /// Android clears every pending alarm on reboot, so the rolling window is
  /// re-armed once per launch as well as on every schedule change.
  Future<void> _armNudges(SleepSchedule schedule) async {
    if (_nudgesArmed) return;
    _nudgesArmed = true;

    // Re-arms only; permission is requested once, at the end of onboarding.
    final service = ref.read(notificationServiceProvider);
    await service.init();
    await service.reschedule(schedule, ref.read(clockProvider).now());
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(scheduleProvider);

    return NightBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: schedule.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(
            icon: Icons.error_outline,
            title: 'Could not load your plan',
            message: '$error',
          ),
          data: (value) {
            if (value == null) return const OnboardingScreen();
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _armNudges(value));
            return const AppShell();
          },
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _screens = [HomeScreen(), TrendsScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: _screens[_index],
            ),
          ),
        ),
        NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.nightlight_outlined),
              selectedIcon: Icon(Icons.nightlight_round),
              label: 'Tonight',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined),
              selectedIcon: Icon(Icons.show_chart),
              label: 'Trend',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune),
              label: 'Settings',
            ),
          ],
        ),
      ],
    );
  }
}
