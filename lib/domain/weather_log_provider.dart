import 'package:flutter/foundation.dart';
import 'package:geo_weather_logger/data/notification_service.dart';
import 'package:geo_weather_logger/data/weather_repository.dart';
import 'package:geo_weather_logger/domain/models/weather_log.dart';

/// Provider for managing weather logs and operations
class WeatherLogProvider extends ChangeNotifier {
  final WeatherRepository _repository;

  WeatherLogProvider(this._repository) {
    _loadSavedLogs();
  }

  final List<WeatherLog> _weatherLogs = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<WeatherLog> get weatherLogs => _weatherLogs;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  int get weatherLogsCount => _weatherLogs.length;

  /// Clear error message
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Fetch weather and add to list
  Future<bool> fetchAndLogWeather({
    required double latitude,
    required double longitude,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate coordinates
      if (!_repository.isValidCoordinates(latitude, longitude)) {
        throw Exception('Invalid coordinates');
      }

      // Fetch weather from API
      final weatherLog = await _repository.fetchWeatherByCoordinates(
        latitude: latitude,
        longitude: longitude,
      );

      // Add to list (most recent first)
      _weatherLogs.insert(0, weatherLog);

      // Persist full history to local storage.
      await _repository.saveWeatherLogs(_weatherLogs);

      // Trigger local notification only after successful save.
      await NotificationService.instance.showWeatherLoggedNotification(
        weatherLog.temperature,
      );
      
      return true;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all weather logs
  void clearAllLogs() {
    _weatherLogs.clear();
    _errorMessage = null;
    _persistLogs();
    notifyListeners();
  }

  /// Delete a specific weather log
  void deleteLog(String id) {
    _weatherLogs.removeWhere((log) => log.id == id);
    _persistLogs();
    notifyListeners();
  }

  Future<void> _loadSavedLogs() async {
    try {
      final saved = await _repository.loadWeatherLogs();
      if (saved.isNotEmpty) {
        _weatherLogs
          ..clear()
          ..addAll(saved);
        notifyListeners();
      }
    } catch (_) {
      // Keep app usable even if local cache fails to read.
    }
  }

  Future<void> _persistLogs() async {
    try {
      await _repository.saveWeatherLogs(_weatherLogs);
    } catch (_) {
      // Ignore persistence errors to avoid blocking UI interactions.
    }
  }

  /// Normalize error message
  String _normalizeError(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }
    return message;
  }
}
