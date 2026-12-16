import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/src/api/api.dart';
import 'package:weather_app/src/features/weather/data/api_exception.dart';
import 'package:weather_app/src/features/weather/data/weather_repository.dart';
import 'package:weather_app/src/features/weather/domain/weather/weather.dart';

class MockHttpClient extends Mock implements http.Client {}

const encodedWeatherJsonResponse = """
{
  "coord": {
    "lon": -122.08,
    "lat": 37.39
  },
  "weather": [
    {
      "id": 800,
      "main": "Clear",
      "description": "clear sky",
      "icon": "01d"
    }
  ],
  "base": "stations",
  "main": {
    "temp": 282.55,
    "feels_like": 281.86,
    "temp_min": 280.37,
    "temp_max": 284.26,
    "pressure": 1023,
    "humidity": 100
  },
  "visibility": 16093,
  "wind": {
    "speed": 1.5,
    "deg": 350
  },
  "clouds": {
    "all": 1
  },
  "dt": 1560350645,
  "sys": {
    "type": 1,
    "id": 5122,
    "message": 0.0139,
    "country": "US",
    "sunrise": 1560343627,
    "sunset": 1560396563
  },
  "timezone": -25200,
  "id": 420006353,
  "name": "Mountain View",
  "cod": 200
  }
""";

final expectedWeatherFromJson = Weather(
  weatherParams: WeatherParams(temp: 282.55, tempMin: 280.37, tempMax: 284.26),
  weatherInfo: [
    WeatherInfo(description: 'clear sky', icon: '01d', main: 'Clear'),
  ],
  dt: 1560350645,
);

void main() {
  late MockHttpClient mockHttpClient;
  late OpenWeatherMapAPI api;
  late HttpWeatherRepository weatherRepository;

  setUpAll(() {
    // Requis par mocktail pour utiliser `any()` sur un paramètre de type Uri.
    registerFallbackValue(Uri());
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    api = OpenWeatherMapAPI('apiKey');
    weatherRepository = HttpWeatherRepository(api: api, client: mockHttpClient);
  });

  group('getWeather', () {
    test('retourne la météo parsée quand l\'API répond 200', () async {
      when(
        () => mockHttpClient.get(any()),
      ).thenAnswer((_) async => http.Response(encodedWeatherJsonResponse, 200));

      final weather = await weatherRepository.getWeather(city: 'London');

      expect(weather, expectedWeatherFromJson);
      verify(() => mockHttpClient.get(api.weather('London'))).called(1);
    });

    test('lève InvalidApiKeyException quand l\'API répond 401', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('{}', 401));

      await expectLater(
        weatherRepository.getWeather(city: 'London'),
        throwsA(isA<InvalidApiKeyException>()),
      );
    });

    test('lève CityNotFoundException quand l\'API répond 404', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('{}', 404));

      await expectLater(
        weatherRepository.getWeather(city: 'Atlantis'),
        throwsA(isA<CityNotFoundException>()),
      );
    });

    test('lève UnknownException quand l\'API répond 500', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('{}', 500));

      await expectLater(
        weatherRepository.getWeather(city: 'London'),
        throwsA(isA<UnknownException>()),
      );
    });

    test(
      'lève NoInternetConnectionException en cas d\'erreur réseau',
      () async {
        when(() => mockHttpClient.get(any()))
            .thenThrow(http.ClientException('Failed host lookup'));

        await expectLater(
          weatherRepository.getWeather(city: 'London'),
          throwsA(isA<NoInternetConnectionException>()),
        );
      },
    );
  });

  group('getForecast', () {
    test('retourne les prévisions parsées quand l\'API répond 200', () async {
      const encodedForecastJsonResponse =
          '{"list": [$encodedWeatherJsonResponse, $encodedWeatherJsonResponse]}';
      when(() => mockHttpClient.get(any())).thenAnswer(
        (_) async => http.Response(encodedForecastJsonResponse, 200),
      );

      final forecast = await weatherRepository.getForecast(city: 'London');

      expect(forecast.list, hasLength(2));
      expect(forecast.list.first, expectedWeatherFromJson);
      verify(() => mockHttpClient.get(api.forecast('London'))).called(1);
    });

    test('lève CityNotFoundException quand l\'API répond 404', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('{}', 404));

      await expectLater(
        weatherRepository.getForecast(city: 'Atlantis'),
        throwsA(isA<CityNotFoundException>()),
      );
    });
  });

  group('APIException', () {
    test('toString retourne un message lisible par l\'utilisateur', () {
      expect(InvalidApiKeyException().toString(), 'Invalid API key');
      expect(
        NoInternetConnectionException().toString(),
        'No Internet connection',
      );
      expect(CityNotFoundException().toString(), 'City not found');
      expect(UnknownException().toString(), 'Some error occurred');
    });
  });
}
