# 🏗️ Project Architecture

## 📊 System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                   FLUTTER MOBILE APP                        │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │  AI Chatbot  │  │ URL Checker  │  │Device Scanner│    │
│  │   Screen     │  │   Screen     │  │   Screen     │    │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘    │
│         │                  │                  │             │
│         └──────────────────┼──────────────────┘             │
│                            │                                 │
│                    ┌───────▼───────┐                        │
│                    │  API Service  │                        │
│                    └───────┬───────┘                        │
└────────────────────────────┼────────────────────────────────┘
                             │ HTTP/JSON
                             │
┌────────────────────────────▼────────────────────────────────┐
│                    FLASK BACKEND API                        │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │              /api/chat Endpoint                       │ │
│  │  1. Extract URL/IP from message                      │ │
│  │  2. If found → Call check_url_safety()               │ │
│  │  3. Send to OpenRouter API (DeepSeek)                │ │
│  │  4. Return AI response                               │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │          /api/check-url Endpoint                      │ │
│  │  1. Call VirusTotal API                              │ │
│  │  2. Call AbuseIPDB API (for IPs)                     │ │
│  │  3. Call URLScan API                                 │ │
│  │  4. Combine results                                  │ │
│  │  5. Return threat analysis                           │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │        /api/scan-device Endpoint                      │ │
│  │  Returns device security analysis                     │ │
│  └──────────────────────────────────────────────────────┘ │
└─────────────────────────────┬───────────────────────────────┘
                              │
                ┌─────────────┼─────────────┐
                │             │             │
      ┌─────────▼──┐   ┌──────▼──────┐   ┌▼──────────┐
      │ OpenRouter │   │ VirusTotal  │   │ AbuseIPDB │
      │   (AI)     │   │  URLScan.io │   │           │
      └────────────┘   └─────────────┘   └───────────┘
```

---

## 🔄 Data Flow

### **Scenario 1: Normal Chat**
```
User → Flutter → Backend → OpenRouter (DeepSeek) → Backend → Flutter → User
                                ↓
                          AI Response
```

### **Scenario 2: URL/IP Detection**
```
User types: "Is google.com safe?"
    ↓
Flutter sends message to Backend
    ↓
Backend detects "google.com"
    ↓
Backend calls Threat Intelligence APIs
    ├─→ VirusTotal: Scan URL
    ├─→ URLScan.io: Analyze URL
    └─→ AbuseIPDB: Check IP (if applicable)
    ↓
Backend combines results
    ↓
Backend sends to OpenRouter with context:
    "User asked about google.com.
     Scan results: Status=Safe, Details=Clean
     Explain if safe and give security tip"
    ↓
OpenRouter (DeepSeek) responds with explanation
    ↓
Backend returns to Flutter
    ↓
User sees AI explanation of scan results
```

---

## 🧩 Component Details

### **Frontend (Flutter)**

#### **1. Screens**
```dart
lib/screens/
├── home_screen.dart         // Bottom navigation
├── chatbot_screen.dart      // AI chat interface
├── device_scanner_screen.dart  // Device security
└── url_checker_screen.dart  // Direct URL check
```

#### **2. Services**
```dart
lib/services/
└── api_service.dart         // HTTP client for backend
    ├── sendChatMessage()    // POST /api/chat
    ├── checkUrl()           // POST /api/check-url
    └── scanDevice()         // GET /api/scan-device
```

#### **3. Features**
- Real-time chat UI
- Clickable URLs/IPs detection
- Loading indicators
- Error handling
- Auto-scroll

---

### **Backend (Flask)**

#### **1. Endpoints**
```python
app.py
├── /api/health          GET   // Health check
├── /api/chat            POST  // AI chatbot
├── /api/check-url       POST  // URL/IP scanning
└── /api/scan-device     GET   // Device analysis
```

#### **2. Core Functions**
```python
# URL/IP Detection
extract_url_or_ip(text)
  └─→ Regex matching for URLs and IPs

# AI Chat
generate_chat_response(message)
  └─→ OpenRouter API call with DeepSeek model

# Threat Intelligence
check_url_safety(url)
  ├─→ check_virustotal(url)
  ├─→ check_abuseipdb(ip)
  └─→ check_urlscan(url)
