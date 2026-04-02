import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:geo_weather_logger/domain/models/weather_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for weather data operations
class WeatherRepository {
  final Dio _dio;
  static const String _baseUrl = 'https://api.open-meteo.com/v1';
  static const String _weatherLogsKey = 'weather_logs_history';

  WeatherRepository({Dio? dio}) : _dio = dio ?? Dio();

  /// Fetch current weather for given coordinates
  Future<WeatherLog> fetchWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current':
              'temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m',
          'timezone': 'auto',
        },
      );

      if (response.statusCode == 200) {
        return WeatherLog.fromJson(
          response.data,
          latitude: latitude,
          longitude: longitude,
        );
      } else {
        throw Exception('Failed to fetch weather data: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Weather API error: ${e.message}');
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  /// Validate coordinates
  bool isValidCoordinates(double latitude, double longitude) {
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Save complete logs list to SharedPreferences as encoded JSON.
  Future<void> saveWeatherLogs(List<WeatherLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = logs.map((log) => log.toJson()).toList();
    await prefs.setString(_weatherLogsKey, jsonEncode(payload));
  }

  /// Load logs history from SharedPreferences.
  Future<List<WeatherLog>> loadWeatherLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_weatherLogsKey);
    if (raw == null || raw.isEmpty) {
      return <WeatherLog>[];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return <WeatherLog>[];
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) => WeatherLog.fromStorageJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
