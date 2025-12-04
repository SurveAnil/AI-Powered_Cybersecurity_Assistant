# Flutter App – AI Cybersecurity Assistant

Flutter mobile client for the AI-Powered Cybersecurity Assistant.

Features:

- Chat UI with an AI security assistant.
- Clickable URLs/IPs that trigger threat analysis.
- Tabs for **AI Chatbot**, **Device Scanner**, and **URL/IP Checker**.

## Backend connection

The app talks to the backend via the `API_BASE_URL` compile-time constant in `lib/services/api_service.dart`:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5000/api',
);
```

You must pass `API_BASE_URL` when running or building:

```bash
# Local dev against backend on emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api

# Against Render backend
flutter run --dart-define=API_BASE_URL=https://<service>.onrender.com/api
```

## Build APK

```bash
cd flutter_app
flutter clean
flutter pub get

flutter build apk --release \
  --dart-define=API_BASE_URL=https://<service>.onrender.com/api
```

The APK will be in `build/app/outputs/flutter-apk/app-release.apk`.

## Tests

Run Flutter tests:

```bash
flutter test
```

This covers basic widget rendering and the URL/IP detection regex used in the chat screen.
