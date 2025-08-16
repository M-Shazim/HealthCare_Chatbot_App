from django.urls import path
from .views import ReminderListCreateView, ReminderDetailView

urlpatterns = [
    # URL for getting all reminders or creating a new one
    path('', ReminderListCreateView.as_view(), name='reminder-list-create'),
    
    # URL for a single reminder (get, update, delete)
    path('<int:pk>/', ReminderDetailView.as_view(), name='reminder-detail'),
]