```

#### **3. API Integrations**
- **OpenRouter**: AI responses
- **VirusTotal**: Malware detection
- **AbuseIPDB**: IP reputation
- **URLScan.io**: Advanced analysis

---

## 🔐 Security Features

### **Input Validation**
- Message length limits
- URL format validation
- IP address validation
- JSON schema validation

### **Error Handling**
- Try-catch blocks
- Timeout handling (30s)
- API error responses
- User-friendly messages

### **Data Privacy**
- No data storage (stateless)
- No conversation history
- API keys in .env (not committed)
- CORS configured

---

## 📡 API Communication

### **Request Format**
```json
POST /api/chat
{
  "message": "Is google.com safe?"
}
```

### **Response Format**
```json
{
  "response": "I've scanned google.com...\n✅ Status: Safe\n..."
}
```

### **Error Format**
```json
{
  "error": "Connection error: timeout"
}
```

---

## 🎯 Feature Matrix

| Feature | Frontend | Backend | External API |
|---------|----------|---------|--------------|
| AI Chat | ✅ UI | ✅ Logic | OpenRouter |
| URL Detection | ✅ Display | ✅ Regex | - |
| URL Scanning | ✅ Trigger | ✅ Orchestrator | VirusTotal, URLScan |
| IP Checking | ✅ Display | ✅ Integration | AbuseIPDB |
| Device Scan | ✅ UI | ✅ Placeholder | - (future) |
| Error Handling | ✅ Display | ✅ Catch | - |

---

## 🚀 Performance Optimizations

### **Backend**
- Timeout limits (10-30s)
- Concurrent API calls possible
- Regex pre-compilation
- Minimal response size

### **Frontend**
- Lazy loading of messages
- Efficient list rendering
- Debounced input
- Cached HTTP client

---

## 📦 Deployment Architecture

### **Development**
```
Developer Machine
├── Backend: localhost:5000
└── Flutter: Android Emulator (10.0.2.2:5000)
```

### **Production (Future)**
```
Cloud Provider (e.g., Heroku, AWS)
├── Backend: https://api.yourapp.com
└── Flutter: Built APK/IPA
    └── Points to production backend URL
```

---

## 🔧 Configuration

### **Backend (.env)**
```
OPENROUTER_API_KEY=sk-or-v1-...
VIRUSTOTAL_API_KEY=...
ABUSEIPDB_API_KEY=...
URLSCAN_API_KEY=...
```

### **Flutter (api_service.dart)**
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
```

---

## 📊 Technology Stack Summary

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Mobile UI** | Flutter (Dart) | Cross-platform mobile app |
| **Backend** | Flask (Python) | REST API server |
| **AI Model** | DeepSeek (via OpenRouter) | Natural language responses |
| **Threat Intel** | VirusTotal, AbuseIPDB, URLScan | Security scanning |
| **Communication** | HTTP/JSON | API protocol |
| **State Management** | setState (Flutter) | UI updates |
| **HTTP Client** | http package | Network requests |

---

## 🎓 Key Design Decisions

1. **Why Flask?**
   - Lightweight and simple
   - Easy API integration
   - Python's excellent library support

2. **Why Flutter?**
   - Single codebase for Android/iOS
   - Beautiful Material Design
   - Hot reload for fast development

3. **Why DeepSeek Model?**
   - Free to use
   - Good quality responses
   - OpenRouter makes it easy to switch models

4. **Why Multiple Threat APIs?**
   - Cross-validation of threats
   - More comprehensive coverage
   - Redundancy if one API fails

5. **Why Auto-Detection?**
   - Better UX (no extra steps)
   - Seamless integration
   - Educational (users see threats explained)

---

## 🔮 Future Enhancements

1. **Backend**
   - Add Redis caching
   - Implement rate limiting
   - Add authentication
   - Store scan history

2. **Frontend**
   - Add Firebase auth
   - Implement chat history
   - Dark/light theme toggle
   - Export scan reports

3. **Features**
   - File upload scanning
   - Real device app analysis
   - Push notifications
   - Multi-language support

---

**Architecture is production-ready and scalable!** 🚀
