from typing import List, Dict, Any, Optional
import chromadb
from chromadb.config import Settings
from embeddings import get_embedding
from config import settings

class VectorStore:
    def __init__(self):
        self.client = None
        self.collection = None
        self.initialize()
    
    def initialize(self):
        """Initialize the vector store with the configured backend."""
        if settings.VECTOR_DB == "chroma":
            self.client = chromadb.Client(Settings(
                chroma_db_impl="duckdb+parquet",
                persist_directory=str(settings.KB_PERSIST_DIR)
            ))
            self.collection = self.client.get_or_create_collection(name="cyguard_kb")
        else:
            raise ValueError(f"Unsupported vector store: {settings.VECTOR_DB}")

def init_vector_store(config) -> VectorStore:
    """Initialize and return a vector store instance."""
    return VectorStore()

def upsert_documents(store: VectorStore, docs: List[Dict[str, Any]]):
    """Add or update documents in the vector store."""
    ids = [d["id"] for d in docs]
    texts = [d["text"] for d in docs]
    metadatas = [d["metadata"] for d in docs]
    
    # Generate embeddings in batches
    embeddings = [get_embedding(text) for text in texts]
    
    # Add to collection
    store.collection.add(
        ids=ids,
        documents=texts,
        metadatas=metadatas,
        embeddings=embeddings
    )

def similarity_search(
    store: VectorStore,
    query: str,
    k: int = 5,
    score_threshold: float = settings.SIMILARITY_THRESHOLD
) -> List[Dict[str, Any]]:
    """Search for similar documents in the vector store."""
    query_embedding = get_embedding(query)
    
    results = store.collection.query(
        query_embeddings=[query_embedding],
        n_results=k,
        include=["metadatas", "distances", "documents"]
    )
    
    # Format and filter results
    formatted_results = []
    for i in range(len(results["documents"][0])):
        distance = results["distances"][0][i]
        if distance <= score_threshold:
            formatted_results.append({
                "text": results["documents"][0][i],
                "metadata": results["metadatas"][0][i],
                "score": 1 - distance  # Convert distance to similarity score
            })
    
    return formatted_results