import 'package:flutter/material.dart';
import '../widgets/feature_card.dart';
import 'chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF233648) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(100),
          ),
          child: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF233648) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(100),
            ),
            child: IconButton(
              icon: const Icon(Icons.chat),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatScreen()),
                );
              },
            ),
          ),
        ],
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.015,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Device Protection Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colorScheme.tertiary.withAlpha(51),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Icon(
                          Icons.verified_user,
                          size: 32,
                          color: colorScheme.tertiary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Device is Protected',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.015,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your device is safe from threats. Last scan was 2 hours ago.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF92adc9)
                              : const Color(0xFF6C757D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Feature Summary Section
              const Text(
                'Feature Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.015,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  FeatureCard(
                    title: 'Real-time',
                    subtitle: 'Protection',
                    icon: Icons.toggle_on,
                    iconColor: colorScheme.tertiary,
                  ),
                  FeatureCard(
                    title: 'Web Shield',
                    subtitle: 'Active',
                    icon: Icons.toggle_on,
                    iconColor: colorScheme.tertiary,
                  ),
                  FeatureCard(
                    title: 'App Lock',
                    subtitle: 'Disabled',
                    icon: Icons.toggle_off,
                    iconColor: isDark
                        ? const Color(0xFF92adc9)
                        : const Color(0xFF6C757D),
                  ),
                  FeatureCard(
                    title: 'VPN',
                    subtitle: 'Disconnected',
                    icon: Icons.error,
                    iconColor: colorScheme.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.smart_toy, color: Colors.white),
        onPressed: () {},
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? const Color(0x80707070)
                  : const Color(0x80E5E5E5),
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: colorScheme.surface.withAlpha(204),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home, color: colorScheme.primary),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              label: 'Device Scan',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bug_report_outlined),
              label: 'Threat Detection',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (index) {},
        ),
      ),
    );
  }
}
