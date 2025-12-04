# AI-Powered Cybersecurity Assistant

A mobile application built with Flutter that helps users protect themselves from online threats through AI-powered chatbot, device scanning, and URL/IP checking capabilities.

## 🎯 Main Features

1. **AI Chatbot** - Get cybersecurity advice and answers to security questions
2. **Device Scanner** - Scan your device for security risks and suspicious apps
3. **URL/IP Checker** - Verify if URLs and IP addresses are safe using threat intelligence APIs

## 📱 Tech Stack

### Frontend
- **Flutter** (Dart) - Cross-platform mobile app framework
- **Material Design** - Modern UI components

### Backend
- **Flask** (Python) - RESTful API server
- **OpenAI API** - AI chatbot functionality
- **VirusTotal API** - URL and file scanning
- **AbuseIPDB API** - IP address reputation checking
- **PhishTank API** - Phishing URL detection

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.8.1 or higher)
- Python 3.8 or higher
- Android Studio / Xcode (for mobile development)
- API Keys (see below)

### Backend Setup

1. Navigate to backend directory:
```bash
cd backend
```

2. Create virtual environment:
```bash
python -m venv venv
```

3. Activate virtual environment:
- Windows: `venv\Scripts\activate`
- Mac/Linux: `source venv/bin/activate`

4. Install dependencies:
```bash
pip install -r requirements.txt
```

5. Create `.env` file from template:
```bash
copy .env.example .env
```

6. Add your API keys to `.env` file:
   - Get OpenAI API key: https://platform.openai.com/api-keys
   - Get VirusTotal API key: https://www.virustotal.com/gui/join-us
   - Get AbuseIPDB API key: https://www.abuseipdb.com/register
   - Get PhishTank API key: https://www.phishtank.com/api_register.php

7. Run the backend server:
```bash
python app.py
```

The backend will run on `http://localhost:5000`

### Flutter App Setup

1. Navigate to Flutter app directory:
```bash
cd flutter_app
```

2. Get Flutter dependencies:
```bash
flutter pub get
```

3. Update backend URL in `lib/services/api_service.dart`:
   - For local testing: `http://10.0.2.2:5000/api` (Android emulator)
   - For production: Replace with your deployed backend URL

4. Run the app:
```bash
flutter run
```

## 📂 Project Structure

```
ai-powered-cybersecurity-assistant/
├── backend/
│   ├── app.py              # Flask API server
│   ├── requirements.txt    # Python dependencies
│   ├── .env.example        # Environment variables template
│   └── .env               # Your API keys (create this)
│
├── flutter_app/
│   ├── lib/
│   │   ├── main.dart                      # App entry point
│   │   ├── screens/
│   │   │   ├── home_screen.dart           # Main navigation
│   │   │   ├── chatbot_screen.dart        # AI Chatbot UI
│   │   │   ├── device_scanner_screen.dart # Device Scanner UI
│   │   │   └── url_checker_screen.dart    # URL/IP Checker UI
│   │   └── services/
│   │       └── api_service.dart           # Backend API calls
│   └── pubspec.yaml                       # Flutter dependencies
│
└── PROJECT_README.md                      # This file
```

## 🔑 API Keys Required

### OpenAI (for AI Chatbot)
- Sign up: https://platform.openai.com
- Create API key in dashboard
- Add to `.env` as `OPENAI_API_KEY`

### VirusTotal (for URL scanning)
- Sign up: https://www.virustotal.com/gui/join-us
- Get free API key
- Add to `.env` as `VIRUSTOTAL_API_KEY`

### AbuseIPDB (for IP checking)
- Sign up: https://www.abuseipdb.com/register
- Generate API key
- Add to `.env` as `ABUSEIPDB_API_KEY`

### PhishTank (for phishing detection)
- Register: https://www.phishtank.com/api_register.php
- Get API key
- Add to `.env` as `PHISHTANK_API_KEY`

## 🛠️ Development

### Running Backend in Development
```bash
cd backend
python app.py
```

### Running Flutter App
```bash
cd flutter_app
flutter run
```

### Building Flutter App for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## 📝 TODO: Implementation Tasks

The project structure is complete, but the following features need API integration:

### Backend (app.py)
1. **AI Chatbot** (`generate_chat_response` function):
   - Implement OpenAI API integration
   - Add conversation history management
   - Add cybersecurity-specific prompts

2. **URL/IP Checker** (`check_url_safety` function):
   - Integrate VirusTotal API
   - Integrate AbuseIPDB API
   - Integrate PhishTank API
   - Parse and combine results

3. **Device Scanner** (`scan_device` function):
   - Add actual device scanning logic
   - Check app permissions
   - Analyze network connections
   - Detect suspicious patterns

### Flutter App
1. Update `baseUrl` in `api_service.dart` for production
2. Add error handling and retry logic
3. Implement offline mode
4. Add data caching

## 🔒 Security Notes

- Never commit `.env` file to version control
- Keep API keys secure and rotate them regularly
- Use HTTPS in production
- Implement rate limiting on backend
- Add authentication for production use

## 📱 Testing

### Test Backend
```bash
curl http://localhost:5000/api/health
```

### Test Flutter App
- Use Android emulator or physical device
- Ensure backend is running
- Check console for API errors

## 🚀 Deployment

### Backend Deployment Options
- **Heroku**: Easy Python deployment
- **AWS Lambda**: Serverless option
- **Google Cloud Run**: Container-based deployment
- **DigitalOcean**: Traditional VPS

### Flutter App Deployment
- **Google Play Store**: For Android
- **Apple App Store**: For iOS
- Update `baseUrl` to production URL before building

## 📄 License

This project is for educational purposes.

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📧 Support

For questions or support, please create an issue in the repository.

---

**Note**: This project provides a foundation. You need to add your API keys and implement the actual API integration logic in the backend.
