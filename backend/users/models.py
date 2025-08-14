from django.db import models
from django.contrib.auth.models import User, AbstractUser
# Create your models here.


class CustomUser(AbstractUser):
    bio = models.TextField(max_length=500, blank=True)
    age = models.IntegerField(null=True, blank=True)
    gender = models.CharField(max_length=10, choices=[('Male', 'Male'), ('Female', 'Female'), ('Other', 'Other')], blank=True)
    
    
    def __str__(self):
        return self.username