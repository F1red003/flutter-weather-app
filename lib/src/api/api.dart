/// Construit les URLs de l'API OpenWeatherMap.
///
/// Cette classe ne fait aucun appel réseau : elle centralise uniquement la
/// construction des [Uri] (hôte, chemin, paramètres de requête), ce qui la
/// rend facile à tester et à faire évoluer.
class OpenWeatherMapAPI {
  OpenWeatherMapAPI(this.apiKey);
  final String apiKey;

  static const String _apiBaseUrl = "api.openweathermap.org";
  static const String _apiPath = "/data/2.5/";

  /// URL de la météo actuelle pour [city].
  Uri weather(String city) => _buildUri(
    endpoint: "weather",
    parametersBuilder: () => cityQueryParameters(city),
  );

  /// URL des prévisions (relevés toutes les 3 heures) pour [city].
  Uri forecast(String city) => _buildUri(
    endpoint: "forecast",
    parametersBuilder: () => cityQueryParameters(city),
  );

  Uri _buildUri({
    required String endpoint,
    required Map<String, dynamic> Function() parametersBuilder,
  }) {
    return Uri(
      scheme: "https",
      host: _apiBaseUrl,
      path: "$_apiPath$endpoint",
      queryParameters: parametersBuilder(),
    );
  }

  /// Paramètres communs : ville recherchée, clé API et unité Celsius.
  Map<String, dynamic> cityQueryParameters(String city) => {
    "q": city,
    "appid": apiKey,
    "units": "metric",
  };
}
