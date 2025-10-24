// File: lib/screens/area_detail_page.dart

import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../models/weather_alert.dart';
import '../models/astronomy.dart';

class AreaDetailPage extends StatelessWidget {
  final Weather weather;
  final Future<List<WeatherAlert>>? alertsFuture;
  final Future<Astronomy>? astronomyFuture;

  const AreaDetailPage({
    super.key,
    required this.weather,
    this.alertsFuture,
    this.astronomyFuture,
  });

  Color _getWeatherColor() {
    final desc = weather.description.toLowerCase();
    if (desc.contains("rain")) return Colors.blueGrey.shade700;
    if (desc.contains("cloud")) return Colors.blueGrey.shade400;
    if (desc.contains("sun") || desc.contains("clear")) {
      return Colors.orangeAccent;
    }
    if (desc.contains("snow")) return Colors.lightBlueAccent.shade100;
    return Colors.tealAccent.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final weatherColor = _getWeatherColor();

    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        backgroundColor: weatherColor,
        elevation: 0,
        title: Text(
          "${weather.cityName} Weather",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🌤 Main Weather Card
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [weatherColor, weatherColor.withOpacity(0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
              child: Column(
                children: [
                  Text(
                    weather.cityName,
                    style: const TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Image.network(
                    "http://openweathermap.org/img/w/${weather.iconCode}.png",
                    height: 70,
                  ),
                  Text(
                    "${weather.temperature.toStringAsFixed(1)}°C",
                    style: const TextStyle(
                      fontSize: 64,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    weather.description.toUpperCase(),
                    style: const TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📊 Extra Info Cards
            _buildInfoCard(Icons.thermostat, "Feels Like",
                "${weather.feelsLike.toStringAsFixed(1)}°C", Colors.orange),
            _buildInfoCard(Icons.water_drop, "Humidity", "${weather.humidity}%",
                Colors.blueAccent),
            _buildInfoCard(Icons.air, "Wind Speed", "${weather.windSpeed} m/s",
                Colors.green),
            _buildInfoCard(Icons.compress, "Pressure",
                "${weather.pressure} hPa", Colors.purple),

            const SizedBox(height: 20),

            // ⚠️ Weather Alerts
            if (alertsFuture != null)
              FutureBuilder<List<WeatherAlert>>(
                future: alertsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const SizedBox();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("⚠️ Weather Alerts",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...snapshot.data!.map((alert) => Card(
                            child: ListTile(
                              title: Text(alert.event),
                              subtitle: Text(alert.description),
                            ),
                          )),
                    ],
                  );
                },
              ),

            const SizedBox(height: 20),

            // 🌅 Astronomy Info
            if (astronomyFuture != null)
              FutureBuilder<Astronomy>(
                future: astronomyFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData) return const SizedBox();

                  final astro = snapshot.data!;

                  // FIX APPLIED HERE: Use ?. to safely call methods on nullable DateTime?
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("🌅 Astronomy",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),

                      // Corrected lines 163-166
                      Text(
                          "Sunrise: ${astro.sunrise?.toLocal().toString() ?? 'N/A'}"),
                      Text(
                          "Sunset: ${astro.sunset?.toLocal().toString() ?? 'N/A'}"),
                      Text(
                          "Moonrise: ${astro.moonrise?.toLocal().toString() ?? 'N/A'}"),
                      Text(
                          "Moonset: ${astro.moonset?.toLocal().toString() ?? 'N/A'}"),

                      Text("Moon Phase: ${astro.moonPhase.toStringAsFixed(2)}"),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color),
          ),
          title: Text(label,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          trailing: Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
