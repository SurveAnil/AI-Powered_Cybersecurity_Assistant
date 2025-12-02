from typing import Dict, Any, List
from config import settings
from vector_store import init_vector_store, similarity_search
from web_fallback import web_fallback
from openai import OpenAI

class ChatEngine:
    def __init__(self):
        self.vector_store = init_vector_store(settings)
        self.client = OpenAI(api_key=settings.OPENAI_API_KEY)
    
    def get_relevant_context(self, query: str) -> List[Dict[str, Any]]:
        """Get relevant context from the vector store."""
        return similarity_search(
            self.vector_store,
            query,
            k=5,
            score_threshold=settings.SIMILARITY_THRESHOLD
        )
    
    def generate_answer(self, query: str) -> Dict[str, Any]:
        """Generate an answer using the LLM with context."""
        # Get relevant context from knowledge base
        context_results = self.get_relevant_context(query)
        
        # Initialize response structure
        response = {
            "answer": "",
            "sources": [],
            "used_knowledge_base": bool(context_results),
            "model": settings.LLM_MODEL
        }
        
        # Prepare context for the LLM
        if context_results:
            # Use knowledge base results
            context = self._format_context_for_llm(context_results)
            response["sources"].extend([{
                "type": "kb",
                "title": result["metadata"]["source"],
                "page": result["metadata"]["page"],
                "snippet": result["text"][:200] + "..."
            } for result in context_results])
        else:
            # Fallback to web search
            web_results = web_fallback.search_gov_portals(query)
            if web_results:
                context = self._format_web_results_for_llm(web_results)
                response["sources"].extend(web_results)
            else:
                context = "No relevant information found in the knowledge base or trusted sources."
        
        # Generate answer using the LLM
        if settings.LLM_PROVIDER == "openai":
            response["answer"] = self._generate_openai_response(query, context)
        else:
            raise ValueError(f"Unsupported LLM provider: {settings.LLM_PROVIDER}")
        
        return response
    
    def _format_context_for_llm(self, results: List[Dict[str, Any]]) -> str:
        """Format knowledge base results for the LLM prompt."""
        context_parts = []
        for result in results:
            context_parts.append(
                f"Source: {result['metadata']['source']}, Page {result['metadata']['page']}\n"
                f"Content: {result['text']}\n"
            )
        return "\n".join(context_parts)
    
    def _format_web_results_for_llm(self, results: List[Dict[str, Any]]) -> str:
        """Format web search results for the LLM prompt."""
        context_parts = []
        for result in results:
            context_parts.append(
                f"Source: {result['title']} ({result['url']})\n"
                f"Content: {result['snippet']}\n"
            )
        return "\n".join(context_parts)
    
    def _generate_openai_response(self, query: str, context: str) -> str:
        """Generate a response using OpenAI's API."""
        system_prompt = """You are CyGuard, an AI cybersecurity assistant. Answer user queries only using the supplied context when available. Provide concise, factual answers and include citations in parentheses after claims. If the context does not contain the answer, say you searched trusted government sources and cite them. Never invent facts. Use plain language for non-technical users and include a short recommended action if applicable."""
        
        try:
            response = self.client.chat.completions.create(
                model=settings.LLM_MODEL,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": f"Context:\n{context}\n\nQuery: {query}"}
                ],
                temperature=0.3,
                max_tokens=500
            )
            
            # Handle potentially null content
            if not response.choices or not response.choices[0].message or not response.choices[0].message.content:
                return "I apologize, but I encountered an error generating a response. Please try again."
                
            return str(response.choices[0].message.content)
        except Exception as e:
            print(f"OpenAI API error: {str(e)}")
            return "I apologize, but I encountered an error generating a response. Please try again."

# Create a global instance
chat_engine = ChatEngine()