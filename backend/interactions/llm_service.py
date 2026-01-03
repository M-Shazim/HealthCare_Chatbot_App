"""
LLM Service Abstraction Layer

This module provides an abstraction layer for different LLM providers,
allowing the application to switch between Gemini and custom LLMs seamlessly.
"""

from abc import ABC, abstractmethod
from typing import List, Dict, Optional, Any
import logging
import requests
import google.generativeai as genai
from google.generativeai.types import Tool, FunctionDeclaration
from google.api_core.exceptions import GoogleAPIError, NotFound, InvalidArgument
from django.conf import settings

logger = logging.getLogger(__name__)


class BaseLLMService(ABC):
    """Abstract base class for LLM services"""
    
    @abstractmethod
    def generate_response(
        self, 
        message: str, 
        history: Optional[List[Dict[str, Any]]] = None,
        use_tools: bool = True
    ) -> Dict[str, Any]:
        """
        Generate a response from the LLM
        
        Args:
            message: User's input message
            history: Conversation history in format [{'role': 'user'/'model', 'parts': [{'text': '...'}]}]
            use_tools: Whether to use function calling/tools
            
        Returns:
            Dict containing response data with keys:
            - 'text': The response text
            - 'diagnosis': Optional diagnosis
            - 'specialty': Optional specialty
            - 'medication': Optional medication
            - 'conclusion': Optional conclusion
        """
        pass
    
    @abstractmethod
    def get_provider_name(self) -> str:
        """Return the name of the LLM provider"""
        pass


class GeminiLLMService(BaseLLMService):
    """Gemini LLM Service Implementation"""
    
    def __init__(self):
        """Initialize Gemini service"""
        genai.configure(api_key=settings.GEMINI_API_KEY)
        
        # Define the health summary tool
        self.provide_health_summary_tool = Tool(
            function_declarations=[
                FunctionDeclaration(
                    name='provide_health_summary',
                    description='Provides a summary of the health issue, including a potential diagnosis, specialty, and medication.',
                    parameters={
                        "type": "object",
                        "properties": {
                            "ai_diagnosis": {
                                "type": "string",
                                "description": "A preliminary diagnosis based on the symptoms provided by the user. Do not provide a definitive diagnosis, use phrases like 'potential diagnosis' or 'possible condition'."
                            },
                            "ai_specialty": {
                                "type": "string",
                                "description": "The medical specialty that deals with this condition (e.g., 'Dermatology', 'Cardiology')."
                            },
                            "ai_medication": {
                                "type": "string",
                                "description": "Common over-the-counter or prescription medications for this condition. State that this is not medical advice and a professional should be consulted."
                            },
                            "ai_conclusion_text": {
                                "type": "string",
                                "description": "A concluding sentence or paragraph summarizing the advice. E.g., 'Based on the symptoms described, it is possible you have a certain condition. A doctor should be consulted for a definitive diagnosis.'"
                            }
                        },
                        "required": ["ai_diagnosis", "ai_specialty", "ai_medication", "ai_conclusion_text"]
                    },
                )
            ]
        )
        
        # Initialize model with tools
        try:
            self.model_with_tools = genai.GenerativeModel(
                'gemini-2.5-flash',
                tools=[self.provide_health_summary_tool]
            )
            self.model_without_tools = genai.GenerativeModel('gemini-2.5-flash')
            logger.info("Gemini models initialized successfully")
        except Exception as e:
            logger.critical(f"Failed to initialize Gemini models: {e}")
            self.model_with_tools = None
            self.model_without_tools = None
    
    def generate_response(
        self, 
        message: str, 
        history: Optional[List[Dict[str, Any]]] = None,
        use_tools: bool = True
    ) -> Dict[str, Any]:
        """Generate response using Gemini"""
        if use_tools and not self.model_with_tools:
            raise Exception("Gemini model with tools not initialized")
        if not use_tools and not self.model_without_tools:
            raise Exception("Gemini model without tools not initialized")
        
        try:
            # Select appropriate model
            model = self.model_with_tools if use_tools else self.model_without_tools
            
            # Start chat session with history
            chat_session = model.start_chat(history=history or [])
            gemini_response = chat_session.send_message(message)
            
            result = {
                'text': '',
                'diagnosis': None,
                'specialty': None,
                'medication': None,
                'conclusion': None,
            }
            
            if gemini_response.candidates:
                candidate = gemini_response.candidates[0]
                
                # Check for tool call
                if use_tools and candidate.content.parts and candidate.content.parts[0].function_call:
                    tool_call = candidate.content.parts[0].function_call
                    if tool_call.name == 'provide_health_summary':
                        args = tool_call.args
                        result['diagnosis'] = args.get('ai_diagnosis')
                        result['specialty'] = args.get('ai_specialty')
                        result['medication'] = args.get('ai_medication')
                        result['conclusion'] = args.get('ai_conclusion_text')
                        result['text'] = result['conclusion']
                
                # If no tool call, use text response
                elif candidate.content.parts and candidate.content.parts[0].text:
                    result['text'] = candidate.content.parts[0].text
                else:
                    result['text'] = gemini_response.text
            
            return result
            
        except (NotFound, InvalidArgument) as e:
            logger.warning(f"Gemini API Error (Invalid Model/Argument): {e}")
            raise Exception("The Gemini model name is invalid or not available.")
        except GoogleAPIError as e:
            logger.error(f"Gemini API Error: {e}", exc_info=True)
            raise Exception("An error occurred while communicating with Gemini.")
        except Exception as e:
            logger.error(f"Unexpected error in Gemini service: {e}", exc_info=True)
            raise
    
    def get_provider_name(self) -> str:
        return "gemini"


