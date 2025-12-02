import uuid
from pathlib import Path
from typing import List, Dict, Any
import pdfplumber
from langchain.text_splitter import RecursiveCharacterTextSplitter
from vector_store import init_vector_store, upsert_documents
from config import settings
import click

def clean_text(text: str) -> str:
    """Clean extracted text by removing headers, footers, and normalizing whitespace."""
    # Remove common header/footer patterns
    lines = text.split('\n')
    cleaned_lines = []
    
    for line in lines:
        # Skip page numbers, common headers/footers
        if line.strip().isdigit() or 'confidential' in line.lower():
            continue
        cleaned_lines.append(line)
    
    return ' '.join(cleaned_lines).strip()

def extract_text_from_pdf(path: str) -> List[Dict[str, Any]]:
    """Extract text from PDF file with page-level metadata."""
    documents = []
    try:
        with pdfplumber.open(path) as pdf:
            for page_num, page in enumerate(pdf.pages, start=1):
                text = page.extract_text()
                if text:
                    cleaned_text = clean_text(text)
                    if cleaned_text:
                        documents.append({
                            "page": page_num,
                            "text": cleaned_text
                        })
    except Exception as e:
        print(f"Error processing {path}: {str(e)}")
        return []
    
    return documents

def chunk_documents(documents: List[Dict[str, Any]], source: str) -> List[Dict[str, Any]]:
    """Split documents into chunks with metadata."""
    text_splitter = RecursiveCharacterTextSplitter(
        chunk_size=settings.MAX_CHUNK_TOKENS,
        chunk_overlap=settings.CHUNK_OVERLAP,
        length_function=len,
    )
    
    chunks = []
    for doc in documents:
        doc_chunks = text_splitter.split_text(doc["text"])
        for idx, chunk in enumerate(doc_chunks):
            chunks.append({
                "id": str(uuid.uuid4()),
                "text": chunk,
                "metadata": {
                    "source": source,
                    "page": doc["page"],
                    "chunk_index": idx
                }
            })
    
    return chunks

@click.command()
@click.option('--input-dir', type=click.Path(exists=True), required=True, help='Directory containing trusted PDFs')
def ingest_documents(input_dir: str):
    """Process trusted PDFs and store in vector database."""
    click.echo(f"Initializing vector store...")
    vector_store = init_vector_store(settings)
    
    input_path = Path(input_dir)
    pdf_files = list(input_path.glob("**/*.pdf"))
    
    with click.progressbar(pdf_files, label='Processing PDFs') as files:
        for pdf_path in files:
            click.echo(f"\nProcessing {pdf_path.name}")
            
            # Extract text from PDF
            documents = extract_text_from_pdf(str(pdf_path))
            if not documents:
                click.echo(f"No text extracted from {pdf_path.name}")
                continue
            
            # Chunk documents
            chunks = chunk_documents(documents, pdf_path.name)
            click.echo(f"Created {len(chunks)} chunks")
            
            # Store in vector database
            try:
                upsert_documents(vector_store, chunks)
                click.echo(f"Stored chunks in vector database")
            except Exception as e:
                click.echo(f"Error storing chunks: {str(e)}")

if __name__ == "__main__":
    ingest_documents()