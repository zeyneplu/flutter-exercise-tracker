/// Calendar-day key for storing a checklist, e.g. `2026-01-05`.
///
/// Uses the device's local date, so "today" matches what the user sees.
String dateKey(DateTime moment) {
  final local = moment.toLocal();
  String pad(int value, int width) => value.toString().padLeft(width, '0');
  return '${pad(local.year, 4)}-${pad(local.month, 2)}-${pad(local.day, 2)}';
}
