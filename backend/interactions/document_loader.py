"""
Document Loader for RAG System

This module provides utilities to load and process medical documents
for the RAG system.
"""

import os
import logging
from typing import List, Dict, Tuple
from pathlib import Path

logger = logging.getLogger(__name__)

# Lazy imports
try:
    import PyPDF2
    PDF_AVAILABLE = True
except ImportError:
    PDF_AVAILABLE = False
    logger.warning("PyPDF2 not installed. PDF loading will be disabled.")


class DocumentLoader:
    """Utility class for loading and processing documents"""
    
    def __init__(self, chunk_size: int = 500, chunk_overlap: int = 50):
        """
        Initialize document loader
        
        Args:
            chunk_size: Maximum characters per chunk
            chunk_overlap: Number of characters to overlap between chunks
        """
        self.chunk_size = chunk_size
        self.chunk_overlap = chunk_overlap
    
    def load_text_file(self, file_path: str) -> str:
        """Load content from a text file"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                return f.read()
        except Exception as e:
            logger.error(f"Error loading text file {file_path}: {e}")
            return ""
    
    def load_pdf_file(self, file_path: str) -> str:
        """Load content from a PDF file"""
        if not PDF_AVAILABLE:
            logger.error("PyPDF2 not available. Cannot load PDF files.")
            return ""
        
        try:
            text = ""
            with open(file_path, 'rb') as f:
                pdf_reader = PyPDF2.PdfReader(f)
                for page in pdf_reader.pages:
                    text += page.extract_text() + "\n"
            return text
        except Exception as e:
            logger.error(f"Error loading PDF file {file_path}: {e}")
            return ""
    
    def chunk_text(self, text: str) -> List[str]:
        """
        Split text into chunks with overlap
        
        Args:
            text: Text to chunk
        
        Returns:
            List of text chunks
        """
        if not text:
            return []
        
        chunks = []
        start = 0
        text_length = len(text)
        
        while start < text_length:
            end = start + self.chunk_size
            
            # Try to break at sentence boundary
            if end < text_length:
                # Look for sentence ending punctuation
                for punct in ['. ', '.\n', '! ', '!\n', '? ', '?\n']:
                    last_punct = text.rfind(punct, start, end)
                    if last_punct != -1:
                        end = last_punct + 1
                        break
            
            chunk = text[start:end].strip()
            if chunk:
                chunks.append(chunk)
            
            start = end - self.chunk_overlap
        
        return chunks
    
    def load_directory(
        self, 
        directory_path: str,
        extensions: List[str] = ['.txt', '.pdf']
    ) -> Tuple[List[str], List[Dict]]:
        """
        Load all documents from a directory
        
        Args:
            directory_path: Path to directory containing documents
            extensions: List of file extensions to process
        
        Returns:
            Tuple of (documents, metadatas)
        """
        documents = []
        metadatas = []
        
        directory = Path(directory_path)
        if not directory.exists():
            logger.error(f"Directory does not exist: {directory_path}")
            return documents, metadatas
        
        for file_path in directory.rglob('*'):
            if file_path.is_file() and file_path.suffix.lower() in extensions:
                logger.info(f"Loading file: {file_path}")
                
                # Load file content
                if file_path.suffix.lower() == '.pdf':
                    content = self.load_pdf_file(str(file_path))
                else:
                    content = self.load_text_file(str(file_path))
                
                if not content:
                    continue
                
                # Chunk the content
                chunks = self.chunk_text(content)
                
                # Add chunks with metadata
                for i, chunk in enumerate(chunks):
                    documents.append(chunk)
                    metadatas.append({
                        'source': str(file_path),
                        'filename': file_path.name,
                        'chunk_index': i,
                        'total_chunks': len(chunks)
                    })
                
                logger.info(f"Loaded {len(chunks)} chunks from {file_path.name}")
        
        logger.info(f"Total documents loaded: {len(documents)}")
        return documents, metadatas
    
    def load_json_data(self, file_path: str) -> Tuple[List[str], List[Dict]]:
        """
        Load medical data from JSON file
        
        Expected format:
        [
            {
                "title": "Condition name",
                "description": "Description text",
                "symptoms": ["symptom1", "symptom2"],
                "treatment": "Treatment information"
            },
            ...
        ]
        
        Args:
            file_path: Path to JSON file
        
        Returns:
            Tuple of (documents, metadatas)
        """
        import json
        
        documents = []
        metadatas = []
        
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
            
            for item in data:
                # Format as readable text
                text_parts = []
                
                if 'title' in item:
                    text_parts.append(f"Condition: {item['title']}")
                
                if 'description' in item:
                    text_parts.append(f"Description: {item['description']}")
                
                if 'symptoms' in item:
                    symptoms = ', '.join(item['symptoms']) if isinstance(item['symptoms'], list) else item['symptoms']
                    text_parts.append(f"Symptoms: {symptoms}")
                
                if 'treatment' in item:
                    text_parts.append(f"Treatment: {item['treatment']}")
                
                document = '\n'.join(text_parts)
                documents.append(document)
                
                metadata = {
                    'source': file_path,
                    'type': 'medical_condition',
                    'title': item.get('title', 'Unknown')
                }
                metadatas.append(metadata)
            
            logger.info(f"Loaded {len(documents)} medical conditions from JSON")
            return documents, metadatas
            
        except Exception as e:
            logger.error(f"Error loading JSON file {file_path}: {e}")
            return [], []
