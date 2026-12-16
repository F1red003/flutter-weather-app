/// Conversions de températures entre Celsius, Fahrenheit et Kelvin.
class Temperature {
  const Temperature.celsius(this.celsius);

  factory Temperature.fahrenheit(double fahrenheit) =>
      Temperature.celsius((fahrenheit - 32) / 1.8);

  factory Temperature.kelvin(double kelvin) =>
      Temperature.celsius(kelvin - absoluteZero);

  /// Zéro absolu en degrés Celsius (0 K = -273,15 °C).
  static const double absoluteZero = 273.15;

  final double celsius;

  double get fahrenheit => celsius * 1.8 + 32;
}
