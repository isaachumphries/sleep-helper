/// Where a night's numbers came from, so the UI can be honest about confidence.
enum SleepSource {
  /// Typed in by hand, usually the morning after.
  manual,

  /// Captured from the "I'm going to bed" / "I'm up" taps.
  bedButton,

  /// Read from Health Connect (not yet wired up; see main-plan.md phase 7).
  healthConnect,

  /// Generated sample data.
  demo;

  String get label => switch (this) {
        SleepSource.manual => 'Logged by hand',
        SleepSource.bedButton => 'Tracked in app',
        SleepSource.healthConnect => 'From Health Connect',
        SleepSource.demo => 'Sample data',
      };

  static SleepSource parse(String raw) => SleepSource.values.firstWhere(
        (s) => s.name == raw,
        orElse: () => SleepSource.manual,
      );
}
