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
            if reminder.frequency == "Daily":
                task = PeriodicTask.objects.create(
                    crontab=schedule,  # ✅ for daily tasks
                    name=f"Reminder for {reminder.medication_name} (ID: {reminder.id})",
                    task="notifications.tasks.send_reminder_notification_task",
                    args=json.dumps([reminder.id]),
                    enabled=True,
                )
            else:
                task = PeriodicTask.objects.create(
                    interval=schedule,  # ✅ for interval/custom tasks
                    name=f"Reminder for {reminder.medication_name} (ID: {reminder.id})",
                    task="notifications.tasks.send_reminder_notification_task",
                    args=json.dumps([reminder.id]),
                    enabled=True,
                )

            reminder.task = task
            reminder.save()

# ✅ This is the updated view
class ReminderDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Reminder.objects.filter(user=self.request.user)
        
    def perform_update(self, serializer):
        # Save the updated reminder instance first
        updated_reminder = serializer.save()
        
        # Get the associated periodic task
        task = updated_reminder.task
        
        # Check if a task exists and the frequency is not 'Once'
        if task and updated_reminder.frequency != 'Once':
            # Get or create the new schedule based on updated fields
            new_schedule = get_or_create_schedule(
                updated_reminder.frequency,
                str(updated_reminder.reminder_time),
                updated_reminder.interval_minutes
            )
            
            if new_schedule:
                # Update the task's schedule and other fields
                if updated_reminder.frequency == 'Custom':
                    task.crontab = None
                    task.interval = new_schedule
                else: # Daily, Weekly, etc.
                    task.interval = None
                    task.crontab = new_schedule
                
                # Update the task's name and arguments
                task.name = f"Reminder for {updated_reminder.medication_name} (ID: {updated_reminder.id})"
                task.args = json.dumps([updated_reminder.id])
                task.save()
        
        elif task and updated_reminder.frequency == 'Once':
            # If the frequency is updated to 'Once', disable the task
            task.enabled = False
            task.save()