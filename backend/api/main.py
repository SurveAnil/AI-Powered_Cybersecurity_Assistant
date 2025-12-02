from fastapi import FastAPI, HTTPException, Depends
from fastapi.security import APIKeyHeader
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Dict, Any
from chat_engine import chat_engine
from config import settings

app = FastAPI(title="CyGuard API")

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Update with your frontend URL in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# API key security
api_key_header = APIKeyHeader(name="X-API-Key")

def verify_api_key(api_key: str = Depends(api_key_header)):
    if api_key != settings.API_KEY:
        raise HTTPException(
            status_code=401,
            detail="Invalid API key"
        )
    return api_key

class QueryRequest(BaseModel):
    query: str

class Source(BaseModel):
    type: str
    title: str
    url: str = None
    page: int = None
    snippet: str

class ChatResponse(BaseModel):
    answer: str
    sources: List[Source]
    used_knowledge_base: bool
    model: str

@app.post("/chat", response_model=ChatResponse)
async def chat(
    request: QueryRequest,
    api_key: str = Depends(verify_api_key)
) -> Dict[str, Any]:
    """Process a chat query and return a response with sources."""
    if not request.query.strip():
        raise HTTPException(
            status_code=400,
            detail="Query cannot be empty"
        )
    
    try:
        response = chat_engine.generate_answer(request.query)
        return response
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Error processing query: {str(e)}"
        )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)