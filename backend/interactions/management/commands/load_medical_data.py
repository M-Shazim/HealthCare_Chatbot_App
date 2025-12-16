"""
Django management command to load medical documents into RAG vector database
"""

from django.core.management.base import BaseCommand, CommandError
from interactions.rag_service import get_rag_service
from interactions.document_loader import DocumentLoader
import os


class Command(BaseCommand):
    help = 'Load medical documents into the RAG vector database'

    def add_arguments(self, parser):
        parser.add_argument(
            'path',
            type=str,
            help='Path to directory containing medical documents or path to a single file'
        )
        parser.add_argument(
            '--format',
            type=str,
            default='auto',
            choices=['auto', 'txt', 'pdf', 'json'],
            help='Format of the documents (default: auto-detect)'
        )
        parser.add_argument(
            '--clear',
            action='store_true',
            help='Clear existing documents before loading new ones'
        )
        parser.add_argument(
            '--chunk-size',
            type=int,
            default=500,
            help='Maximum characters per chunk (default: 500)'
        )
        parser.add_argument(
            '--chunk-overlap',
            type=int,
            default=50,
            help='Number of characters to overlap between chunks (default: 50)'
        )

    def handle(self, *args, **options):
        path = options['path']
        format_type = options['format']
        clear = options['clear']
        chunk_size = options['chunk_size']
        chunk_overlap = options['chunk_overlap']

        # Get RAG service
        rag_service = get_rag_service()
        
        if not rag_service.enabled:
            raise CommandError('RAG is not enabled. Please set RAG_ENABLED=True in settings.')

        # Clear existing documents if requested
        if clear:
            self.stdout.write(self.style.WARNING('Clearing existing documents...'))
            if rag_service.clear_collection():
                self.stdout.write(self.style.SUCCESS('✓ Collection cleared'))
            else:
                raise CommandError('Failed to clear collection')

        # Initialize document loader
        loader = DocumentLoader(chunk_size=chunk_size, chunk_overlap=chunk_overlap)

        # Check if path exists
        if not os.path.exists(path):
            raise CommandError(f'Path does not exist: {path}')

        documents = []
        metadatas = []

        # Load documents based on path type
        if os.path.isfile(path):
            self.stdout.write(f'Loading file: {path}')
            
            # Determine format
            if format_type == 'auto':
                ext = os.path.splitext(path)[1].lower()
                if ext == '.json':
                    format_type = 'json'
                elif ext == '.pdf':
                    format_type = 'pdf'
                else:
                    format_type = 'txt'
            
            # Load based on format
            if format_type == 'json':
                documents, metadatas = loader.load_json_data(path)
            elif format_type == 'pdf':
                content = loader.load_pdf_file(path)
                chunks = loader.chunk_text(content)
                documents = chunks
                metadatas = [{'source': path, 'chunk_index': i} for i in range(len(chunks))]
            else:
                content = loader.load_text_file(path)
                chunks = loader.chunk_text(content)
                documents = chunks
                metadatas = [{'source': path, 'chunk_index': i} for i in range(len(chunks))]
                
        elif os.path.isdir(path):
            self.stdout.write(f'Loading directory: {path}')
            
            # Determine extensions to load
            if format_type == 'auto':
                extensions = ['.txt', '.pdf', '.json']
            elif format_type == 'json':
                extensions = ['.json']
            elif format_type == 'pdf':
                extensions = ['.pdf']
            else:
                extensions = ['.txt']
            
            # Load directory
            if '.json' in extensions:
                # Handle JSON files separately
                from pathlib import Path
                for json_file in Path(path).rglob('*.json'):
                    self.stdout.write(f'  Loading JSON: {json_file}')
                    docs, metas = loader.load_json_data(str(json_file))
                    documents.extend(docs)
                    metadatas.extend(metas)
                
                # Remove .json from extensions for directory loading
                extensions = [ext for ext in extensions if ext != '.json']
            
            if extensions:
                docs, metas = loader.load_directory(path, extensions)
                documents.extend(docs)
                metadatas.extend(metas)
        else:
            raise CommandError(f'Invalid path: {path}')

        # Add documents to RAG
        if documents:
            self.stdout.write(f'\nAdding {len(documents)} document chunks to vector database...')
            
            if rag_service.add_documents(documents, metadatas):
                self.stdout.write(self.style.SUCCESS(f'✓ Successfully added {len(documents)} documents'))
                
                # Show stats
                stats = rag_service.get_collection_stats()
                self.stdout.write('\nCollection Statistics:')
                self.stdout.write(f'  Total documents: {stats.get("document_count", 0)}')
                self.stdout.write(f'  Collection name: {stats.get("collection_name", "N/A")}')
                self.stdout.write(f'  Embedding model: {stats.get("embedding_model", "N/A")}')
            else:
                raise CommandError('Failed to add documents to vector database')
        else:
            self.stdout.write(self.style.WARNING('No documents found to load'))
