from rest_framework import serializers
from .models import Interaction, Chat

class ChatSerializer(serializers.ModelSerializer):
    """Serializer for Chat model"""
    interaction_count = serializers.SerializerMethodField()
    
    class Meta:
        model = Chat
        fields = ['id', 'title', 'created_at', 'updated_at', 'llm_provider', 'interaction_count']
        read_only_fields = ['created_at', 'updated_at']
    
    def get_interaction_count(self, obj):
        """Get the number of interactions in this chat"""
        return obj.interactions.count()

class InteractionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Interaction
        fields = '__all__'
