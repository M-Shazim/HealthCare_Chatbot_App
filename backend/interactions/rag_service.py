"""
RAG (Retrieval-Augmented Generation) Service

This module provides RAG functionality using ChromaDB for vector storage
and sentence-transformers for embeddings.
"""

import logging
import os
from typing import List, Dict, Optional
from django.conf import settings

logger = logging.getLogger(__name__)

# Lazy imports to avoid errors if packages not installed
try:
    import chromadb
    from chromadb.config import Settings as ChromaSettings
    from sentence_transformers import SentenceTransformer
    CHROMADB_AVAILABLE = True
except ImportError:
    CHROMADB_AVAILABLE = False
    logger.warning("ChromaDB or sentence-transformers not installed. RAG functionality will be disabled.")


class RAGService:
    """Service for Retrieval-Augmented Generation using ChromaDB"""
    
    def __init__(self):
        """Initialize RAG service"""
        self.enabled = getattr(settings, 'RAG_ENABLED', False)
        
        if not self.enabled:
            logger.info("RAG is disabled in settings")
            return
        
        if not CHROMADB_AVAILABLE:
            logger.error("RAG is enabled but required packages are not installed")
            self.enabled = False
            return
        
        # Get configuration
        self.vector_db_path = getattr(settings, 'VECTOR_DB_PATH', 
                                     os.path.join(settings.BASE_DIR, 'vector_db'))
        self.embedding_model_name = getattr(settings, 'EMBEDDING_MODEL', 
                                           'all-MiniLM-L6-v2')
        self.collection_name = getattr(settings, 'RAG_COLLECTION_NAME', 
                                      'medical_knowledge')
        self.top_k = getattr(settings, 'RAG_TOP_K', 3)
        
        try:
            # Initialize embedding model
            logger.info(f"Loading embedding model: {self.embedding_model_name}")
            self.embedding_model = SentenceTransformer(self.embedding_model_name)
            
            # Initialize ChromaDB client
            logger.info(f"Initializing ChromaDB at: {self.vector_db_path}")
            self.client = chromadb.PersistentClient(
                path=self.vector_db_path,
                settings=ChromaSettings(
                    anonymized_telemetry=False,
                    allow_reset=True
                )
            )
            
            # Get or create collection
            self.collection = self.client.get_or_create_collection(
                name=self.collection_name,
                metadata={"description": "Medical knowledge base for RAG"}
            )
            
            logger.info(f"RAG service initialized successfully. Collection has {self.collection.count()} documents")
            
        except Exception as e:
            logger.error(f"Failed to initialize RAG service: {e}", exc_info=True)
            self.enabled = False
    
    def add_documents(
        self, 
        documents: List[str], 
        metadatas: Optional[List[Dict]] = None,
        ids: Optional[List[str]] = None
    ) -> bool:
        """
        Add documents to the vector database
        
        Args:
            documents: List of text documents to add
            metadatas: Optional list of metadata dicts for each document
            ids: Optional list of unique IDs for each document
        
        Returns:
            True if successful, False otherwise
        """
        if not self.enabled:
            logger.warning("RAG is not enabled")
            return False
        
        try:
            # Generate IDs if not provided
            if ids is None:
                import uuid
                ids = [str(uuid.uuid4()) for _ in documents]
            
            # Generate embeddings
            embeddings = self.embedding_model.encode(documents).tolist()
            
            # Add to collection
            self.collection.add(
                documents=documents,
                embeddings=embeddings,
                metadatas=metadatas,
                ids=ids
            )
            
            logger.info(f"Added {len(documents)} documents to RAG collection")
            return True
            
        except Exception as e:
            logger.error(f"Error adding documents to RAG: {e}", exc_info=True)
            return False
    
    def retrieve_context(self, query: str, top_k: Optional[int] = None) -> str:
        """
        Retrieve relevant context for a query
        
        Args:
            query: User's query text
            top_k: Number of top results to return (uses self.top_k if not specified)
        
        Returns:
            Formatted context string combining retrieved documents
        """
        if not self.enabled:
            return ""
        
        try:
            # Use default top_k if not specified
            if top_k is None:
                top_k = self.top_k
            
            # Check if collection is empty
            if self.collection.count() == 0:
                logger.warning("RAG collection is empty")
                return ""
            
            # Generate query embedding
            query_embedding = self.embedding_model.encode([query])[0].tolist()
            
            # Query collection
            results = self.collection.query(
                query_embeddings=[query_embedding],
                n_results=top_k
            )
            
            # Format context
            if not results['documents'] or not results['documents'][0]:
                logger.info("No relevant documents found for query")
                return ""
            
            context_parts = []
            for i, doc in enumerate(results['documents'][0]):
                context_parts.append(f"[{i+1}] {doc}")
            
            context = "\n\n".join(context_parts)
            logger.info(f"Retrieved {len(context_parts)} relevant documents for query")
            
            return context
            
        except Exception as e:
            logger.error(f"Error retrieving context from RAG: {e}", exc_info=True)
            return ""
    
    def get_collection_stats(self) -> Dict:
        """Get statistics about the RAG collection"""
        if not self.enabled:
            return {"enabled": False}
        
        try:
            return {
                "enabled": True,
                "collection_name": self.collection_name,
                "document_count": self.collection.count(),
                "embedding_model": self.embedding_model_name,
                "vector_db_path": self.vector_db_path
            }
        except Exception as e:
            logger.error(f"Error getting collection stats: {e}", exc_info=True)
            return {"enabled": True, "error": str(e)}
    
    def clear_collection(self) -> bool:
        """Clear all documents from the collection"""
        if not self.enabled:
            logger.warning("RAG is not enabled")
            return False
        
        try:
            # Delete and recreate collection
            self.client.delete_collection(name=self.collection_name)
            self.collection = self.client.create_collection(
                name=self.collection_name,
                metadata={"description": "Medical knowledge base for RAG"}
            )
            logger.info("RAG collection cleared")
            return True
        except Exception as e:
            logger.error(f"Error clearing collection: {e}", exc_info=True)
            return False


# Global RAG service instance
_rag_service_instance = None

def get_rag_service() -> RAGService:
    """Get or create global RAG service instance"""
    global _rag_service_instance
    if _rag_service_instance is None:
        _rag_service_instance = RAGService()
    return _rag_service_instance
