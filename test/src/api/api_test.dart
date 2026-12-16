import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/src/api/api.dart';

void main() {
  group('OpenWeatherMapAPI', () {
    final api = OpenWeatherMapAPI('test-key');

    test("construit l'URL de la météo actuelle", () {
      final uri = api.weather('London');

      expect(uri.scheme, 'https');
      expect(uri.host, 'api.openweathermap.org');
      expect(uri.path, '/data/2.5/weather');
      expect(uri.queryParameters, {
        'q': 'London',
        'appid': 'test-key',
        'units': 'metric',
      });
    });

    test("construit l'URL des prévisions", () {
      final uri = api.forecast('Paris');

      expect(uri.scheme, 'https');
      expect(uri.path, '/data/2.5/forecast');
      expect(uri.queryParameters['q'], 'Paris');
      expect(uri.queryParameters['units'], 'metric');
    });

    test('encode correctement les villes avec espaces', () {
      final uri = api.weather('New York');

      expect(uri.queryParameters['q'], 'New York');
      expect(uri.toString(), contains('q=New+York'));
    });
  });
}
