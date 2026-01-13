// lib/models/weather.dart

class Weather {
  final String city;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;

  Weather({
    required this.city,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });

  // This is the corrected, robust factory constructor.
  factory Weather.fromJson(Map<String, dynamic> json) {
    // Safely access nested data. If 'main' or 'weather' or 'wind' are missing,
    // use an empty map/list as a default to prevent crashes.
    final mainJson = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final windJson = json['wind'] as Map<String, dynamic>? ?? {};

    return Weather(
      city: json['name'] ?? 'Unknown',
      temperature: (mainJson['temp'] ?? 0.0).toDouble(),

      // Safely access the first item of the weather list.
      description: weatherList.isNotEmpty
          ? (weatherList[0]['description'] ?? 'Unknown')
          : 'Unknown',

      humidity: (mainJson['humidity'] ?? 0),
      windSpeed: (windJson['speed'] ?? 0.0).toDouble(),
    );
  }
}
