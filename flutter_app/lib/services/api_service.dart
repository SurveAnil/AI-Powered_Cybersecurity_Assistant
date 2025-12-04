import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Backend URL Configuration
  // The base URL is injected at build time via --dart-define=API_BASE_URL.
  // For local Android emulator it defaults to http://10.0.2.2:5000/api.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  static Future<bool> checkServerConnection() async {
    try {
      if (kDebugMode) {
        print('Checking server connection at: $baseUrl/health');
      }
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      if (kDebugMode) {
        print('Server response: ${response.statusCode} - ${response.body}');
      }
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Server connection failed: $e');
      }
      return false;
    }
  }

  // AI Chatbot
  static Future<String> sendChatMessage(String message) async {
    try {
      if (kDebugMode) {
        print('Sending message to backend');
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': message}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Backend request timed out after 30 seconds',
              );
            },
          );

      if (kDebugMode) {
        print('Backend response status: ${response.statusCode}');
        print('Backend response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] != null) {
          throw Exception(data['error']);
        }
        return data['response'] ?? 'No response from server';
      } else {
        throw Exception(
          'Backend error (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      if (e is SocketException) {
        throw Exception('Cannot connect to backend server. Is it running?');
      }
      if (kDebugMode) {
        print('Error sending chat message: $e');
      }
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Device Scanner
  static Future<Map<String, dynamic>> scanDevice() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/scan-device'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to scan device');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  // URL/IP Checker
  static Future<Map<String, dynamic>> checkUrl(String url) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/check-url'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'url': url}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to check URL');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
}
