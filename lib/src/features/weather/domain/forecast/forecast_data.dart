import 'package:weather_app/src/features/weather/domain/forecast/forecast.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather_data.dart';

/// Modèle dérivé utilisé par l'interface pour les prévisions.
class ForecastData {
  const ForecastData(this.list);

  factory ForecastData.from(Forecast forecast) {
    return ForecastData(
      forecast.list.map((item) => WeatherData.from(item)).toList(),
    );
  }

  /// Tous les relevés renvoyés par l'API (un toutes les 3 heures).
  final List<WeatherData> list;

  /// Un point par jour : l'API renvoie 8 relevés par 24 h, on garde donc
  /// les indices 0, 8, 16, 24 et 32 (soit 5 jours).
  List<WeatherData> get daily => [
    for (var i = 0; i < list.length; i += 8) list[i],
  ];
}
