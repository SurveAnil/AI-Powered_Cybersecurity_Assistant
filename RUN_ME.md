# 🚀 Quick Start - Run Your Project Now!

## ✅ Prerequisites Check
- [ ] Python 3.8+ installed
- [ ] Flutter SDK installed  
- [ ] Android Emulator or device ready

---

## 🎯 **2-Step Launch**

### **Step 1: Start Backend (Terminal 1)**
```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

**✅ Success when you see:**
```
🚀 Starting AI Cybersecurity Assistant Backend...
🔑 API Keys Status:
   - OpenRouter: ✅ Configured
   - VirusTotal: ✅ Configured
   - AbuseIPDB: ✅ Configured
   - URLScan: ✅ Configured
🤖 Using Model: deepseek/deepseek-chat-v3-0324:free
```

### **Step 2: Start Flutter App (Terminal 2)**
```bash
cd flutter_app
flutter pub get
flutter run
```

**✅ Success when you see:**
```
Connected devices:
[1] Android SDK built for x86 (mobile)
```

Choose device number and hit Enter.

---

## 🧪 **Quick Test**

### **Test 1: AI Chat**
1. Open app → "AI Chatbot" tab
2. Type: `What is ransomware?`
3. ✅ **Should work**: AI explains ransomware

### **Test 2: URL Scan**
1. In chatbot, type: `Is google.com safe?`
2. ✅ **Should work**: Scans URL automatically and AI explains results

### **Test 3: Connection Test**
1. Click "Test Server Connection" button
2. ✅ **Should work**: Shows "200 - OK" message

---

## ⚡ **What's Working**

| Feature | Status |
|---------|--------|
| 🤖 AI Chatbot (DeepSeek) | ✅ Working |
| 🔍 Auto URL Detection | ✅ Working |
| 🛡️ VirusTotal Scanning | ✅ Working |
| 📊 AbuseIPDB Check | ✅ Working |
| 🌐 URLScan Analysis | ✅ Working |
| 💬 Clickable URLs | ✅ Working |

---

## 🐛 **Quick Fixes**

### **Can't connect to backend?**
Update Flutter app URL:
- `flutter_app/lib/services/api_service.dart`
- Change line 9 to: `'http://YOUR_IP:5000/api'`

### **Backend error?**
```bash
cd backend
venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

### **Flutter error?**
```bash
cd flutter_app
flutter clean
flutter pub get
flutter run
```

---

## 📚 **Full Documentation**

- 📖 **Complete Setup**: `INTEGRATION_STATUS.md`
- 🚀 **Quick Guide**: `QUICK_START.md`
- 📋 **Project Info**: `PROJECT_README.md`

---

## 💡 **Example Messages to Try**

```
What is phishing?
Is https://google.com safe?
Check 8.8.8.8
What is a firewall?
Explain man-in-the-middle attacks
Is http://example.com safe?
```

---

## 🎉 **That's It!**

Your AI-Powered Cybersecurity Assistant with:
- ✅ DeepSeek AI model
- ✅ Multi-source threat intelligence
- ✅ Automatic URL/IP scanning
- ✅ Real-time analysis

**Everything is configured and ready to use!**

Just run the 2 commands above and start chatting! 🚀
