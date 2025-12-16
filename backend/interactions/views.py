import logging

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import permissions, status, generics

from .models import Interaction, Chat
from .serializers import *
from .llm_service import LLMServiceFactory
from .rag_service import get_rag_service

from django.conf import settings

# 🔹 Set up a logger for a cleaner output
logger = logging.getLogger(__name__)


class ChatWithAI(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        try:
            user = request.user
            user_message = request.data.get("message")
            chat_id = request.data.get("chat_id")  # Optional chat ID
            llm_provider = request.data.get("llm_provider")  # Optional LLM provider override
            
            if not user_message:
                return Response({"error": "No message provided."}, status=status.HTTP_400_BAD_REQUEST)

            # Get or create chat
            if chat_id:
                try:
                    chat = Chat.objects.get(id=chat_id, user=user)
                except Chat.DoesNotExist:
                    return Response({"error": "Chat not found."}, status=status.HTTP_404_NOT_FOUND)
            else:
                # Create a new chat if no chat_id provided
                chat = Chat.objects.create(
                    user=user,
                    title=user_message[:50] + "..." if len(user_message) > 50 else user_message,
                    llm_provider=llm_provider or getattr(settings, 'LLM_PROVIDER', 'gemini')
                )

            # Get previous interactions for this specific chat
            previous_interactions = Interaction.objects.filter(
                user=user, 
                chat=chat
            ).order_by('-timestamp')[:10][::-1]  # Last 10 in chronological order
            
            history = []

            # Add a system prompt indicating this is past conversation
            history.append({
                'role': 'model',
                'parts': [{'text': 'The following are previous interactions between the user and AI. Use them as context.'}]
            })

            for interaction in previous_interactions:
                history.append({'role': 'user', 'parts': [{'text': interaction.symptom_input}]})
                history.append({'role': 'model', 'parts': [{'text': interaction.ai_response}]})

            # Get LLM service
            provider = llm_provider or chat.llm_provider
            llm_service = LLMServiceFactory.get_service(provider)
            
            # Get RAG context if enabled and using custom LLM
            context = None
            if provider == 'custom' and getattr(settings, 'RAG_ENABLED', False):
                rag_service = get_rag_service()
                context = rag_service.retrieve_context(user_message)
                logger.info(f"Retrieved RAG context: {len(context)} characters")
            
            # Generate response
            if provider == 'custom' and context:
                # Custom LLM with RAG context
                response_data = llm_service.generate_response(
                    message=user_message,
                    history=history,
                    use_tools=False,
                    context=context
                )
            else:
                # Standard response
                response_data = llm_service.generate_response(
                    message=user_message,
                    history=history,
                    use_tools=True
                )

            new_interaction_data = {
                'user': user.id,
                'chat': chat.id,
                'symptom_input': user_message,
                'ai_response': response_data.get('text', ''),
                'ai_diagnosis': response_data.get('diagnosis'),
                'ai_specialty': response_data.get('specialty'),
                'ai_medication': response_data.get('medication'),
                'ai_conclusion': response_data.get('conclusion'),
            }

            # Use serializer to validate and save data
            serializer = InteractionSerializer(data=new_interaction_data)
            serializer.is_valid(raise_exception=True)
            serializer.save()
            
            # Update chat's updated_at timestamp
            chat.save()
            
            return Response(serializer.data, status=status.HTTP_201_CREATED)

        except Exception as e:
            # Catch all other unexpected errors
            logger.error(f"Unexpected error in ChatWithAI: {e}", exc_info=True)
            return Response(
                {"error": f"An unexpected error occurred: {str(e)}"}, 
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )

# The following views handle the history list and detail retrieval

class ChatListCreateView(generics.ListCreateAPIView):
    """List all chats for the user or create a new chat"""
    serializer_class = ChatSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Chat.objects.filter(user=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class ChatDetailView(generics.RetrieveUpdateDestroyAPIView):
    """Retrieve, update, or delete a specific chat"""
    serializer_class = ChatSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Chat.objects.filter(user=self.request.user)


class InteractionListView(generics.ListAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        queryset = Interaction.objects.filter(user=self.request.user)
        
        # Filter by chat_id if provided
        chat_id = self.request.query_params.get('chat_id', None)
        if chat_id is not None:
            queryset = queryset.filter(chat_id=chat_id)
        
        return queryset.order_by('-timestamp')


class InteractionDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Interaction.objects.filter(user=self.request.user)
    

# ✅ Updated view to handle chat deletion
class DeleteChatHistory(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request, *args, **kwargs):
        try:
            chat_id = request.query_params.get('chat_id', None)
            
            if chat_id:
                # Delete specific chat
                try:
                    chat = Chat.objects.get(id=chat_id, user=request.user)
                    chat.delete()  # This will cascade delete all interactions
                    return Response(status=status.HTTP_204_NO_CONTENT)
                except Chat.DoesNotExist:
                    return Response({"error": "Chat not found."}, status=status.HTTP_404_NOT_FOUND)
            else:
                # Delete all chats and interactions for the current user
                Chat.objects.filter(user=request.user).delete()
                Interaction.objects.filter(user=request.user).delete()
                return Response(status=status.HTTP_204_NO_CONTENT)
        except Exception as e:
            logger.error(f"Error deleting chat history: {e}")
            return Response({"error": "Failed to delete chat history."}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)









# import json
# import os
# import requests
# import google.generativeai as genai
# from google.generativeai.types import Tool, FunctionDeclaration 
# import logging

# from rest_framework.views import APIView
# from rest_framework.response import Response
# from rest_framework import permissions, status, generics

# from .models import Interaction
# from .serializers import *

# from django.conf import settings
# from google.api_core.exceptions import GoogleAPIError

# # 🔹 Set up a logger for a cleaner output
# logger = logging.getLogger(__name__)

# # 🔹 Configure the Gemini API key using the value from settings.py
# genai.configure(api_key=settings.GEMINI_API_KEY)

# # 🔹 Create a GenerativeModel instance with the correct model name
# gemini_model = genai.GenerativeModel('gemini-2.5-flash')

# provide_health_summary_tool = Tool(
#     function_declarations=[
#         FunctionDeclaration(
#             name='provide_health_summary',
#             description='Provides a summary of the health issue, including a potential diagnosis, specialty, and medication.',
#             parameters={
#                 "type": "object",
#                 "properties": {
#                     "ai_diagnosis": {
#                         "type": "string",
#                         "description": "A preliminary diagnosis based on the symptoms provided by the user. Do not provide a definitive diagnosis, use phrases like 'potential diagnosis' or 'possible condition'."
#                     },
#                     "ai_specialty": {
#                         "type": "string",
#                         "description": "The medical specialty that deals with this condition (e.g., 'Dermatology', 'Cardiology')."
#                     },
#                     "ai_medication": {
#                         "type": "string",
#                         "description": "Common over-the-counter or prescription medications for this condition. State that this is not medical advice and a professional should be consulted."
#                     },
#                     "ai_conclusion_text": {
#                         "type": "string",
#                         "description": "A concluding sentence or paragraph summarizing the advice. E.g., 'Based on the symptoms described, it is possible you have a certain condition. A doctor should be consulted for a definitive diagnosis.'"
#                     }
#                 },
#                 "required": ["ai_diagnosis", "ai_specialty", "ai_medication", "ai_conclusion_text"]
#             },
#         )
#     ]
# )

# class ChatWithAI(APIView):
#     permission_classes = [permissions.IsAuthenticated]

#     def post(self, request):
#         try:
#             user = request.user
#             user_message = request.data.get("message")
            
#             if not user_message:
#                 return Response({"error": "No message provided."}, status=status.HTTP_400_BAD_REQUEST)

#             # Get the user's previous interactions to provide context
#             previous_interactions = Interaction.objects.filter(user=user).order_by('timestamp')
#             previous_interactions = previous_interactions.order_by('-timestamp')[:10][::-1]  # last 10 in chronological order

            
#             history = []

#             # Add a system prompt indicating this is past conversation
#             history.append({
#                 'role': 'model',
#                 'parts': [{'text': 'The following are previous interactions between the user and AI. Use them as context.'}]
#             })

#             for interaction in previous_interactions:
#                 history.append({'role': 'user', 'parts': [{'text': interaction.symptom_input}]})
#                 history.append({'role': 'model', 'parts': [{'text': interaction.ai_response}]})


#             model_with_tools = genai.GenerativeModel('gemini-2.5-flash', tools=[provide_health_summary_tool])
#             chat_session = model_with_tools.start_chat(history=history)
#             gemini_response = chat_session.send_message(user_message)

#             new_interaction_data = {
#                 'user': user,
#                 'symptom_input': user_message,
#                 'ai_response': "", # Initialize to an empty string
#                 'ai_diagnosis': None,
#                 'ai_specialty': None,
#                 'ai_medication': None,
#                 'ai_conclusion': None,
#             }

#             if gemini_response.candidates:
#                 candidate = gemini_response.candidates[0]
                
#                 # Check for a tool call part.
#                 if candidate.content.parts and candidate.content.parts[0].function_call:
#                     tool_call = candidate.content.parts[0].function_call
#                     if tool_call.name == 'provide_health_summary':
#                         args = tool_call.args
                        
#                         new_interaction_data['ai_diagnosis'] = args.get('ai_diagnosis')
#                         new_interaction_data['ai_specialty'] = args.get('ai_specialty')
#                         new_interaction_data['ai_medication'] = args.get('ai_medication')
#                         new_interaction_data['ai_conclusion'] = args.get('ai_conclusion_text')
                        
#                         # Use the conclusion text for the ai_response.
#                         new_interaction_data['ai_response'] = new_interaction_data['ai_conclusion']
                
#                 # If there's no tool call, use the default text.
#                 elif candidate.content.parts and candidate.content.parts[0].text:
#                      new_interaction_data['ai_response'] = candidate.content.parts[0].text
                
#                 # Fallback to the raw text.
#                 else:
#                     new_interaction_data['ai_response'] = gemini_response.text

#             new_interaction = Interaction.objects.create(**new_interaction_data)
#             serializer = InteractionSerializer(new_interaction)
#             return Response(serializer.data, status=status.HTTP_201_CREATED)

#         except Exception as e:
#             import traceback
#             print("\n🔥 ERROR in ChatWithAI:\n", traceback.format_exc())  # <-- add this line
#             error_message = str(e)

#             if "not found" in error_message or "Invalid model name" in error_message:
#                 return Response({"error": "An error occurred with the AI service: The model name is invalid or not available."}, status=status.HTTP_503_SERVICE_UNAVAILABLE)
#             else:
#                 return Response({"error": f"An unexpected error occurred: {e}"}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
# # The following views handle the history list and detail retrieval
# # They remain unchanged as they are not related to the API call.

# class InteractionListView(generics.ListAPIView):
#     serializer_class = InteractionSerializer
#     permission_classes = [permissions.IsAuthenticated]

#     def get_queryset(self):
#         return Interaction.objects.filter(user=self.request.user).order_by('-timestamp')


# class InteractionDetailView(generics.RetrieveUpdateDestroyAPIView):
#     serializer_class = InteractionSerializer
#     permission_classes = [permissions.IsAuthenticated]

#     def get_queryset(self):
#         return Interaction.objects.filter(user=self.request.user)
    

# # ✅ New view to handle chat deletion
# class DeleteChatHistory(APIView):
#     permission_classes = [permissions.IsAuthenticated]

#     def delete(self, request, *args, **kwargs):
#         try:
#             # Delete all interactions for the current user
#             Interaction.objects.filter(user=request.user).delete()
#             return Response(status=status.HTTP_204_NO_CONTENT)
#         except Exception as e:
#             logger.error(f"Error deleting chat history: {e}")
#             return Response({"error": "Failed to delete chat history."}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
