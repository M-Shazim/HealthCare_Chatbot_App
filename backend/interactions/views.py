import google.generativeai as genai
from google.generativeai.types import Tool, FunctionDeclaration 
import logging

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import permissions, status, generics

from .models import Interaction
from .serializers import *

from django.conf import settings
# <-- IMPROVEMENT: Import specific exceptions for robust error handling
from google.api_core.exceptions import GoogleAPIError, NotFound, InvalidArgument

# 🔹 Set up a logger for a cleaner output
logger = logging.getLogger(__name__)

# 🔹 Configure the Gemini API key
genai.configure(api_key=settings.GEMINI_API_KEY)

# 🔹 Define the tool at the global scope
provide_health_summary_tool = Tool(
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

# 🔹 Create a GenerativeModel instance once at the module level
# <-- IMPROVEMENT: Use 'gemini-pro-latest' for better reasoning and tool use
# <-- IMPROVEMENT: Initialize model here, not in the view method.
try:
    gemini_model_with_tools = genai.GenerativeModel(
        'gemini-2.5-flash', 
        tools=[provide_health_summary_tool]
    )
except Exception as e:
    logger.critical(f"Failed to initialize GenerativeModel: {e}")
    gemini_model_with_tools = None


class ChatWithAI(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        # <-- IMPROVEMENT: Check if the model failed to initialize on startup
        if not gemini_model_with_tools:
            return Response(
                {"error": "AI service is not configured correctly. Please contact support."},
                status=status.HTTP_503_SERVICE_UNAVAILABLE
            )
            
        try:
            user = request.user
            user_message = request.data.get("message")
            
            if not user_message:
                return Response({"error": "No message provided."}, status=status.HTTP_400_BAD_REQUEST)

            # <-- IMPROVEMENT: Simplified to one efficient query
            # Get the last 10 interactions, ordered oldest to newest
            previous_interactions = Interaction.objects.filter(user=user).order_by('-timestamp')[:10][::-1] 
            
            history = []

            # Add a system prompt indicating this is past conversation
            history.append({
                'role': 'model',
                'parts': [{'text': 'The following are previous interactions between the user and AI. Use them as context.'}]
            })

            for interaction in previous_interactions:
                history.append({'role': 'user', 'parts': [{'text': interaction.symptom_input}]})
                history.append({'role': 'model', 'parts': [{'text': interaction.ai_response}]})

            # <-- IMPROVEMENT: Use the globally defined model
            chat_session = gemini_model_with_tools.start_chat(history=history)
            gemini_response = chat_session.send_message(user_message)

            new_interaction_data = {
                'user': user.id,  # <-- IMPROVEMENT: Pass ID to serializer
                'symptom_input': user_message,
                'ai_response': "", # Initialize to an empty string
                'ai_diagnosis': None,
                'ai_specialty': None,
                'ai_medication': None,
                'ai_conclusion': None,
            }

            if gemini_response.candidates:
                candidate = gemini_response.candidates[0]
                
                # Check for a tool call part.
                if candidate.content.parts and candidate.content.parts[0].function_call:
                    tool_call = candidate.content.parts[0].function_call
                    if tool_call.name == 'provide_health_summary':
                        args = tool_call.args
                        
                        new_interaction_data['ai_diagnosis'] = args.get('ai_diagnosis')
                        new_interaction_data['ai_specialty'] = args.get('ai_specialty')
                        new_interaction_data['ai_medication'] = args.get('ai_medication')
                        new_interaction_data['ai_conclusion'] = args.get('ai_conclusion_text')
                        
                        # Use the conclusion text for the ai_response.
                        new_interaction_data['ai_response'] = new_interaction_data['ai_conclusion']
                
                # If there's no tool call, use the default text.
                elif candidate.content.parts and candidate.content.parts[0].text:
                    new_interaction_data['ai_response'] = candidate.content.parts[0].text
                
                # Fallback to the raw text.
                else:
                    new_interaction_data['ai_response'] = gemini_response.text

            # <-- IMPROVEMENT: Use serializer to validate and save data
            serializer = InteractionSerializer(data=new_interaction_data)
            
            # Use is_valid(raise_exception=True) to automatically return a 400 response if invalid
            serializer.is_valid(raise_exception=True) 
            serializer.save()
            
            return Response(serializer.data, status=status.HTTP_201_CREATED)

        # <-- IMPROVEMENT: More robust and specific error handling
        except (NotFound, InvalidArgument) as e:
            logger.warning(f"Google API Error (Invalid Model/Argument): {e}")
            return Response(
                {"error": "An error occurred with the AI service: The model name is invalid or not available."}, 
                status=status.HTTP_503_SERVICE_UNAVAILABLE
            )
        except GoogleAPIError as e:
            logger.error(f"Google API Error: {e}", exc_info=True)
            return Response(
                {"error": "An error occurred while communicating with the AI service."}, 
                status=status.HTTP_503_SERVICE_UNAVAILABLE
            )
        except Exception as e:
            # Catch all other unexpected errors
            logger.error(f"Unexpected error in ChatWithAI: {e}", exc_info=True)
            return Response(
                {"error": "An unexpected internal error occurred."}, 
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )

# The following views handle the history list and detail retrieval
# They remain unchanged as they are not related to the API call.

class InteractionListView(generics.ListAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Interaction.objects.filter(user=self.request.user).order_by('-timestamp')


class InteractionDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Interaction.objects.filter(user=self.request.user)
    

# ✅ New view to handle chat deletion
class DeleteChatHistory(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request, *args, **kwargs):
        try:
            # Delete all interactions for the current user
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
