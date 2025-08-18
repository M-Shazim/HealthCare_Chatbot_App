# reminders/models.py
from django.db import models
from users.models import CustomUser
from django_celery_beat.models import PeriodicTask

class Reminder(models.Model):
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='reminders')
    medication_name = models.CharField(max_length=255)
    dosage = models.CharField(max_length=100, blank=True, null=True)
    reminder_time = models.TimeField()
    frequency = models.CharField(max_length=50, default='Daily')
    is_active = models.BooleanField(default=True)
    notes = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    interval_minutes = models.IntegerField(blank=True, null=True)
    
    # ✅ Add this foreign key
    task = models.ForeignKey(
        PeriodicTask, 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True
    )

    def __str__(self):
        return f"{self.user.username}'s reminder for {self.medication_name}"