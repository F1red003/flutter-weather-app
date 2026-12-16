import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/src/features/weather/data/weather_repository.dart';
import 'package:weather_app/src/features/weather/domain/forecast/forecast_data.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather_data.dart';

/// Ville saisie dans la barre de recherche (état mutable simple).
final cityProvider = StateProvider<String>((ref) {
  return 'London';
});

/// Météo actuelle de la ville sélectionnée.
///
/// `autoDispose` libère le cache dès que plus aucun widget n'écoute ce
/// provider ; `ref.watch(cityProvider)` relance automatiquement la requête
/// quand la ville change.
final currentWeatherProvider = FutureProvider.autoDispose<WeatherData>((
  ref,
) async {
  final city = ref.watch(cityProvider);
  final weather = await ref
      .watch(weatherRepositoryProvider)
      .getWeather(city: city);
  return WeatherData.from(weather);
});

/// Prévisions 5 jours (relevés toutes les 3 heures) de la ville sélectionnée.
final forecastProvider = FutureProvider.autoDispose<ForecastData>((ref) async {
  final city = ref.watch(cityProvider);
  final forecast = await ref
      .watch(weatherRepositoryProvider)
      .getForecast(city: city);
  return ForecastData.from(forecast);
});
