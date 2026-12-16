# Météo — Application Flutter (Riverpod & OpenWeatherMap)

[![CI](https://github.com/F1red003/flutter-weather-app/actions/workflows/ci.yaml/badge.svg)](https://github.com/F1red003/flutter-weather-app/actions/workflows/ci.yaml)
![Flutter](https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14.3-0175C2?logo=dart&logoColor=white)
![Licence](https://img.shields.io/badge/licence-MIT-green)

<img src=".github/images/weather-forecast.png" alt="Aperçu de l'application Météo" width="320">

Application mobile Flutter qui affiche la météo actuelle et les prévisions sur 5 jours d'une ville, à partir de l'API [OpenWeatherMap](https://openweathermap.org/api).

## Fonctionnalités

- Météo actuelle : température, minimum / maximum, condition et icône
- Prévisions sur 5 jours (un relevé par jour, calculé à partir des données toutes les 3 h)
- Recherche par ville (bouton « search » ou validation au clavier)
- États de chargement et messages d'erreur explicites (clé invalide, ville introuvable, hors connexion, erreur inattendue)
- Icônes météo mises en cache grâce à `cached_network_image`

## Stack technique

| Rôle | Outil |
|---|---|
| Framework | Flutter 3.50.3 / Dart 3.14.3 |
| Composants d'interface | Material UI (`material_ui`) |
| Gestion d'état | Riverpod 2.6 (`flutter_riverpod`) |
| Réseau | `http` + API REST OpenWeatherMap |
| Modèles & sérialisation JSON | Freezed 4 + `json_serializable` |
| Images | `cached_network_image` |
| Tests | `flutter_test`, `mocktail` |
| Intégration continue | GitHub Actions (analyse statique + tests) |

## Architecture

Le projet suit une architecture en couches, organisée par fonctionnalité (`feature-first`) :

```mermaid
flowchart LR
  UI["Présentation<br/>WeatherPage, CitySearchBox,<br/>CurrentWeather, FiveDayForecast"]
  APP["Application<br/>cityProvider, currentWeatherProvider,<br/>forecastProvider"]
  DATA["Data<br/>HttpWeatherRepository,<br/>OpenWeatherMapAPI, APIException"]
  DOMAIN["Domain<br/>Weather, Forecast,<br/>WeatherData, ForecastData, Temperature"]
  API[(API OpenWeatherMap)]

  UI -->|"ref.watch"| APP
  APP --> DATA
  DATA --> DOMAIN
  APP --> DOMAIN
  DATA -->|HTTP / JSON| API
```

- **Domain** : entités métier immuables (`Weather`, `Forecast`) générées avec Freezed, modèles d'affichage (`WeatherData`, `ForecastData`) et conversion de températures (`Temperature`). Aucune dépendance à Flutter, au réseau ou à l'interface.
- **Data** : `OpenWeatherMapAPI` construit les URLs, `HttpWeatherRepository` appelle l'API, décode le JSON et traduit les erreurs HTTP / réseau en exceptions typées (`APIException` scellée). Le provider `weatherRepositoryProvider` injecte le repository.
- **Application** : `cityProvider` stocke la ville recherchée ; `currentWeatherProvider` et `forecastProvider` (`FutureProvider.autoDispose`) chargent les données et se rechargent automatiquement quand la ville change.
- **Présentation** : widgets `ConsumerWidget` / `ConsumerStatefulWidget` qui écoutent les providers et affichent les états `loading` / `data` / `error` via `AsyncValue.when`.

### Arborescence

```text
lib/
├── main.dart                                  # ProviderScope + MaterialApp
└── src/
    ├── api/
    │   └── api.dart                           # Construction des URLs OpenWeatherMap
    ├── constants/
    │   └── app_colors.dart                    # Palette de l'application
    └── features/
        └── weather/
            ├── application/
            │   └── providers.dart             # cityProvider, currentWeatherProvider, forecastProvider
            ├── data/
            │   ├── api_exception.dart         # Erreurs métier (sealed class)
            │   └── weather_repository.dart    # Repository HTTP + injection Riverpod
            ├── domain/
            │   ├── temperature.dart           # Conversions °C / °F / K
            │   ├── forecast/                  # Forecast, ForecastData, code généré
            │   └── weather/                   # Weather, WeatherData, code généré
            └── presentation/
                ├── weather_page.dart          # Écran principal
                ├── city_search_box.dart       # Recherche de ville
                ├── current_weather.dart       # Météo actuelle
                ├── five_day_forecast.dart     # Prévisions 5 jours
                └── weather_icon_image.dart    # Icône mise en cache
test/                                          # 23 tests unitaires et de widgets
```

## Lancer le projet

### Prérequis

- Flutter 3.50.3 (canal stable) et Dart 3.14.3
- Une clé API OpenWeatherMap gratuite : inscription sur [openweathermap.org](https://home.openweathermap.org/users/sign_up), puis clé disponible sur la page [API keys](https://home.openweathermap.org/api_keys)

### Installation

```bash
flutter pub get
```

### Exécution

La clé API est lue via `String.fromEnvironment('API_KEY')` et n'est jamais stockée dans le dépôt :

```bash
flutter run --dart-define=API_KEY=ta_cle_api
```

Sans clé, l'application compile et les tests passent, mais l'écran affiche le message d'erreur « Invalid API key ».

### Qualité

```bash
flutter analyze                                   # analyse statique (0 problème attendu)
flutter test                                      # tests unitaires et de widgets
dart format --output=none --set-exit-if-changed lib test
```

### Régénérer le code (Freezed / json_serializable)

```bash
dart run build_runner build --delete-conflicting-outputs
```

> `pubspec.yaml` contient un `dependency_overrides` temporaire sur `analyzer: 14.3.0` : `build_runner 2.17.1` n'est pas encore compatible avec `analyzer >= 14.4`.

## Tests et intégration continue

Le workflow GitHub Actions [`.github/workflows/ci.yaml`](.github/workflows/ci.yaml) lance `flutter analyze` puis `flutter test` sur chaque push vers `main` et sur chaque pull request.

Les tests couvrent :

- la construction des URLs de l'API (`test/src/api/api_test.dart`) ;
- le repository HTTP : parsing JSON, gestion des codes 200 / 401 / 404 / 500 et des erreurs réseau (`test/src/features/weather/data/weather_repository_test.dart`) ;
- les conversions de températures (`temperature_test.dart`) ;
- le mapping des modèles et la sélection des prévisions quotidiennes (`weather_data_test.dart`) ;
- l'interaction de l'utilisateur avec la barre de recherche et la propagation dans Riverpod (`city_search_box_test.dart`) ;
- les états `loading` et `error` du widget de météo actuelle, via une surcharge de provider (`current_weather_test.dart`).

## Plateformes

Les dossiers de plateforme (Android, iOS, web, macOS) ont été régénérés avec Flutter 3.50.3 (identifiants `com.f1red003.weather_app` / `com.f1red003.weatherApp`).

> Sur Windows, si Smart App Control est activé, les exécutables non signés du SDK Flutter (`dartaotruntime.exe`, `flutter_tester.exe`) peuvent être bloqués : autorisez le dossier du SDK ou utilisez la CI / un autre poste pour lancer les tests.

## Origine du projet et licence

Ce projet est une version modernisée et enrichie du projet open source [open_weather_example_flutter](https://github.com/bizz84/open_weather_example_flutter) d'Andrea Bizzotto, distribué sous licence MIT. L'historique Git conserve ses commits d'origine.

Apports de cette version :

- migration vers Flutter 3.50.3, Material UI, Riverpod 2.6 et Freezed 4 ;
- régénération des projets de plateforme (Gradle Kotlin DSL, AGP 9, iOS / macOS à jour) et renommage du paquet en `weather_app` ;
- refonte de la gestion d'erreurs (exceptions typées avec message lisible) et correction de la sélection des prévisions quotidiennes ;
- simplification de la configuration de la clé API (`--dart-define`) ;
- ajout de tests unitaires et de widgets, et d'une CI GitHub Actions fonctionnelle ;
- documentation en français.

Voir [LICENSE.md](LICENSE.md) pour les termes de la licence MIT.
