from rest_framework import serializers
from .models import Reminder

class ReminderSerializer(serializers.ModelSerializer):
    class Meta:
        model = Reminder
        # Use all fields for simplicity, or you can specify them
        fields = '__all__'
        # The user field will be automatically populated from the request
        read_only_fields = ['user']