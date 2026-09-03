/// A source of "now" that can be swapped in tests.
///
/// Every piece of time-dependent logic takes a [Clock] instead of calling
/// [DateTime.now] directly. Without this, testing a sleep app means waiting for
/// real time to pass, and the suite breaks at midnight and across DST.
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock frozen at a fixed instant, for tests.
class FixedClock implements Clock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;
  void advance(Duration by) => _now = _now.add(by);
}
