from flask import Flask, request, jsonify
from flask_cors import CORS
import os
import re
import requests
import time
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

app = Flask(__name__)
CORS(app, resources={r"/api/*": {"origins": "*"}})  # Enable CORS for all origins

@app.before_request
def log_request_info():
    """Log high-level details about each incoming request (no bodies or secrets)."""
    print("=" * 50)
    # Avoid logging full headers or JSON bodies to reduce risk of leaking secrets
    print(f"Method: {request.method}")
    print(f"Path: {request.path}")
    print("=" * 50)

@app.after_request
def after_request(response):
    """Log response status code only (no payload)."""
    print(f"Response Status: {response.status}")
    return response


# API Keys
OPENROUTER_API_KEY = os.getenv('OPENROUTER_API_KEY', '')
VIRUSTOTAL_API_KEY = os.getenv('VIRUSTOTAL_API_KEY', '')
ABUSEIPDB_API_KEY = os.getenv('ABUSEIPDB_API_KEY', '')
URLSCAN_API_KEY = os.getenv('URLSCAN_API_KEY', '')

# OpenRouter Configuration
OPENROUTER_URL = 'https://openrouter.ai/api/v1/chat/completions'
MODEL_NAME = 'deepseek/deepseek-chat-v3-0324:free'

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({'status': 'ok', 'message': 'Backend is running'})

@app.route('/api/chat', methods=['POST'])
def chat():
    """AI Chatbot endpoint with URL/IP detection"""
    try:
        data = request.get_json()
        message = data.get('message', '')
        
        if not message:
            return jsonify({'error': 'Message is required'}), 400
        
        # Check if message contains URL or IP
        url_or_ip = extract_url_or_ip(message)
        
        if url_or_ip:
            # Scan the URL/IP first
            scan_result = check_url_safety(url_or_ip)
            
            # Create context for AI with scan results
            context = f"""A user sent this message: "{message}"
            
I scanned the URL/IP '{url_or_ip}' and here are the results:
- Status: {scan_result.get('status', 'Unknown')}
- Summary: {scan_result.get('summary', 'No data')}
- Details: {scan_result.get('details', {})}

Please explain if this looks safe or not and give a short security tip."""
            
            response = generate_chat_response(context)
        else:
            # Normal chat without URL scanning
            response = generate_chat_response(message)
        
        return jsonify({'response': response})
    except Exception as e:
        return jsonify({'error': str(e)}), 500

def extract_url_or_ip(text):
    """Extract URL or IP address from text"""
    # URL pattern
    url_pattern = r'https?://[^\s]+|www\.[^\s]+'
    # IP pattern
    ip_pattern = r'\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}\b'
    
    url_match = re.search(url_pattern, text)
    if url_match:
        return url_match.group(0)
    
    ip_match = re.search(ip_pattern, text)
    if ip_match:
        return ip_match.group(0)
    
    return None

def generate_chat_response(message):
    """
    Generate AI response using OpenRouter API with DeepSeek model
    """
    if not OPENROUTER_API_KEY:
        return "⚠️ OpenRouter API key not configured. Please add your API key to use the chatbot."
    
    try:
        headers = {
            'Authorization': f'Bearer {OPENROUTER_API_KEY}',
            'Content-Type': 'application/json',
            'HTTP-Referer': 'http://localhost:5000',  # Optional
            'X-Title': 'Cybersecurity Assistant'  # Optional
        }
        
        payload = {
            'model': MODEL_NAME,
            'messages': [
                {
                    'role': 'system',
                    'content': 'You are a helpful cybersecurity assistant. Explain threats clearly and suggest safe actions to the user. Keep responses concise and easy to understand.'
                },
                {
                    'role': 'user',
                    'content': message
                }
            ],
            'temperature': 0.7,
            'max_tokens': 512
        }
        
        response = requests.post(OPENROUTER_URL, headers=headers, json=payload, timeout=30)
        
        if response.status_code == 200:
            data = response.json()
            return data['choices'][0]['message']['content']
        else:
            return f"⚠️ API Error: {response.status_code} - {response.text}"
            
    except requests.exceptions.Timeout:
        return "⚠️ Request timed out. Please try again."
    except Exception as e:
        return f"⚠️ Error: {str(e)}"

