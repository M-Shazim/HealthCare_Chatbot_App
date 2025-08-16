from django.db import models
from users.models import CustomUser

class Reminder(models.Model):
    # Foreign key to link each reminder to a specific user
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='reminders')
    
    # Medication details
    medication_name = models.CharField(max_length=255)
    dosage = models.CharField(max_length=100, blank=True, null=True)
    
    # Reminder schedule
    reminder_time = models.TimeField()
    frequency = models.CharField(max_length=50, default='Daily')
    is_active = models.BooleanField(default=True)
    
    # Optional field for notes
    notes = models.TextField(blank=True, null=True)
    
    # Timestamp for when the reminder was created
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.username}'s reminder for {self.medication_name}"