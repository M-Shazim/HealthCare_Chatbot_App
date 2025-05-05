from django.shortcuts import render
from rest_framework import generics
from users.models import CustomUser
from users.serializers import CustomUserSerializer

# Create your views here.

class CustomUserCreate(generics.ListCreateAPIView):
    queryset = CustomUser.objects.all()
    serializer_class = CustomUserSerializer

class CustomUserRetrieveUpdateDestroy(generics.RetrieveUpdateDestroyAPIView):
    queryset = CustomUser.objects.all()
    serializer_class = CustomUserSerializer   
    lookup_field = "pk"