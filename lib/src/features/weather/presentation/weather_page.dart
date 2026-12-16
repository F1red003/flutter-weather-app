import 'package:material_ui/material_ui.dart';
import 'package:weather_app/src/constants/app_colors.dart';
import 'package:weather_app/src/features/weather/presentation/city_search_box.dart';
import 'package:weather_app/src/features/weather/presentation/current_weather.dart';
import 'package:weather_app/src/features/weather/presentation/five_day_forecast.dart';

/// Écran unique de l'application : recherche de ville, météo actuelle et
/// prévisions sur 5 jours, sur un fond dégradé.
class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.rainGradient,
          ),
        ),
        child: const SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Spacer(),
              CitySearchBox(),
              Spacer(),
              CurrentWeather(),
              Spacer(),
              FiveDayForecast(),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
