# doctor_finder/serializers.py
from rest_framework import serializers

class DoctorSerializer(serializers.Serializer):
    name = serializers.CharField(max_length=255)
    address = serializers.CharField(max_length=255)
    rating = serializers.FloatField(allow_null=True) # ✅ Change this line
    phone_number = serializers.CharField(max_length=20, allow_null=True) # ✅ Change this line
    latitude = serializers.FloatField()
    longitude = serializers.FloatField()
    map_url = serializers.URLField()