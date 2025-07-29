import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'features/auth/onboarding_screen.dart';
// import 'core/services/di.dart'; // Descomente quando configurar DI

void main() {
  // configureDependencies(); // Descomente quando configurar DI
  runApp(const WavyApp());
}

class WavyApp extends StatelessWidget {
  const WavyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WAVY',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const OnboardingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
