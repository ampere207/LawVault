// Display formatting. Times are stored in UTC and shown in Asia/Kolkata by default (spec §8.3).
// IST is a fixed UTC+05:30 offset with no daylight saving, so no tz database is needed for the default zone.

const _istOffset = Duration(hours: 5, minutes: 30);
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// `14 Mar 2026, 14:03:22 IST`, or `14:03:22` when [compact].
String formatInstant(DateTime instant, {bool compact = false}) {
  final t = instant.toUtc().add(_istOffset);
  final time = '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';
  if (compact) return time;
  return '${_two(t.day)} ${_months[t.month - 1]} ${t.year}, $time IST';
}

/// `±2 s` · `±3 min` · `±1 h`; null when unknown.
String? formatUncertainty(double? sec) {
  if (sec == null || sec.isNaN || sec < 0) return null;
  if (sec < 90) return '±${sec.round()} s';
  if (sec < 3600) return '±${(sec / 60).round()} min';
  return '±${(sec / 3600).round()} h';
}
