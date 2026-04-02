import 'package:flutter/material.dart';
import 'package:geo_weather_logger/presentation/screens/home_screen.dart';
import 'package:geo_weather_logger/presentation/screens/settings_screen.dart';

/// App Router class to manage all navigation routes
class AppRouter {
  static const String home = '/';
  static const String settings = '/settings';

  /// Generate route based on the route name
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouter.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );
      case AppRouter.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );
      default:
        return _errorRoute();
    }
  }

  /// Error route for undefined routes
  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text('Route not found!'),
        ),
      ),
    );
  }
}
