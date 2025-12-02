import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Security Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0A4DAA),
          surface: Color(0xFFF8F9FA),
          surfaceContainerHighest: Colors.white,
          tertiary: Color(0xFF10B981),
          error: Color(0xFFEF4444),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0A4DAA),
          surface: Color(0xFF101922),
          surfaceContainerHighest: Color(0xFF192633),
          tertiary: Color(0xFF10B981),
          error: Color(0xFFEF4444),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
