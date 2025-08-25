# doctor_finder/urls.py
from django.urls import path
from .views import DoctorSearchView

urlpatterns = [
    path('', DoctorSearchView.as_view(), name='doctor-search'),
]