import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather.freezed.dart';
part 'weather.g.dart';

/// Températures renvoyées dans le champ `main` de la réponse OpenWeatherMap
/// (en Celsius grâce au paramètre `units=metric` de la requête).
@freezed
abstract class WeatherParams with _$WeatherParams {
  const factory WeatherParams({
    required double temp,
    @JsonKey(name: 'temp_min') required double tempMin,
    @JsonKey(name: 'temp_max') required double tempMax,
  }) = _WeatherParams;

  factory WeatherParams.fromJson(Map<String, dynamic> json) =>
      _$WeatherParamsFromJson(json);
}

/// Description textuelle et nom de l'icône d'une condition météo.
@freezed
abstract class WeatherInfo with _$WeatherInfo {
  const factory WeatherInfo({
    required String main,
    required String description,
    required String icon,
  }) = _WeatherInfo;

  factory WeatherInfo.fromJson(Map<String, dynamic> json) =>
      _$WeatherInfoFromJson(json);
}

/// Entité météo telle que renvoyée par l'API (avant transformation en
/// [WeatherData] pour l'affichage).
@freezed
abstract class Weather with _$Weather {
  const factory Weather({
    @JsonKey(name: 'main') required WeatherParams weatherParams,
    @JsonKey(name: 'weather') required List<WeatherInfo> weatherInfo,
    required int dt,
  }) = _Weather;

  factory Weather.fromJson(Map<String, dynamic> json) =>
      _$WeatherFromJson(json);
}
