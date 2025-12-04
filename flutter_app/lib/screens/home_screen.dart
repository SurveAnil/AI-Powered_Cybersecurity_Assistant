import 'package:flutter/material.dart';
import 'chatbot_screen.dart';
import 'device_scanner_screen.dart';
import 'url_checker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const ChatbotScreen(),
    const DeviceScannerScreen(),
    const UrlCheckerScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Cybersecurity Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF16213e),
        selectedItemColor: const Color(0xFF00d4ff),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'AI Chatbot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.phone_android),
            label: 'Device Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.link),
            label: 'URL/IP Check',
          ),
        ],
      ),
    );
  }
}