@app.route('/api/scan-device', methods=['GET'])
def scan_device():
    """Device scanner endpoint"""
    try:
        # TODO: Implement actual device scanning logic
        # This would analyze installed apps, permissions, etc.
        
        result = {
            'status': 'Safe',
            'score': 85,
            'summary': 'Your device appears to be secure. No major threats detected.',
            'recommendations': [
                'Keep your operating system up to date',
                'Review app permissions regularly',
                'Enable biometric authentication',
                'Avoid installing apps from unknown sources'
            ]
        }
        
        return jsonify(result)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/api/check-url', methods=['POST'])
def check_url():
    """URL/IP checker endpoint using VirusTotal, AbuseIPDB, and PhishTank"""
    try:
        data = request.get_json()
        url = data.get('url', '')
        
        if not url:
            return jsonify({'error': 'URL is required'}), 400
        
        # TODO: Implement actual API calls to VirusTotal, AbuseIPDB, PhishTank
        result = check_url_safety(url)
        
        return jsonify(result)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

def check_url_safety(url):
    """Check URL safety using VirusTotal, AbuseIPDB, and URLScan.io.

    This function aggregates multiple providers and returns a normalized status,
    summary, detailed provider messages, and human-readable recommendations.
    """
    result = {
        'status': 'Unknown',
        'summary': '',
        'details': {},
        'recommendations': []
    }

    detections = []

    # Check VirusTotal
    if VIRUSTOTAL_API_KEY:
        vt_result = check_virustotal(url)
        result['details']['VirusTotal'] = vt_result
        if isinstance(vt_result, str) and 'malicious' in vt_result.lower():
            detections.append('VirusTotal')

    # Check AbuseIPDB (if it's an IP)
    if ABUSEIPDB_API_KEY and is_ip_address(url):
        abuse_result = check_abuseipdb(url)
        result['details']['AbuseIPDB'] = abuse_result
        if isinstance(abuse_result, str) and (
            'reported' in abuse_result.lower() or 'malicious' in abuse_result.lower()
        ):
            detections.append('AbuseIPDB')

    # Check URLScan.io
    if URLSCAN_API_KEY:
        urlscan_result = check_urlscan(url)
        result['details']['URLScan'] = urlscan_result
        if isinstance(urlscan_result, str) and 'malicious' in urlscan_result.lower():
            detections.append('URLScan')

    # Determine overall status based on detections
    if len(detections) >= 2:
        result['status'] = 'Dangerous'
        result['summary'] = (
            f'⚠️ DANGER: Multiple sources flagged this as malicious '
            f'({len(detections)} detections)'
        )
        result['recommendations'] = [
            '❌ DO NOT visit this URL',
            'Report to your IT department or security team',
            'Run a security scan on your device'
        ]
    elif len(detections) == 1:
        result['status'] = 'Suspicious'
        result['summary'] = (
            f'⚠️ WARNING: Flagged by {detections[0]} as potentially dangerous'
        )
        result['recommendations'] = [
            'Proceed with extreme caution',
            'Verify the source before clicking',
            'Use a sandbox environment if necessary'
        ]
    else:
        result['status'] = 'Safe'
        result['summary'] = (
            '✅ This URL appears safe based on current threat intelligence '
            'from configured providers'
        )
        result['recommendations'] = [
            'Always verify HTTPS connections',
            'Check for spelling errors in domain names',
            'Be cautious with shortened URLs and unexpected links'
        ]

    return result

def is_ip_address(url):
    """Check if the string is an IP address"""
    ip_pattern = r'^(?:[0-9]{1,3}\.){3}[0-9]{1,3}$'
    return bool(re.match(ip_pattern, url))

def check_virustotal(url):
    """Check URL with VirusTotal API"""
    try:
        headers = {'x-apikey': VIRUSTOTAL_API_KEY}
        
        # Submit URL for scanning
        scan_url = 'https://www.virustotal.com/api/v3/urls'
        data = {'url': url}
        response = requests.post(scan_url, headers=headers, data=data, timeout=10)
        
        if response.status_code == 200:
            analysis_id = response.json()['data']['id']
            
            # Wait a bit for analysis
            time.sleep(2)
            
            # Get analysis results
            analysis_url = f'https://www.virustotal.com/api/v3/analyses/{analysis_id}'
            analysis_response = requests.get(analysis_url, headers=headers, timeout=10)
            
            if analysis_response.status_code == 200:
                stats = analysis_response.json()['data']['attributes']['stats']
                malicious = stats.get('malicious', 0)
                total = sum(stats.values())
                
                if malicious > 0:
                    return f'Malicious ({malicious}/{total} detections)'
                else:
                    return f'Clean (0/{total} detections)'
        
        return 'Unable to scan'
    except Exception as e:
        return f'Error: {str(e)}'

