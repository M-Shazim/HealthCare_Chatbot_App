# notifications/signals.py
from django.db.models.signals import post_save
from django.dispatch import receiver
from .models import CustomNotification
from .utils import send_push_notification
from users.models import CustomUser

@receiver(post_save, sender=CustomNotification)
def send_notification_on_save(sender, instance, created, **kwargs):
    if created:
        # Check if the notification is for a specific user or all users
        if instance.target_user:
            if instance.target_user.fcm_token:
                send_push_notification([instance.target_user.fcm_token], instance.title, instance.body)
        else:
            all_users_tokens = [
                user.fcm_token for user in CustomUser.objects.all() if user.fcm_token
            ]
            if all_users_tokens:
                send_push_notification(all_users_tokens, instance.title, instance.body)