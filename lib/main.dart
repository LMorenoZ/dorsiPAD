import 'package:flutter/material.dart';
import 'package:dorsipad/theme/app_theme.dart';
import 'package:dorsipad/screens/splash_screen.dart';
import 'package:dorsipad/screens/welcome_screen.dart';
import 'package:dorsipad/screens/home_screen.dart';
import 'package:dorsipad/screens/chart_detail_screen.dart';

void main() {
  runApp(const DorsiPADApp());
}

class DorsiPADApp extends StatelessWidget {
  const DorsiPADApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DorsiPAD',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/home': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return HomeScreen(
            userName: args?['userName'] ?? 'Usuario',
            sessionName: args?['sessionName'] ?? 'Sin nombre',
          );
        },
        '/chart': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return ChartDetailScreen(
            chartIndex: args?['chartIndex'] ?? 0,
            userName: args?['userName'] ?? 'Usuario',
            sessionName: args?['sessionName'] ?? 'Sin nombre',
          );
        },
      },
    );
  }
}
