import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../domain/models/sleep_night.dart';
import '../../domain/models/sleep_schedule.dart';
import '../../domain/models/sleep_source.dart';
import '../../state/providers.dart';
import '../common/app_widgets.dart';

/// Opens the morning check-in for [nightOf], pre-filled with the plan so the
/// common case ("roughly as intended") is two taps.
Future<void> showLogNightSheet(
  BuildContext context, {
  required DateTime nightOf,
  required SleepSchedule schedule,
  SleepNight? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundBottom,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => LogNightSheet(
      nightOf: nightOf,
      schedule: schedule,
      existing: existing,
    ),
  );
}

class LogNightSheet extends ConsumerStatefulWidget {
  const LogNightSheet({
    super.key,
    required this.nightOf,
    required this.schedule,
    this.existing,
  });

  final DateTime nightOf;
  final SleepSchedule schedule;
  final SleepNight? existing;

  @override
  ConsumerState<LogNightSheet> createState() => _LogNightSheetState();
}

class _LogNightSheetState extends ConsumerState<LogNightSheet> {
  late TimeOfDay _asleep;
  late TimeOfDay _woke;
  int? _quality;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _asleep = existing?.asleepAt != null
        ? TimeOfDay.fromDateTime(existing!.asleepAt!)
        : TimeOfDay(
            hour: widget.schedule.bedtime.hour,
            minute: widget.schedule.bedtime.minute,
          );
    _woke = existing?.wokeAt != null
        ? TimeOfDay.fromDateTime(existing!.wokeAt!)
        : TimeOfDay(
            hour: widget.schedule.wakeTime.hour,
            minute: widget.schedule.wakeTime.minute,
          );
    _quality = existing?.quality;
    _noteController.text = existing?.note ?? '';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// An evening time belongs to the day before the wake date; an after-midnight
  /// time belongs to the wake date itself.
  DateTime get _asleepAt {
    final base = _asleep.hour >= 12
        ? widget.nightOf.subtract(const Duration(days: 1))
        : widget.nightOf;
    return DateTime(base.year, base.month, base.day, _asleep.hour, _asleep.minute);
  }

  DateTime get _wokeAt => DateTime(
        widget.nightOf.year,
        widget.nightOf.month,
        widget.nightOf.day,
        _woke.hour,
        _woke.minute,
      );

  Duration get _duration => _wokeAt.difference(_asleepAt);

  bool get _isValid => _duration.inMinutes > 0 && _duration.inHours < 20;

  @override
  Widget build(BuildContext context) {
    final preview = _preview();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('How did you sleep?',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              _nightLabel(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: 'Fell asleep',
                    value: _asleep,
                    icon: Icons.bedtime_outlined,
                    onChanged: (v) => setState(() => _asleep = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeField(
                    label: 'Woke up',
                    value: _woke,
                    icon: Icons.wb_sunny_outlined,
                    onChanged: (v) => setState(() => _woke = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            preview,
            const SizedBox(height: 22),
            const SectionLabel('How rested do you feel?'),
            _QualityPicker(
              value: _quality,
              onChanged: (v) => setState(() => _quality = v),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _noteController,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Anything worth remembering? (optional)',
                hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _isValid ? _save : null,
              child: const Text('Save night'),
            ),
          ],
        ),
      ),
    );
  }

  /// Live feedback while the times are being adjusted, so the effect of a
  /// change is visible before saving.
  Widget _preview() {
    if (!_isValid) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.drifting.withValues(alpha: 0.5),
        child: const Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: AppColors.drifting),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Those times do not make a night. Check the wake time is after '
                'the time you fell asleep.',
                style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.drifting),
              ),
            ),
          ],
        ),
      );
    }

    final night = SleepNight(
      nightOf: widget.nightOf,
      asleepAt: _asleepAt,
      wokeAt: _wokeAt,
      recordedAt: _wokeAt,
      updatedAt: _wokeAt,
    );
    final adherence = adherenceFor(night, widget.schedule);
    final color = adherence == null
        ? AppColors.accent
        : AppColors.forBand(adherence.band);

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderColor: color.withValues(alpha: 0.4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDuration(_duration),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                adherence == null
                    ? 'in bed'
                    : '${formatSignedDuration(adherence.delta)} vs goal',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          const Spacer(),
          if (adherence != null)
            BandChip(label: adherence.band.label, color: color),
        ],
      ),
    );
  }

  String _nightLabel() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = widget.nightOf;
    return 'Night of ${months[d.month - 1]} ${d.day}';
  }

  Future<void> _save() async {
    final note = _noteController.text.trim();
    await ref.read(sleepActionsProvider).logNight(
          nightOf: widget.nightOf,
          asleepAt: _asleepAt,
          wokeAt: _wokeAt,
          quality: _quality,
          note: note.isEmpty ? null : note,
          source: widget.existing?.source == SleepSource.bedButton
              ? SleepSource.bedButton
              : SleepSource.manual,
        );
    if (mounted) Navigator.of(context).pop();
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onChanged,
  });

  final String label;
  final TimeOfDay value;
  final IconData icon;
  final ValueChanged<TimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: value);
        if (picked != null) onChanged(picked);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value.format(context),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QualityPicker extends StatelessWidget {
  const _QualityPicker({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  static const _labels = ['Awful', 'Poor', 'OK', 'Good', 'Great'];
  static const _icons = [
    Icons.sentiment_very_dissatisfied,
    Icons.sentiment_dissatisfied,
    Icons.sentiment_neutral,
    Icons.sentiment_satisfied,
    Icons.sentiment_very_satisfied,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= 5; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(value == i ? null : i),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 46,
                    decoration: BoxDecoration(
                      color: value == i
                          ? AppColors.accent.withValues(alpha: 0.18)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: value == i ? AppColors.accent : AppColors.outline,
                      ),
                    ),
                    child: Icon(
                      _icons[i - 1],
                      color: value == i ? AppColors.accent : AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _labels[i - 1],
                    style: TextStyle(
                      fontSize: 10,
                      color: value == i ? AppColors.accent : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i < 5) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
