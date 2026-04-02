import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:geo_weather_logger/domain/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ThemeProvider toggles and persists dark mode preference', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final provider = ThemeProvider(ThemeMode.light);

    expect(provider.isDarkMode, false);
    expect(provider.themeMode, ThemeMode.light);

    await provider.setDarkMode(true);

    expect(provider.isDarkMode, true);
    expect(provider.themeMode, ThemeMode.dark);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(ThemeProvider.preferenceKey), true);

    await provider.setDarkMode(false);

    expect(provider.isDarkMode, false);
    expect(provider.themeMode, ThemeMode.light);
    expect(prefs.getBool(ThemeProvider.preferenceKey), false);
  });
}
