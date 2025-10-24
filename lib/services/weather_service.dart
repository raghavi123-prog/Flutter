import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  final String apiKey =
      'da91c366dd3f136eb05edf39b95550a8'; // ← Replace with your valid OpenWeather key

  Future<Map<String, dynamic>> getWeatherAndCoordinates(String city) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final weather = Weather(
        cityName: data['name'],
        description: data['weather'][0]['description'],
        iconCode: data['weather'][0]['icon'],
        temperature: data['main']['temp'].toDouble(),
        feelsLike: data['main']['feels_like'].toDouble(),
        humidity: data['main']['humidity'],
        windSpeed: data['wind']['speed'].toDouble(),
        pressure: data['main']['pressure'],
        lat: data['coord']['lat'].toDouble(), // <-- add
        lon: data['coord']['lon'].toDouble(),
      );

      return {
        "weather": weather,
        "lat": data['coord']['lat'].toDouble(),
        "lon": data['coord']['lon'].toDouble(),
      };
    } else {
      throw Exception(
          'Failed to fetch weather data (code ${response.statusCode})');
    }
  }
}
