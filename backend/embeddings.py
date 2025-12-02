from typing import List, Dict, Any, Optional
from openai import OpenAI
from sentence_transformers import SentenceTransformer
from config import settings

class EmbeddingProvider:
    def __init__(self):
        self.provider = settings.EMBEDDING_PROVIDER
        self.model: Optional[SentenceTransformer] = None
        
        if self.provider == "openai":
            self.client = OpenAI(api_key=settings.OPENAI_API_KEY)
        elif self.provider == "sentence-transformers":
            self.model = SentenceTransformer('all-MiniLM-L6-v2')
    
    def get_embedding(self, text: str) -> List[float]:
        """Generate embeddings for the given text."""
        if self.provider == "openai":
            return self._get_openai_embedding(text)
        elif self.provider == "sentence-transformers":
            return self._get_sentence_transformer_embedding(text)
        else:
            raise ValueError(f"Unsupported embedding provider: {self.provider}")
    
    def _get_openai_embedding(self, text: str) -> List[float]:
        """Get embeddings using OpenAI's API."""
        try:
            response = self.client.embeddings.create(
                model="text-embedding-ada-002",
                input=text
            )
            return response.data[0].embedding
        except Exception as e:
            print(f"OpenAI Embedding API error: {str(e)}")
            raise
    
    def _get_sentence_transformer_embedding(self, text: str) -> List[float]:
        """Get embeddings using Sentence Transformers."""
        embedding = self.model.encode(text)
        return embedding.tolist()

# Create a global instance
embedding_provider = EmbeddingProvider()

def get_embedding(text: str) -> List[float]:
    """Convenience function to get embeddings."""
    return embedding_provider.get_embedding(text)