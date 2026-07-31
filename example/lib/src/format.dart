/// Formats counts and durations for display.
library;

/// `233` -> `3:53`, `3661` -> `1:01:01`. Empty string when [seconds] <= 0.
String formatDuration(int seconds) {
  if (seconds <= 0) return '';
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// `5_000_000` -> `5.0M`, `42_000` -> `42.0K`, `999` -> `999`.
/// Empty string when [count] is negative.
String formatCount(int count) {
  if (count < 0) return '';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
