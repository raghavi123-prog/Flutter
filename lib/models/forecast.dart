class Forecast {
  final DateTime date;
  final double temperature;
  final String iconCode;
  // 👉 ADDED: Field for the weather description
  final String description;
  final int humidity;
  final double windSpeed;

  Forecast({
    required this.date,
    required this.temperature,
    required this.iconCode,
    // 👉 ADDED to constructor
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>?;
    final description = weatherList?.first['description'] ?? '';

    return Forecast(
        date: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
        temperature: _toDouble(json['main']?['temp']),
        iconCode: weatherList?.first['icon'] ?? '',
        // 👉 ADDED: Extract the description
        description: description,
        humidity: json['main']?['humidity'],
        windSpeed: json['wind']['speed']?.toDouble());
  }

  // Helper for safe conversion
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return 0.0;
  }
}
