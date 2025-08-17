# notifications/models.py
from django.db import models
from users.models import CustomUser

class CustomNotification(models.Model):
    # If this field is left blank, the notification will be sent to all users
    target_user = models.ForeignKey(
        CustomUser, 
        on_delete=models.CASCADE, 
        null=True, 
        blank=True, 
        help_text="Leave blank to send to all users."
    )
    title = models.CharField(max_length=255)
    body = models.TextField()
    sent_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"Notification: {self.title}"