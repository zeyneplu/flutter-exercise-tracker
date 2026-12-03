import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/logic/greeting.dart';

DateTime at(int hour, [int minute = 0]) => DateTime(2026, 3, 10, hour, minute);

void main() {
  group('greetingFor time of day', () {
    const cases = <(int, int, String)>[
      (0, 0, 'Good morning'),
      (11, 59, 'Good morning'),
      (12, 0, 'Good afternoon'),
      (16, 59, 'Good afternoon'),
      (17, 0, 'Good evening'),
      (23, 59, 'Good evening'),
    ];
    for (final (hour, minute, want) in cases) {
      test('$hour:${minute.toString().padLeft(2, '0')} -> $want', () {
        expect(greetingFor(at(hour, minute)), want);
      });
    }
  });

  group('greetingFor name', () {
    test('adds the name after a comma', () {
      expect(greetingFor(at(9), name: 'Ayse'), 'Good morning, Ayse');
    });

    test('trims surrounding whitespace from the name', () {
      expect(greetingFor(at(18), name: '  Ayse \n'), 'Good evening, Ayse');
    });

    test('a blank name is treated as no name', () {
      expect(greetingFor(at(13), name: '   '), 'Good afternoon');
    });
  });
}
