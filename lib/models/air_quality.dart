class AirQuality {
  final int aqi;
  final double pm25;
  final double pm10;
  final double co;
  final double no2;
  final double o3;
  final double so2;
  final double no;
  final double nh3;

  AirQuality({
    required this.aqi,
    required this.pm25,
    required this.pm10,
    required this.co,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.no,
    required this.nh3,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final list = json['list'] as List<dynamic>?;

    if (list == null || list.isEmpty) {
      return AirQuality(
        aqi: 0,
        pm25: 0.0,
        pm10: 0.0,
        co: 0.0,
        no2: 0.0,
        o3: 0.0,
        so2: 0.0,
        no: 0.0,
        nh3: 0.0,
      );
    }

    final main = list[0]['main'] ?? {};
    final components = list[0]['components'] ?? {};

    return AirQuality(
        aqi: main['aqi'] ?? 0,
        pm25: _toDouble(components['pm2_5']),
        pm10: _toDouble(components['pm10']),
        co: _toDouble(components['co']),
        no2: _toDouble(components['no2']),
        o3: _toDouble(components['o3']),
        so2: _toDouble(components['so2']),
        no: _toDouble(components['no']),
        nh3: _toDouble(components['nh3']));
  }

  // Helper for safe conversion
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return 0.0;
  }
}
