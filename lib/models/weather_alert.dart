class WeatherAlert {
  final String senderName;
  final String event;
  final String description;
  final double start;
  final double end;

  WeatherAlert({
    required this.senderName,
    required this.event,
    required this.description,
    required this.start,
    required this.end,
  });

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      senderName: json['sender_name'] ?? 'Unknown Source',
      event: json['event'] ?? 'Weather Alert',
      description: json['description'] ?? 'No description provided.',
      start: json['start'] ?? 0,
      end: json['end'] ?? 0,
    );
  }
}
