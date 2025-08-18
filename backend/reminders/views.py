# reminders/views.py
from rest_framework import generics
from rest_framework.permissions import IsAuthenticated
from .models import Reminder
from .serializers import ReminderSerializer
from django_celery_beat.models import PeriodicTask, CrontabSchedule, IntervalSchedule
import json

# ✅ Updated helper function to handle intervals
def get_or_create_schedule(frequency, reminder_time, interval_minutes=None):
    if frequency == 'Daily':
        hour, minute, _ = reminder_time.split(':')
        schedule, _ = CrontabSchedule.objects.get_or_create(
            minute=minute,
            hour=hour,
            day_of_week='*',
            day_of_month='*',
            month_of_year='*',
            timezone='Asia/Karachi',
        )
        return schedule
    elif frequency == 'Once':
        # For 'Once', we will use a separate task that runs immediately, 
        # but for scheduling purposes, we could use a single-shot task. 
        # We will handle this by checking if the task is a one-off task.
        return None
    elif frequency == 'Custom' and interval_minutes is not None:
        # ✅ Handle a custom interval
        schedule, _ = IntervalSchedule.objects.get_or_create(
            every=interval_minutes,
            period=IntervalSchedule.MINUTES,
        )
        return schedule
    
    return None

class ReminderListCreateView(generics.ListCreateAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Reminder.objects.filter(user=self.request.user).order_by('-created_at')

    def perform_create(self, serializer):
        reminder = serializer.save(user=self.request.user)
        
        # ✅ Pass the new interval_minutes field
        schedule = get_or_create_schedule(
            reminder.frequency, 
            str(reminder.reminder_time), 
            reminder.interval_minutes
        )
        
        if schedule:
            task = PeriodicTask.objects.create(
                interval=schedule, # ✅ Use 'interval' for IntervalSchedule
                name=f"Reminder for {reminder.medication_name} (ID: {reminder.id})",
                task='notifications.tasks.send_reminder_notification_task',
                args=json.dumps([reminder.id]),
                enabled=True,
            )
            reminder.task = task
            reminder.save()

class ReminderDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Reminder.objects.filter(user=self.request.user)

    def perform_destroy(self, instance):
        if instance.task:
            instance.task.delete()
        instance.delete()