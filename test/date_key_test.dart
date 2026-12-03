import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/logic/date_key.dart';

void main() {
  group('dateKey', () {
    test('formats a local date as YYYY-MM-DD with zero padding', () {
      expect(dateKey(DateTime(2026, 1, 5, 9, 30)), '2026-01-05');
    });

    test(
      'ignores the time of day: one minute before midnight is still that day',
      () {
        expect(dateKey(DateTime(2026, 12, 31, 23, 59)), '2026-12-31');
      },
    );

    test('midnight starts the new day', () {
      expect(dateKey(DateTime(2027, 1, 1)), '2027-01-01');
    });

    test('pads the year to four digits', () {
      expect(dateKey(DateTime(987, 3, 4)), '0987-03-04');
    });

    test(
      'a UTC instant is keyed by the local calendar date, not the UTC one',
      () {
        // 2026-06-15 23:30 UTC is already 06-16 east of UTC and still 06-15 west of it.
        final utc = DateTime.utc(2026, 6, 15, 23, 30);
        expect(dateKey(utc), dateKey(utc.toLocal()));
      },
    );
  });
}
