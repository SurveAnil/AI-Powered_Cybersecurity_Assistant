from pathlib import Path
from typing import List
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # API Keys and Authentication
    OPENROUTER_API_KEY: str
    SERPAPI_KEY: str = ""  # Optional, for web fallback
    API_KEY: str  # For securing the chat endpoint
    
    # Vector DB Configuration
    VECTOR_DB: str = "chroma"  # Options: chroma, faiss, pinecone
    KB_PERSIST_DIR: Path = Path("./knowledge_base")
    SIMILARITY_THRESHOLD: float = 0.75
    
    # Document Processing
    MAX_CHUNK_TOKENS: int = 500
    CHUNK_OVERLAP: int = 50
    
    # Model Configuration
    EMBEDDING_PROVIDER: str = "sentence-transformers"  # Options: openai, sentence-transformers
    LLM_PROVIDER: str = "openrouter"  # Options: openai, local, openrouter
    LLM_MODEL: str = "mistralai/mistral-7b-instruct:free"
    
    # Web Fallback
    GOV_SEARCH_PROVIDERS: List[str] = [
        "cisa.gov",
        "cert-in.org.in",
        "gov.in",
        ".gov"
    ]
    MAX_WEB_RESULTS: int = 3
    
    # Rate Limiting
    RATE_LIMIT_PER_MINUTE: int = 60
    
    class Config:
        env_file = ".env"

settings = Settings()