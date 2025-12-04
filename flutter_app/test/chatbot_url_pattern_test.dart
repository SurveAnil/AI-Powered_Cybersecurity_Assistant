import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/screens/chatbot_screen.dart';

void main() {
  group('ChatBubble.urlPattern', () {
    test('matches URLs with scheme', () {
      final match = ChatBubble.urlPattern.firstMatch('Check https://google.com');
      expect(match, isNotNull);
      expect(match!.group(0), 'https://google.com');
    });

    test('matches www URLs', () {
      final match = ChatBubble.urlPattern.firstMatch('Visit www.example.com now');
      expect(match, isNotNull);
      expect(match!.group(0), 'www.example.com');
    });

    test('matches IPv4 addresses', () {
      final match = ChatBubble.urlPattern.firstMatch('Check 8.8.8.8');
      expect(match, isNotNull);
      expect(match!.group(0), '8.8.8.8');
    });
  });
}
