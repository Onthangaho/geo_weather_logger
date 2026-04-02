import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:geo_weather_logger/data/auth_service.dart';
import 'package:geo_weather_logger/data/notification_service.dart';
import 'package:geo_weather_logger/data/weather_repository.dart';
import 'package:geo_weather_logger/domain/auth_provider.dart';
import 'package:geo_weather_logger/domain/theme_provider.dart';
import 'package:geo_weather_logger/domain/weather_log_provider.dart';
import 'package:geo_weather_logger/firebase_options.dart';
import 'package:geo_weather_logger/presentation/routes/app_router.dart';
import 'package:geo_weather_logger/presentation/widgets/auth_gate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool(ThemeProvider.preferenceKey) ?? false;
  runApp(MyApp(initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.initialThemeMode,
  });

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService()),
        ),
        ChangeNotifierProvider(
          create: (_) => WeatherLogProvider(WeatherRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(initialThemeMode),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: 'Geo Weather Logger',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blueAccent,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: AppRouter.generateRoute,
          home: const AuthGate(),
        ),
      ),
    );
  }
}