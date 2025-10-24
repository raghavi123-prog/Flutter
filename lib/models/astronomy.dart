class Astronomy {
  // Sunrise and Sunset usually always exist, but making them nullable is safer practice.
  // CRITICAL FIX: Moonrise and Moonset MUST be nullable (DateTime?)
  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime? moonrise; // ✅ FIX 1: Made nullable
  final DateTime? moonset; // ✅ FIX 2: Made nullable
  final double moonPhase;

  Astronomy({
    // Updated constructor to match the nullable fields.
    // Nullable fields should not use 'required'.
    required this.sunrise,
    required this.sunset,
    this.moonrise, // ✅ FIX 3: Removed 'required'
    this.moonset, // ✅ FIX 4: Removed 'required'
    required this.moonPhase,
  });

  // NOTE: Your service (AstronomyService.dart) is responsible for creating
  // the DateTime objects, so this factory constructor may not be in use.
  // If it is used, it will also need null-aware logic, as shown below:
  factory Astronomy.fromJson(Map<String, dynamic> json) {
    // This factory expects timestamp data, which doesn't match your service logic.
    // If you are using this, you must handle potential null/missing values here.
    return Astronomy(
      sunrise: DateTime.fromMillisecondsSinceEpoch(json['sunrise'] * 1000,
          isUtc: true),
      sunset: DateTime.fromMillisecondsSinceEpoch(json['sunset'] * 1000,
          isUtc: true),

      // If the source JSON might be missing keys, use null-aware access:
      moonrise: json['moonrise'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['moonrise'] * 1000,
              isUtc: true)
          : null,

      moonset: json['moonset'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['moonset'] * 1000,
              isUtc: true)
          : null,

      moonPhase: (json['moon_phase'] as num).toDouble(),
    );
  }
}
