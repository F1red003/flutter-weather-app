import 'package:weather_app/src/features/weather/domain/temperature.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather.dart';

/// Modèle dérivé, prêt à être affiché par l'interface.
class WeatherData {
  WeatherData({
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.date,
    required this.icon,
  });

  /// Transforme l'entité brute de l'API en données d'affichage :
  /// températures en Celsius, date lisible et nom de l'icône.
  factory WeatherData.from(Weather weather) {
    final info = weather.weatherInfo.first;
    return WeatherData(
      temp: Temperature.celsius(weather.weatherParams.temp),
      minTemp: Temperature.celsius(weather.weatherParams.tempMin),
      maxTemp: Temperature.celsius(weather.weatherParams.tempMax),
      description: info.main,
      date: DateTime.fromMillisecondsSinceEpoch(weather.dt * 1000),
      icon: info.icon,
    );
  }

  final Temperature temp;
  final Temperature minTemp;
  final Temperature maxTemp;
  final String description;
  final DateTime date;
  final String icon;

  String get iconUrl => "https://openweathermap.org/img/wn/$icon@2x.png";
}
