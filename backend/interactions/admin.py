# interactions/admin.py
from django.contrib import admin
from .models import Interaction, ConversationState, Chat

admin.site.register(Interaction)
admin.site.register(ConversationState)
admin.site.register(Chat)