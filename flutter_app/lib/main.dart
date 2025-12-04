import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CybersecurityApp());
}

class CybersecurityApp extends StatelessWidget {
  const CybersecurityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Cybersecurity Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF16213e),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF0f3460),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00d4ff),
          secondary: Color(0xFF0f3460),
          surface: Color(0xFF16213e),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
