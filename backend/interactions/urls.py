from django.urls import path
from .views import (
    ChatWithAI,
    InteractionListView,
    InteractionDetailView,
    DeleteChatHistory,
    ChatListCreateView,
    ChatDetailView
)

urlpatterns = [
    path("chat/", ChatWithAI.as_view(), name='chat-with-ai'),

    # Chat management endpoints
    path("chats/", ChatListCreateView.as_view(), name='chat-list-create'),
    path("chats/<int:pk>/", ChatDetailView.as_view(), name='chat-detail'),

    # Interaction/history endpoints
    path("history/", InteractionListView.as_view(), name='interaction-history'),
    path("history/<int:pk>/", InteractionDetailView.as_view(), name='interaction-detail'),

    # Delete chat history
    path("delete-history/", DeleteChatHistory.as_view(), name='delete-chat-history'),
]