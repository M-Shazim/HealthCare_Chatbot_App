from rest_framework import generics
from rest_framework.permissions import IsAuthenticated
from .models import Reminder
from .serializers import ReminderSerializer

# View for listing all reminders and creating a new one
class ReminderListCreateView(generics.ListCreateAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]

    # This ensures a user can only see their own reminders
    def get_queryset(self):
        return Reminder.objects.filter(user=self.request.user).order_by('-created_at')

    # This ensures the reminder is created for the authenticated user
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

# View for retrieving, updating, or deleting a single reminder
class ReminderDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]
    
    # This ensures a user can only modify their own reminders
    def get_queryset(self):
        return Reminder.objects.filter(user=self.request.user)