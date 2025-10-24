import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/astronomy.dart';

class AstronomyService {
  final String apiKey = '6f7148a4d7794ee6b14103758252110';

  String _getDateString() {
    // Current date is used for the 'dt' parameter in the API call
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<Astronomy> getAstronomy(double lat, double lon) async {
    final dateString = _getDateString();

    // Using Uri.https is the safest way to build the URL and handles encoding.
    final url = Uri.https(
      'api.weatherapi.com',
      '/v1/astronomy.json',
      {
        'key': apiKey,
        'q': '$lat,$lon',
        'dt': dateString,
      },
    );

    print('WeatherAPI Astronomy URL: $url');

    final response = await http.get(url);
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // We explicitly check that the nested 'astro' data exists.
      final Map<String, dynamic>? astronomyData = data['astronomy'];
      final Map<String, dynamic>? astro = astronomyData?['astro'];

      if (astro == null) {
        // This handles cases where the API returns 200 but the body is incomplete.
        throw Exception('API returned success, but no "astro" data was found.');
      }

      // Function to safely parse time strings (returns DateTime? or null).
      DateTime? parseTime(String? time) {
        // If the API returns "No moonrise" or "No moonset", return null.
        if (time == null || time.toLowerCase().contains('no')) {
          return null;
        }

        try {
          // Combines the current date with the 24-hour time string
          return DateTime.parse("$dateString "
              "${_convertTo24Hour(time)}:00");
        } catch (e) {
          print('Error parsing time string "$time": $e');
          return null;
        }
      }

      return Astronomy(
        // The results of _parseTime() are DateTime? which now correctly match the model.
        // We use the null-safe access on the map: astro?['key'].
        // Note: Since we checked 'if (astro == null)' above, we can safely use 'astro['key']'
        // without the '!' or '?.' operator for cleaner code here.
        sunrise: parseTime(astro['sunrise']),
        sunset: parseTime(astro['sunset']),
        moonrise:
            parseTime(astro['moonrise']), // ✅ Now works with nullable model
        moonset:
            parseTime(astro['moonset']), // ✅ Now works with nullable model
        moonPhase: _mapMoonPhase(astro['moon_phase'] ?? 'New Moon'),
      );
    } else {
      throw Exception(
          'Failed to load astronomy data (code ${response.statusCode})');
    }
  }

  /// Convert "06:14 AM" → "06:14" (24-hour format)
  String _convertTo24Hour(String time) {
    // Unchanged helper function
    final parts = time.split(' ');
    final hm = parts[0].split(':');
    int hour = int.parse(hm[0]);
    final minute = hm.length > 1 ? hm[1] : '00';
    final period = parts.length > 1 ? parts[1] : '';

    if (period.toUpperCase() == 'PM' && hour != 12) hour += 12;
    if (period.toUpperCase() == 'AM' && hour == 12) hour = 0;

    return '${hour.toString().padLeft(2, '0')}:${minute.padLeft(2, '0')}';
  }

  double _mapMoonPhase(String phase) {
    // Unchanged helper function
    switch (phase.toLowerCase()) {
      case 'new moon':
        return 0.0;
      case 'waxing crescent':
        return 0.125;
      case 'first quarter':
        return 0.25;
      case 'waxing gibbous':
        return 0.375;
      case 'full moon':
        return 0.5;
      case 'waning gibbous':
        return 0.625;
      case 'last quarter':
        return 0.75;
      case 'waning crescent':
        return 0.875;
      default:
        return 0.0;
    }
  }
}
