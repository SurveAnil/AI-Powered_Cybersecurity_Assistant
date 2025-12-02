# CyGuard - AI Cybersecurity Assistant

CyGuard is an AI-powered cybersecurity assistant that provides accurate, sourced information from trusted government cybersecurity resources.

## Features

- Pre-built knowledge base from trusted government cybersecurity PDFs
- Vector similarity search for relevant context
- Fallback to trusted government websites
- Secure API with rate limiting
- Docker support for easy deployment

## Setup

1. Create a virtual environment and install dependencies:

```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
```

2. Create a .env file with your configuration:

```env
OPENAI_API_KEY=your-openai-api-key
SERPAPI_KEY=your-serpapi-key  # Optional
API_KEY=your-api-key-for-securing-endpoints
```

3. Process your trusted PDFs to build the knowledge base:

```bash
python pdf_ingestion.py --input-dir ./trusted_pdfs
```

4. Start the API server:

```bash
uvicorn api.main:app --reload
```

## Docker Deployment

Build and run with Docker:

```bash
docker build -t cyguard .
docker run -p 8000:8000 -v $(pwd)/knowledge_base:/app/knowledge_base cyguard
```

## API Usage

The API exposes a single endpoint for chat:

```bash
curl -X POST "http://localhost:8000/chat" \
  -H "X-API-Key: your-api-key" \
  -H "Content-Type: application/json" \
  -d '{"query": "What are current best practices for password security?"}'
```

Response format:

```json
{
  "answer": "Based on current guidelines...",
  "sources": [
    {
      "type": "kb",
      "title": "NIST-Password-Guidelines-2023.pdf",
      "page": 12,
      "snippet": "..."
    }
  ],
  "used_knowledge_base": true,
  "model": "gpt-4"
}
```

## Configuration

Edit `config.py` to customize:

- Vector database backend (Chroma/FAISS/Pinecone)
- Embedding provider (OpenAI/SentenceTransformers)
- LLM settings
- Similarity thresholds
- Rate limits
- Trusted government domains

## Security Notes

- Only process trusted PDFs through the offline ingestion pipeline
- Keep your API key secure
- Update the CORS settings in production
- Monitor rate limits and API usage