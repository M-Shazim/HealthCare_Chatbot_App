from django.db import models
from users.models import CustomUser

class Chat(models.Model):
    """Model representing a conversation/chat thread"""
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='chats')
    title = models.CharField(max_length=255, default="New Chat")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    llm_provider = models.CharField(max_length=20, default='gemini')  # 'gemini' or 'custom'
    
    class Meta:
        ordering = ['-updated_at']
    
    def __str__(self):
        return f"{self.user.username} - {self.title}"

class Interaction(models.Model):
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='interactions')
    chat = models.ForeignKey(Chat, on_delete=models.CASCADE, related_name='interactions', null=True, blank=True)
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
