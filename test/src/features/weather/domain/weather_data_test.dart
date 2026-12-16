import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/src/features/weather/domain/forecast/forecast.dart';
import 'package:weather_app/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather_data.dart';

Weather buildWeather({
  double temp = 282.55,
  int dt = 1560350645,
  String icon = '01d',
}) {
  return Weather(
    weatherParams: WeatherParams(temp: temp, tempMin: 280.37, tempMax: 284.26),
    weatherInfo: [
      WeatherInfo(main: 'Clear', description: 'clear sky', icon: icon),
    ],
    dt: dt,
  );
}

void main() {
  group('WeatherData.from', () {
    test("mappe les champs de l'API vers le modèle d'affichage", () {
      final data = WeatherData.from(buildWeather());

      expect(data.temp.celsius, 282.55);
      expect(data.minTemp.celsius, 280.37);
      expect(data.maxTemp.celsius, 284.26);
      expect(data.description, 'Clear');
      expect(data.icon, '01d');
      expect(data.iconUrl, 'https://openweathermap.org/img/wn/01d@2x.png');
      expect(data.date, DateTime.fromMillisecondsSinceEpoch(1560350645 * 1000));
    });
  });

  group('ForecastData', () {
    test('convertit chaque entrée de la prévision', () {
      final forecast = Forecast(
        list: [buildWeather(), buildWeather(temp: 280.0)],
      );

      final data = ForecastData.from(forecast);

      expect(data.list, hasLength(2));
      expect(data.list[1].temp.celsius, 280.0);
    });

    test(
      'daily garde un relevé tous les 8 points (indices 0, 8, 16, 24, 32)',
      () {
        final forecast = Forecast(
          list: [
            for (var i = 0; i < 40; i++)
              buildWeather(temp: 270.0 + i, dt: 1000 + i),
          ],
        );

        final daily = ForecastData.from(forecast).daily;

        expect(daily, hasLength(5));
        expect(daily.map((data) => data.temp.celsius).toList(), [
          270.0,
          278.0,
          286.0,
          294.0,
          302.0,
        ]);
      },
    );

    test("daily ne plante pas si l'API renvoie moins de 5 jours", () {
      final forecast = Forecast(
        list: [buildWeather(), buildWeather(), buildWeather()],
      );

      expect(ForecastData.from(forecast).daily, hasLength(1));
    });
  });
}
