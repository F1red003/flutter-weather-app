/// Hiérarchie scellée ([sealed]) des erreurs métier exposées par la couche data.
///
/// `sealed` permet au compilateur de vérifier que tout `switch` sur une
/// [APIException] traite exhaustivement tous les cas.
sealed class APIException implements Exception {
  APIException(this.message);

  /// Message lisible par l'utilisateur (affiché directement dans l'interface).
  final String message;

  @override
  String toString() => message;
}

/// La clé API est absente ou invalide (HTTP 401).
class InvalidApiKeyException extends APIException {
  InvalidApiKeyException() : super('Invalid API key');
}

/// L'appareil ne parvient pas à joindre l'API (pas de réseau, DNS, etc.).
class NoInternetConnectionException extends APIException {
  NoInternetConnectionException() : super('No Internet connection');
}

/// La ville demandée n'existe pas dans OpenWeatherMap (HTTP 404).
class CityNotFoundException extends APIException {
  CityNotFoundException() : super('City not found');
}

/// Toute autre erreur inattendue (HTTP 5xx, réponse inconnue, etc.).
class UnknownException extends APIException {
  UnknownException() : super('Some error occurred');
}
