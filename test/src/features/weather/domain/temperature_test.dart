import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/src/features/weather/domain/temperature.dart';

void main() {
  group('Temperature', () {
    test('convertit les Fahrenheit en Celsius', () {
      expect(Temperature.fahrenheit(32).celsius, closeTo(0, 0.0001));
      expect(Temperature.fahrenheit(212).celsius, closeTo(100, 0.0001));
    });

    test('convertit les Kelvin en Celsius', () {
      expect(
        Temperature.kelvin(Temperature.absoluteZero).celsius,
        closeTo(0, 0.0001),
      );
      expect(Temperature.kelvin(373.15).celsius, closeTo(100, 0.0001));
    });

    test('convertit les Celsius en Fahrenheit', () {
      expect(const Temperature.celsius(0).fahrenheit, closeTo(32, 0.0001));
      expect(const Temperature.celsius(100).fahrenheit, closeTo(212, 0.0001));
    });
  });
}
