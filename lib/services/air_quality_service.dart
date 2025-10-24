import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_quality.dart';

class AirQualityService {
  final String apiKey = 'da91c366dd3f136eb05edf39b95550a8';

  Future<AirQuality> getAirQuality(double lat, double lon) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$apiKey",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return AirQuality.fromJson(data);
    } else {
      throw Exception("Failed to fetch air quality data");
    }
  }
}
