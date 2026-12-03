/// Greeting shown on the home screen, e.g. `Good morning, Ayse`.
///
/// Before noon is morning, noon until 5 pm is afternoon, from 5 pm is evening.
/// A blank [name] is ignored.
String greetingFor(DateTime now, {String? name}) {
  final hour = now.hour;
  final String base;
  if (hour < 12) {
    base = 'Good morning';
  } else if (hour < 17) {
    base = 'Good afternoon';
  } else {
    base = 'Good evening';
  }
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? base : '$base, $trimmed';
}
