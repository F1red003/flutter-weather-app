import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/src/features/weather/presentation/weather_page.dart';

void main() {
  // ProviderScope est la racine de Riverpod : il stocke l'état des providers
  // (ville recherchée, météo, prévisions) pour toute l'application.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyleWithShadow = TextStyle(
      color: Colors.white,
      shadows: [
        BoxShadow(
          color: Colors.black12.withValues(alpha: 0.25),
          spreadRadius: 1,
          blurRadius: 4,
          offset: const Offset(0, 0.5),
        ),
      ],
    );
    return MaterialApp(
      title: 'Météo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        textTheme: TextTheme(
          displayLarge: textStyleWithShadow,
          displayMedium: textStyleWithShadow,
          displaySmall: textStyleWithShadow,
          headlineMedium: textStyleWithShadow,
          headlineSmall: textStyleWithShadow,
          titleMedium: const TextStyle(color: Colors.white),
          bodyMedium: const TextStyle(color: Colors.white),
          bodyLarge: const TextStyle(color: Colors.white),
          bodySmall: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ),
      home: const WeatherPage(),
    );
  }
}
