# Backend – AI Cybersecurity Assistant API

Python / Flask backend that acts as a secure proxy between the mobile app and third‑party services:

- OpenRouter (DeepSeek chat model) for AI responses.
- VirusTotal, AbuseIPDB, URLScan.io for URL/IP reputation.

The mobile app **never sees API keys**; it only calls this backend over HTTP/HTTPS.

## Endpoints

- `GET /api/health` – Simple health check.
- `POST /api/chat` – AI chatbot with optional URL/IP auto‑detection.
- `POST /api/check-url` – Direct URL/IP safety check.
- `GET /api/scan-device` – Returns a basic device security summary (stubbed).

## Environment variables

Set these in `.env` (local) or on your hosting platform (Render):

- `OPENROUTER_API_KEY=<<OPENROUTER_API_KEY_HERE>>`
- `VIRUSTOTAL_API_KEY=<<VIRUSTOTAL_API_KEY_HERE>>`
- `ABUSEIPDB_API_KEY=<<ABUSEIPDB_API_KEY_HERE>>`
- `URLSCAN_API_KEY=<<URLSCAN_API_KEY_HERE>>`
- `FLASK_DEBUG=false` (recommended in production)
- `PORT=5000` (Render sets this automatically; local default is 5000)

## Local development

```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt

# copy .env.example to .env and fill in real keys (do NOT commit .env)
python app.py
```

The server will print local and network URLs on startup.

## Deploying to Render (summary)

1. Push this repo to GitHub.
2. Create a **Web Service** on Render, pointing to this repo.
3. Set **Root Directory** to `backend`.
4. Build command:
   ```bash
   pip install -r requirements.txt
   ```
5. Start command:
   ```bash
   gunicorn app:app --bind 0.0.0.0:$PORT
   ```
6. Add env vars on Render for all API keys plus `PYTHON_VERSION=3.11.1`.

Once live, you’ll get a URL like `https://<service>.onrender.com`. Use `https://<service>.onrender.com/api` as `API_BASE_URL` in the Flutter build.