import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/forecast.dart';

class ForecastService {
  final String _apiKey =
      'da91c366dd3f136eb05edf39b95550a8'; // Use your same key
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5/forecast';

  Future<List<Forecast>> getHourlyForecast(String city) async {
    // Construct the full URL with your parameters.
    final uri = Uri.parse('$_baseUrl?q=$city&appid=$_apiKey&units=metric');

    // Make the API call.
    final response = await http.get(uri);

    // Check if the response was successful.
    if (response.statusCode == 200) {
      // Decode the JSON string.
      final jsonResponse = jsonDecode(response.body);

      // The forecast API returns a list, so we'll map it to a List of Forecast objects.
      final List<dynamic> forecastList = jsonResponse['list'];

      return forecastList.map((data) => Forecast.fromJson(data)).toList();
    } else {
      // If it's not successful, throw an error.
      throw Exception(
          'Failed to load hourly forecast. Status code: ${response.statusCode}');
    }
  }

  /// Generate weekly forecast by averaging daily data
  Future<Map<String, Forecast>> getWeeklyForecast(String city) async {
    final forecasts = await getHourlyForecast(city);
    final Map<String, List<Forecast>> groupedByDay = {};

    for (var forecast in forecasts) {
      final day = forecast.date.toString().split(" ")[0]; // yyyy-mm-dd
      groupedByDay.putIfAbsent(day, () => []);
      groupedByDay[day]!.add(forecast);
    }

    final Map<String, Forecast> weeklyForecast = {};
    groupedByDay.forEach((day, dailyForecasts) {
      final avgTemp =
          dailyForecasts.map((f) => f.temperature).reduce((a, b) => a + b) /
              dailyForecasts.length;
      final description =
          dailyForecasts[dailyForecasts.length ~/ 2].description;
      final iconCode = dailyForecasts[dailyForecasts.length ~/ 2].iconCode;
      final avgHumididty =
          dailyForecasts.map((f) => f.humidity).reduce((a, b) => a + b) /
              dailyForecasts.length;
      final avgWindSpeed =
          dailyForecasts.map((f) => f.windSpeed).reduce((a, b) => a + b) /
              dailyForecasts.length;

      weeklyForecast[day] = Forecast(
        date: dailyForecasts.first.date,
        temperature: avgTemp,
        description: description,
        iconCode: iconCode,
        humidity: avgHumididty.toInt(),
        windSpeed: avgWindSpeed,
      );
    });

    return weeklyForecast;
  }

  /// Health suggestion based on temperature & description
  String getHealthSuggestion(double temp, String description) {
    if (temp > 30) {
      return "☀️ Hot weather! Stay hydrated and avoid sun exposure.";
    }
    if (temp < 10) {
      return "❄️ Cold outside! Wear warm clothes and protect your skin.";
    }
    if (description.toLowerCase().contains("rain")) {
      return "🌧️ It's rainy! Carry an umbrella.";
    }
    if (description.toLowerCase().contains("snow")) {
      return "⛄ Snowy! Wear boots and drive carefully.";
    }
    return "🌤️ Pleasant weather, enjoy your day!";
  }
}
