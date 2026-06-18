import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temperature;
  final int weatherCode;
  final double windSpeed;
  final String description;
  final String icon;

  WeatherData({
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    required this.description,
    required this.icon,
  });

  static String _getDescription(int code) {
    if (code == 0) return 'Ясно';
    if (code <= 3) return 'Хмарно';
    if (code <= 49) return 'Туман';
    if (code <= 59) return 'Мряка';
    if (code <= 69) return 'Дощ';
    if (code <= 79) return 'Сніг';
    if (code <= 82) return 'Злива';
    if (code <= 86) return 'Снігопад';
    if (code >= 95) return 'Гроза';
    return 'Невідомо';
  }

  static String _getIcon(int code) {
    if (code == 0) return '☀️';
    if (code <= 3) return '☁️';
    if (code <= 49) return '🌫️';
    if (code <= 59) return '🌦️';
    if (code <= 69) return '🌧️';
    if (code <= 79) return '❄️';
    if (code <= 82) return '⛈️';
    if (code <= 86) return '🌨️';
    if (code >= 95) return '⚡';
    return '❓';
  }

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    final code = current['weathercode'] as int;
    return WeatherData(
      temperature: (current['temperature'] as num).toDouble(),
      weatherCode: code,
      windSpeed: (current['windspeed'] as num).toDouble(),
      description: _getDescription(code),
      icon: _getIcon(code),
    );
  }
}

class WeatherService {
  static const Map<String, Map<String, double>> cities = {
    'Київ': {'lat': 50.45, 'lon': 30.52},
    'Львів': {'lat': 49.84, 'lon': 24.03},
    'Одеса': {'lat': 46.48, 'lon': 30.73},
    'Харків': {'lat': 49.99, 'lon': 36.23},
    'Дніпро': {'lat': 48.46, 'lon': 35.05},
  };

  static Future<WeatherData> fetchWeather(String city) async {
    final coords = cities[city] ?? cities['Київ']!;
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${coords['lat']}'
      '&longitude=${coords['lon']}'
      '&current_weather=true',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherData.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Помилка завантаження погоди: ${response.statusCode}');
    }
  }
}
