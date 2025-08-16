from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import generics, permissions
from .models import Interaction
from .serializers import InteractionSerializer
from users.models import CustomUser

# This view is for creating a new interaction
class ChatWithAI(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        symptom = request.data.get("symptom_input")

        # Replace with your actual AI model inference
        ai_response = f"Recommended medicine for '{symptom}' is Paracetamol."

        interaction = Interaction.objects.create(
            user=request.user,
            symptom_input=symptom,
            ai_response=ai_response
        )
        serializer = InteractionSerializer(interaction)
        return Response(serializer.data, status=201)


# ✅ This new view will handle the history list and detail retrieval
class InteractionListView(generics.ListAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # ✅ Filter the interactions to only show the ones for the current user
        return Interaction.objects.filter(user=self.request.user).order_by('-timestamp')


# ✅ This new view will handle a single interaction's retrieval, update, or deletion
class InteractionDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = InteractionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # ✅ Ensure the user can only access their own interactions
        return Interaction.objects.filter(user=self.request.user)