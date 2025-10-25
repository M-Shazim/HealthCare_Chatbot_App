from django.contrib import admin

# Register your models here.
from .models import CustomUser

# Register your model here.
admin.site.register(CustomUser)