class CustomLLMService(BaseLLMService):
    """Custom LLM Service Implementation (for OpenBioLLM via ngrok)"""
    
    def __init__(self):
        """Initialize Custom LLM service"""
        self.endpoint = getattr(settings, 'CUSTOM_LLM_ENDPOINT', None)
        self.timeout = getattr(settings, 'CUSTOM_LLM_TIMEOUT', 30)
        
        if not self.endpoint:
            logger.warning("CUSTOM_LLM_ENDPOINT not configured in settings")
    
    def _extract_medications(self, text: str) -> Optional[str]:
        """Extract medication information from text using regex patterns"""
        import re
        
        medications = []
        
        # Common medication names
        med_names = [
            'Ibuprofen', 'Advil', 'Motrin',
            'Acetaminophen', 'Tylenol', 'Paracetamol',
            'Aspirin',
            'Diphenhydramine', 'Benadryl',
            'Loratadine', 'Claritin',
            'Omeprazole', 'Prilosec',
            'Docusate', 'Colace',
            'Loperamide', 'Imodium',
            'Dextromethorphan',
            'Guaifenesin',
            'Naproxen', 'Aleve'
        ]
        
        # Pattern 1: "MedicationName XXmg dosing instructions"
        for med_name in med_names:
            pattern = rf'{med_name}\s+(\d+(?:-\d+)?)\s*mg[^.]*(?:every|twice|once|three times)[^.]*'
            matches = re.finditer(pattern, text, re.IGNORECASE)
            for match in matches:
                medications.append(match.group(0).strip())
        
        # Pattern 2: "take XXmg" or "XXmg every"
        dosage_pattern = r'(?:take|use)\s+(\d+(?:-\d+)?)\s*mg\s+(?:of\s+)?(\w+)[^.]*'
        matches = re.finditer(dosage_pattern, text, re.IGNORECASE)
        for match in matches:
            medications.append(match.group(0).strip())
        
        # Pattern 3: Generic "XXmg every Y hours"
        generic_pattern = r'\d+(?:-\d+)?\s*mg\s+(?:every|twice|once|three times)[^.]*'
        matches = re.finditer(generic_pattern, text, re.IGNORECASE)
        for match in matches:
            med_text = match.group(0).strip()
            # Only add if not already captured
            if not any(med_text in existing for existing in medications):
                medications.append(med_text)
        
        # Remove duplicates while preserving order
        seen = set()
        unique_meds = []
        for med in medications:
            if med.lower() not in seen:
                seen.add(med.lower())
                unique_meds.append(med)
        
        return '. '.join(unique_meds) if unique_meds else None
    
    def _extract_diagnosis(self, text: str) -> Optional[str]:
        """Extract diagnosis hints from text"""
        import re
        
        # Patterns for diagnosis hints
        patterns = [
            r'(?:possible|may indicate|likely|could be|appears to be|suggests?)\s+([^.]+)',
            r'(?:diagnosis|condition):\s*([^.]+)',
            r'(?:you may (?:be experiencing|have))\s+([^.]+)',
        ]
        
        for pattern in patterns:
            match = re.search(pattern, text, re.IGNORECASE)
            if match:
                diagnosis = match.group(1).strip()
                # Clean up and limit length
                if len(diagnosis) > 150:
                    diagnosis = diagnosis[:150] + '...'
                return diagnosis
        
        return None
    
    def _detect_specialty(self, text: str) -> Optional[str]:
        """Detect medical specialty from text"""
        specialties = [
            'Cardiology', 'Dermatology', 'Neurology', 'Orthopedics',
            'Pediatrics', 'Psychiatry', 'Gastroenterology', 'Pulmonology',
            'Endocrinology', 'Rheumatology', 'Urology', 'Ophthalmology',
            'Otolaryngology', 'ENT', 'Emergency Medicine', 'Family Medicine',
            'Internal Medicine', 'General Medicine', 'Oncology'
        ]
        
        text_lower = text.lower()
        for specialty in specialties:
            if specialty.lower() in text_lower:
                return specialty
        
        # Keyword-based detection
        if any(word in text_lower for word in ['heart', 'cardiac', 'chest pain']):
            return 'Cardiology'
        elif any(word in text_lower for word in ['skin', 'rash', 'acne']):
            return 'Dermatology'
        elif any(word in text_lower for word in ['headache', 'migraine', 'seizure']):
            return 'Neurology'
        elif any(word in text_lower for word in ['bone', 'joint', 'fracture', 'sprain']):
            return 'Orthopedics'
        elif any(word in text_lower for word in ['stomach', 'digestive', 'constipation', 'diarrhea']):
            return 'Gastroenterology'
        
        return None
    
    def generate_response(
        self, 
        message: str, 
        history: Optional[List[Dict[str, Any]]] = None,
        use_tools: bool = True,
        context: Optional[str] = None
    ) -> Dict[str, Any]:
        """Generate response using Custom LLM"""
        if not self.endpoint:
            raise Exception("Custom LLM endpoint not configured")
        
        try:
            # Convert history to messages format
            messages = []
            
            # Note: System prompt is not added here as it's handled by Colab
            # The Colab endpoint builds its own system prompt with RAG context
            
            # Add history
            if history:
                for item in history:
                    role = "assistant" if item['role'] == 'model' else item['role']
                    content = item['parts'][0]['text'] if item.get('parts') else ''
                    messages.append({
                        "role": role,
                        "content": content
                    })
            
            # Add current message
            messages.append({
                "role": "user",
                "content": message
            })
            
            # Make API call to custom LLM
            # Assuming OpenAI-compatible API format
            payload = {
                "messages": messages,
                "max_tokens": 500,
                "temperature": 0.7,
            }
            
            response = requests.post(
                f"{self.endpoint}/v1/chat/completions",
                json=payload,
                timeout=self.timeout,
                headers={"Content-Type": "application/json"}
            )
            
            response.raise_for_status()
            data = response.json()
            
            # Extract response text
            response_text = data['choices'][0]['message']['content']
            
            result = {
                'text': response_text,
                'diagnosis': None,
                'specialty': None,
                'medication': None,
                'conclusion': response_text,
            }
            
            # Parse plain text response to extract structured information
            try:
                import re
                
                # Extract medications using regex patterns
                medications = self._extract_medications(response_text)
                if medications:
                    result['medication'] = medications
                    logger.info(f"Extracted medications: {medications}")
                
                # Extract diagnosis hints
                diagnosis = self._extract_diagnosis(response_text)
                if diagnosis:
                    result['diagnosis'] = diagnosis
                    logger.info(f"Extracted diagnosis: {diagnosis}")
                
                # Detect medical specialty
                specialty = self._detect_specialty(response_text)
                if specialty:
                    result['specialty'] = specialty
                else:
                    result['specialty'] = 'General Medicine'
                
                logger.info("Successfully parsed medical information from text")
                
            except Exception as parse_error:
                # If parsing fails, just use plain text
                logger.warning(f"Text parsing failed, using plain text: {parse_error}")
                result['text'] = response_text
                result['conclusion'] = response_text
            
            return result
            
        except requests.exceptions.RequestException as e:
            logger.error(f"Custom LLM API Error: {e}", exc_info=True)
            raise Exception(f"Failed to communicate with custom LLM: {str(e)}")
        except Exception as e:
            logger.error(f"Unexpected error in Custom LLM service: {e}", exc_info=True)
            raise
    
    def get_provider_name(self) -> str:
        return "custom"


class LLMServiceFactory:
    """Factory class to create appropriate LLM service instances"""
    
    _instances = {}
    
    @classmethod
    def get_service(cls, provider: Optional[str] = None) -> BaseLLMService:
        """
        Get LLM service instance
        
        Args:
            provider: LLM provider name ('gemini' or 'custom'). 
                     If None, uses settings.LLM_PROVIDER
        
        Returns:
            BaseLLMService instance
        """
        if provider is None:
            provider = getattr(settings, 'LLM_PROVIDER', 'gemini').lower()
        
        # Return cached instance if available
        if provider in cls._instances:
            return cls._instances[provider]
        
        # Create new instance
        if provider == 'gemini':
            service = GeminiLLMService()
        elif provider == 'custom':
            service = CustomLLMService()
        else:
            logger.error(f"Unknown LLM provider: {provider}")
            raise ValueError(f"Unknown LLM provider: {provider}. Use 'gemini' or 'custom'.")
        
        # Cache instance
        cls._instances[provider] = service
        logger.info(f"Created {provider} LLM service instance")
        
        return service
    
    @classmethod
    def clear_cache(cls):
        """Clear cached service instances"""
        cls._instances = {}
