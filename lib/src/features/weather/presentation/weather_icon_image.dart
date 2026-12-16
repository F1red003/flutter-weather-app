import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Icône météo téléchargée depuis OpenWeatherMap et mise en cache grâce à
/// `cached_network_image` (évite de retélécharger l'image à chaque rebuild).
class WeatherIconImage extends StatelessWidget {
  const WeatherIconImage({
    super.key,
    required this.iconUrl,
    required this.size,
  });
  final String iconUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(imageUrl: iconUrl, width: size, height: size);
  }
}
