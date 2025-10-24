import 'package:weather_app/models/weather.dart';
import 'package:weather_app/models/air_quality.dart';

class WeatherSummary {
  static String generate(Weather weather, AirQuality airQuality) {
    final temp = weather.temperature;
    final desc = weather.description;
    final aqi = airQuality.aqi;

    String airText = '';
    if (aqi <= 2) {
      airText = "The air quality is good.";
    } else if (aqi == 3) {
      airText = "Air quality is moderate.";
    } else {
      airText = "Air quality is poor — limit outdoor activity.";
    }

    String tempText = '';
    if (temp < 10) {
      tempText = "It's quite cold outside. Wear warm clothes.";
    } else if (temp > 30) {
      tempText = "It's hot today. Stay hydrated!";
    } else {
      tempText = "The weather feels pleasant.";
    }

    return "Currently, the weather is $desc with a temperature of ${temp.toStringAsFixed(1)}°C. $tempText $airText";
  }
}
