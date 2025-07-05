from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .models import Interaction
from .serializers import InteractionSerializer
from users.models import CustomUser

class ChatWithAI(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        symptom = request.data.get("symptom_input")

        ai_response = f"Recommended medicine for '{symptom}' is Paracetamol."  # Replace with model inference

        interaction = Interaction.objects.create(
            user=request.user,
            symptom_input=symptom,
            ai_response=ai_response
        )
        serializer = InteractionSerializer(interaction)
        return Response(serializer.data)
