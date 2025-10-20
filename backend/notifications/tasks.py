# notifications/tasks.py
from celery import shared_task
from django.utils import timezone
from .utils import send_push_notification
from .models import CustomNotification
from users.models import CustomUser
from reminders.models import Reminder # ✅ Import the new Reminder model

@shared_task
def send_scheduled_notification_task(notification_id):
    """
    Celery task to send a push notification for a scheduled reminder.
    """
    try:
        notification = CustomNotification.objects.get(pk=notification_id)
        if notification.target_user:
            if notification.target_user.fcm_token:
                send_push_notification(notification.target_user.fcm_token, notification.title, notification.body)
        else:
            all_users_tokens = [
                user.fcm_token for user in CustomUser.objects.all() if user.fcm_token
            ]
            if all_users_tokens:
                send_push_notification(all_users_tokens, notification.title, notification.body)
        
        # Optional: Log the action or mark the notification as sent
        print(f"Notification task completed for ID: {notification_id}")
    
    except CustomNotification.DoesNotExist:
        print(f"Notification with ID {notification_id} not found.")


# ✅ New task for scheduled reminders
@shared_task
def send_reminder_notification_task(reminder_id):
    print(f"[DEBUG] Received reminder_id: {reminder_id}")
    try:
        reminder = Reminder.objects.get(pk=reminder_id)
        
        # Build the title and body from the reminder data
        title = f"Reminder: {reminder.medication_name}"
        body = f"It's time for your medication! Dosage: {reminder.dosage}"
        
        # Send the notification to the user who created the reminder
        if reminder.user.fcm_token:
            send_push_notification(reminder.user.fcm_token, title, body)
        
        print(f"Reminder notification sent for ID: {reminder_id}")
    
    except Reminder.DoesNotExist:
        print(f"Reminder with ID {reminder_id} not found.")