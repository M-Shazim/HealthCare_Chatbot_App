from django.db import models
from users.models import CustomUser

class Interaction(models.Model):
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='interactions')
    symptom_input = models.TextField()
    ai_response = models.TextField()
    timestamp = models.DateTimeField(auto_now_add=True)
    
    # 🔹 New fields for the AI's structured output
    ai_diagnosis = models.TextField(blank=True, null=True)
    ai_specialty = models.TextField(blank=True, null=True)
    ai_medication = models.TextField(blank=True, null=True)
    ai_conclusion = models.TextField(null=True, blank=True)


    def __str__(self):
        return f"Interaction by {self.user.username} at {self.timestamp}"

class ConversationState(models.Model):
    user = models.OneToOneField(CustomUser, on_delete=models.CASCADE, related_name='conversation_state')
    state = models.TextField(blank=True, null=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Conversation state for {self.user.username}"
