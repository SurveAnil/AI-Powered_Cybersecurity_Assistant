# AI-Powered Cybersecurity Assistant

This project is a full-stack, AI-assisted cybersecurity helper consisting of:

- **Flutter mobile app** in `flutter_app/`
- **Python backend API** in `backend/`

The app lets users chat with an AI security assistant, scan URLs/IPs for threats, and run a basic device security check. All sensitive API keys live on the backend; the mobile app only talks to the backend over HTTP/HTTPS.

## Repository layout

- `backend/` – Flask backend exposing `/api/chat`, `/api/check-url`, `/api/scan-device`, `/api/health`.
- `flutter_app/` – Flutter application (Android/iOS) that calls the backend via `API_BASE_URL`.
- `ARCHITECTURE.md` – Detailed system architecture and data flow.
- `RUN_ME.md` – Quick local run instructions.

## Quick start (local)

1. **Backend**
   ```bash
   cd backend
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   # create .env from .env.example and fill in keys
   python app.py
   ```

2. **Flutter app**
   ```bash
   cd flutter_app
   flutter pub get
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api
   ```

## Deployment overview (Render + APK)

- Deploy `backend/` as a **Render Web Service** using `gunicorn app:app --bind 0.0.0.0:$PORT`.
- Configure env vars on Render: `OPENROUTER_API_KEY`, `VIRUSTOTAL_API_KEY`, `ABUSEIPDB_API_KEY`, `URLSCAN_API_KEY`, `PYTHON_VERSION=3.11.1`.
- Build an APK pointing to that URL:
  ```bash
  cd flutter_app
  flutter build apk --release \
    --dart-define=API_BASE_URL=https://<your-render-service>.onrender.com/api
  ```

See `PROJECT_README.md`, `QUICK_START.md`, and `RUN_ME.md` for more detailed docs.