#users/model.py
from django.db import models
from django.contrib.auth.models import User, AbstractUser
# Create your models here.


class CustomUser(AbstractUser):
    bio = models.TextField(max_length=500, blank=True)
    age = models.IntegerField(null=True, blank=True)
    gender = models.CharField(max_length=10, choices=[('Male', 'Male'), ('Female', 'Female'), ('Other', 'Other')], blank=True)

    phone = models.CharField(max_length=20, blank=True)  # Can hold international formats
    location = models.CharField(max_length=255, blank=True)  

    fcm_token = models.CharField(max_length=255, blank=True, null=True)
    
    def __str__(self):
        return self.username
    
class SearchHistory(models.Model):
    user = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='search_history')
    specialty = models.CharField(max_length=100)
    timestamp = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-timestamp'] # Newest searches first
        verbose_name_plural = 'Search History'

    def __str__(self):
        return f"{self.user.username} searched for {self.specialty}"