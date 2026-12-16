import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/src/features/weather/application/providers.dart';
import 'package:weather_app/src/features/weather/data/api_exception.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather_data.dart';
import 'package:weather_app/src/features/weather/presentation/current_weather.dart';

void main() {
  testWidgets('affiche le chargement puis le message d\'erreur du provider', (
    tester,
  ) async {
    final completer = Completer<WeatherData>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentWeatherProvider.overrideWith((ref) => completer.future),
        ],
        child: const MaterialApp(home: Scaffold(body: CurrentWeather())),
      ),
    );

    // État loading : le Future n'est pas encore résolu.
    expect(find.text('London'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // État error : le provider échoue avec une erreur métier typée.
    completer.completeError(CityNotFoundException());
    await tester.pumpAndSettle();

    expect(find.text('City not found'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('affiche directement l\'erreur si le provider échoue', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentWeatherProvider.overrideWith(
            (ref) => Future<WeatherData>.error(InvalidApiKeyException()),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: CurrentWeather())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Invalid API key'), findsOneWidget);
  });
}
