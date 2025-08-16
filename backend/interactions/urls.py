from django.urls import path
from .views import ChatWithAI, InteractionListView, InteractionDetailView

urlpatterns = [
    path("chat/", ChatWithAI.as_view(), name='chat-with-ai'),
    # ✅ New URL for listing all interactions for the user
    path("history/", InteractionListView.as_view(), name='interaction-history'),
    # ✅ New URL for retrieving, updating, or deleting a single interaction
    path("history/<int:pk>/", InteractionDetailView.as_view(), name='interaction-detail'),
]