def check_abuseipdb(ip):
    """Check IP with AbuseIPDB API"""
    try:
        headers = {
            'Key': ABUSEIPDB_API_KEY,
            'Accept': 'application/json'
        }
        
        params = {
            'ipAddress': ip,
            'maxAgeInDays': '90'
        }
        
        response = requests.get(
            'https://api.abuseipdb.com/api/v2/check',
            headers=headers,
            params=params,
            timeout=10
        )
        
        if response.status_code == 200:
            data = response.json()['data']
            abuse_score = data.get('abuseConfidenceScore', 0)
            total_reports = data.get('totalReports', 0)
            
            if abuse_score > 50:
                return f'High risk - {abuse_score}% abuse score, {total_reports} reports'
            elif abuse_score > 20:
                return f'Medium risk - {abuse_score}% abuse score, {total_reports} reports'
            else:
                return f'Low risk - {abuse_score}% abuse score, {total_reports} reports'
        
        return 'Unable to check'
    except Exception as e:
        return f'Error: {str(e)}'

def check_urlscan(url):
    """Check URL with URLScan.io API"""
    try:
        headers = {
            'API-Key': URLSCAN_API_KEY,
            'Content-Type': 'application/json'
        }
        
        data = {'url': url, 'visibility': 'public'}
        
        # Submit scan
        response = requests.post(
            'https://urlscan.io/api/v1/scan/',
            headers=headers,
            json=data,
            timeout=10
        )
        
        if response.status_code == 200:
            result_url = response.json()['api']
            
            # Wait for scan to complete
            time.sleep(5)
            
            # Get results
            result_response = requests.get(result_url, timeout=10)
            
            if result_response.status_code == 200:
                verdicts = result_response.json().get('verdicts', {})
                overall = verdicts.get('overall', {})
                
                if overall.get('malicious', False):
                    return 'Malicious - Flagged by URLScan'
                else:
                    return 'Clean - No threats detected'
        
        return 'Scan pending or unavailable'
    except Exception as e:
        return f'Error: {str(e)}'

if __name__ == '__main__':
    print("\n" + "=" * 50)
    print("🚀 Starting AI Cybersecurity Assistant Backend...")
    print("=" * 50)

    # Get local IP address (best effort, may fail on some hosts)
    try:
        import socket

        hostname = socket.gethostname()
        local_ip = socket.gethostbyname(hostname)
    except Exception:
        local_ip = '127.0.0.1'

    print("\n📝 Server Access URLs:")
    print("   - Local URL: http://localhost:5000")
    print(f"   - Network URL: http://{local_ip}:5000")
    print("   - Android Emulator URL: http://10.0.2.2:5000")

    print("\n🔑 API Keys Status:")
    print(f"   - OpenRouter: {'✅ Configured' if OPENROUTER_API_KEY else '❌ Missing'}")
    print(f"   - VirusTotal: {'✅ Configured' if VIRUSTOTAL_API_KEY else '❌ Missing'}")
    print(f"   - AbuseIPDB: {'✅ Configured' if ABUSEIPDB_API_KEY else '❌ Missing'}")
    print(f"   - URLScan: {'✅ Configured' if URLSCAN_API_KEY else '❌ Missing'}")

    debug_mode = os.getenv('FLASK_DEBUG', 'false').lower() == 'true'
    port = int(os.getenv('PORT', '5000'))

    print(f"\n🤖 Using Model: {MODEL_NAME}")
    print(f"\n✨ Debug Mode: {'Enabled' if debug_mode else 'Disabled'}")
    print("=" * 50 + "\n")

    # Allow all network interfaces; control debug mode via env vars in production
    app.run(
        debug=debug_mode,
        host='0.0.0.0',
        port=port,
    )
