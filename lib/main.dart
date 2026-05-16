import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/database/database_helper.dart';
import 'core/services/background_service.dart';
import 'features/auth/screens/splash_screen.dart';
import 'app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientation portrait uniquement
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialiser la base de données locale
  await DatabaseHelper.instance.database;

  // Initialiser le service arrière-plan
  await BackgroundService.initialize();

  runApp(const AlertApp());
}

class AlertApp extends StatelessWidget {
  const AlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlertGeste',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
