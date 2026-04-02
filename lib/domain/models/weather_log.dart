/// Weather log data model representing a single weather record
class WeatherLog {
  final String id;
  final double temperature;
  final String weatherCondition;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double? windSpeed;
  final int? humidity;

  WeatherLog({
    required this.id,
    required this.temperature,
    required this.weatherCondition,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.windSpeed,
    this.humidity,
  });

  /// Create a WeatherLog from JSON response
  factory WeatherLog.fromJson(Map<String, dynamic> json, {
    required double latitude,
    required double longitude,
  }) {
    return WeatherLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      temperature: (json['current']['temperature'] ?? 0.0).toDouble(),
      weatherCondition: _getWeatherCondition(json['current']['weather_code'] ?? 0),
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime.now(),
      windSpeed: (json['current']['wind_speed_10m'] ?? 0.0).toDouble(),
      humidity: json['current']['relative_humidity_2m'] as int?,
    );
  }

  /// Create a WeatherLog from stored JSON map.
  factory WeatherLog.fromStorageJson(Map<String, dynamic> json) {
    return WeatherLog(
      id: json['id'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      weatherCondition: json['weatherCondition'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      windSpeed: json['windSpeed'] == null
          ? null
          : (json['windSpeed'] as num).toDouble(),
      humidity: json['humidity'] as int?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'temperature': temperature,
      'weatherCondition': weatherCondition,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'windSpeed': windSpeed,
      'humidity': humidity,
    };
  }

  /// Map WMO weather code to human readable condition
  static String _getWeatherCondition(int code) {
    const conditionMap = {
      0: 'Clear',
      1: 'Mainly Clear',
      2: 'Partly Cloudy',
      3: 'Overcast',
      45: 'Foggy',
      48: 'Depositing Rime Fog',
      51: 'Light Drizzle',
      53: 'Moderate Drizzle',
      55: 'Dense Drizzle',
      61: 'Slight Rain',
      63: 'Moderate Rain',
      65: 'Heavy Rain',
      71: 'Slight Snow',
      73: 'Moderate Snow',
      75: 'Heavy Snow',
      80: 'Slight Rain Showers',
      81: 'Moderate Rain Showers',
      82: 'Violent Rain Showers',
      85: 'Slight Snow Showers',
      86: 'Heavy Snow Showers',
      95: 'Thunderstorm',
      96: 'Thunderstorm with Slight Hail',
      99: 'Thunderstorm with Heavy Hail',
    };
    return conditionMap[code] ?? 'Unknown';
  }
}
