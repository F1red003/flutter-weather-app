import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather.dart';

part 'forecast.freezed.dart';
part 'forecast.g.dart';

/// Réponse de l'endpoint `forecast` : une liste de relevés (toutes les 3 h).
@freezed
abstract class Forecast with _$Forecast {
  const factory Forecast({required List<Weather> list}) = _Forecast;

  factory Forecast.fromJson(Map<String, dynamic> json) =>
      _$ForecastFromJson(json);
}
