from typing import List, Dict, Any, Optional
import requests
from bs4 import BeautifulSoup
from urllib.parse import urlparse
from config import settings

class WebFallback:
    def __init__(self):
        self.trusted_domains = settings.GOV_SEARCH_PROVIDERS
        self.serp_api_key = settings.SERPAPI_KEY
    
    def is_trusted_domain(self, url: str) -> bool:
        """Check if URL belongs to trusted government domains."""
        domain = urlparse(url).netloc.lower()
        return any(trusted in domain for trusted in self.trusted_domains)
    
    def search_gov_portals(self, query: str) -> List[Dict[str, Any]]:
        """Search government portals for relevant information."""
        if self.serp_api_key:
            return self._search_with_serpapi(query)
        return self._custom_gov_search(query)
    
    def _search_with_serpapi(self, query: str) -> List[Dict[str, Any]]:
        """Search using SerpAPI with domain restrictions."""
        site_query = " OR ".join(f"site:{domain}" for domain in self.trusted_domains)
        full_query = f"{query} ({site_query})"
        
        params = {
            "engine": "google",
            "q": full_query,
            "api_key": self.serp_api_key,
            "num": settings.MAX_WEB_RESULTS
        }
        
        try:
            response = requests.get("https://serpapi.com/search", params=params)
            response.raise_for_status()
            data = response.json()
            
            results = []
            for result in data.get("organic_results", []):
                if self.is_trusted_domain(result["link"]):
                    results.append({
                        "title": result["title"],
                        "url": result["link"],
                        "snippet": result.get("snippet", ""),
                        "type": "web"
                    })
            return results
        except Exception as e:
            print(f"SerpAPI search error: {str(e)}")
            return []
    
    def _custom_gov_search(self, query: str) -> List[Dict[str, Any]]:
        """Custom implementation using direct web requests to government sites."""
        results = []
        
        for domain in self.trusted_domains:
            try:
                # Example: Direct search on CISA's website
                if "cisa.gov" in domain:
                    cisa_results = self._search_cisa(query)
                    results.extend(cisa_results)
                
                # Add more government site-specific search implementations here
                
            except Exception as e:
                print(f"Error searching {domain}: {str(e)}")
                continue
        
        return results[:settings.MAX_WEB_RESULTS]
    
    def _search_cisa(self, query: str) -> List[Dict[str, Any]]:
        """Search CISA's website directly."""
        url = f"https://www.cisa.gov/search?k={query}"
        try:
            response = requests.get(url)
            response.raise_for_status()
            soup = BeautifulSoup(response.text, 'html.parser')
            
            results = []
            for result in soup.find_all("div", class_="search-result"):
                title = result.find("h3").get_text(strip=True)
                link = result.find("a")["href"]
                snippet = result.find("p").get_text(strip=True)
                
                results.append({
                    "title": title,
                    "url": link if link.startswith("http") else f"https://www.cisa.gov{link}",
                    "snippet": snippet,
                    "type": "web"
                })
            
            return results
        except Exception as e:
            print(f"CISA search error: {str(e)}")
            return []

web_fallback = WebFallback()