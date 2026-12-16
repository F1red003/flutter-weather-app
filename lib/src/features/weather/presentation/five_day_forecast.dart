import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/src/features/weather/application/providers.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather_data.dart';
import 'package:weather_app/src/features/weather/presentation/weather_icon_image.dart';

/// Affiche les prévisions sur 5 jours (un relevé par jour) à partir du
/// provider [forecastProvider].
class FiveDayForecast extends ConsumerWidget {
  const FiveDayForecast({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastDataValue = ref.watch(forecastProvider);
    return forecastDataValue.when(
      data: (forecastData) =>
          _ForecastRow(weatherDataItems: forecastData.daily),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text(e.toString()),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow({required this.weatherDataItems});
  final List<WeatherData> weatherDataItems;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: weatherDataItems
          .map((data) => _ForecastDayItem(data: data))
          .toList(),
    );
  }
}

class _ForecastDayItem extends StatelessWidget {
  const _ForecastDayItem({required this.data});
  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final temp = data.temp.celsius.toInt().toString();
    return Expanded(
      child: Column(
        children: [
          Text(DateFormat.E().format(data.date), style: textTheme.bodySmall),
          const SizedBox(height: 8),
          WeatherIconImage(iconUrl: data.iconUrl, size: 48),
          const SizedBox(height: 8),
          Text('$temp°', style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
