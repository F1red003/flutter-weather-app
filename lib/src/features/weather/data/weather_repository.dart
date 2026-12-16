import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/src/api/api.dart';
import 'package:weather_app/src/features/weather/data/api_exception.dart';
import 'package:weather_app/src/features/weather/domain/forecast/forecast.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather.dart';

/// Dépôt (repository) qui interroge l'API OpenWeatherMap via un [http.Client].
///
/// Il isole le reste de l'application des détails réseau :
/// - construction de l'URL via [OpenWeatherMapAPI] ;
/// - décodage du JSON et mapping vers les entités du domaine ([Weather],
///   [Forecast]) ;
/// - traduction des erreurs HTTP et réseau en [APIException] typées.
class HttpWeatherRepository {
  HttpWeatherRepository({required this.api, required this.client});
  final OpenWeatherMapAPI api;
  final http.Client client;

  Future<Forecast> getForecast({required String city}) => _getData(
    uri: api.forecast(city),
    builder: (data) => Forecast.fromJson(data),
  );

  Future<Weather> getWeather({required String city}) => _getData(
    uri: api.weather(city),
    builder: (data) => Weather.fromJson(data),
  );

  Future<T> _getData<T>({
    required Uri uri,
    required T Function(dynamic data) builder,
  }) async {
    try {
      final response = await client.get(uri);
      switch (response.statusCode) {
        case 200:
          final data = json.decode(response.body);
          return builder(data);
        case 401:
          throw InvalidApiKeyException();
        case 404:
          throw CityNotFoundException();
        default:
          throw UnknownException();
      }
    } on http.ClientException {
      // Erreur réseau (DNS, connexion refusée, etc.) : le client HTTP la
      // remonte sous forme de ClientException.
      throw NoInternetConnectionException();
    }
  }
}

/// Injection de dépendance : fournit le repository (et donc le client HTTP)
/// aux providers qui en dépendent. Les tests peuvent surcharger ce provider
/// avec un faux repository.
final weatherRepositoryProvider = Provider<HttpWeatherRepository>((ref) {
  // Clé fournie au moment du lancement :
  // flutter run --dart-define=API_KEY=ta_cle
  const apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: 'YOUR_API_KEY',
  );
  final client = http.Client();
  ref.onDispose(client.close);
  return HttpWeatherRepository(api: OpenWeatherMapAPI(apiKey), client: client);
});
