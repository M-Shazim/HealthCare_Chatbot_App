from django.db.models.signals import post_delete
from django.dispatch import receiver
from .models import Reminder
from django_celery_beat.models import PeriodicTask

@receiver(post_delete, sender=Reminder)
def delete_periodic_task(sender, instance, **kwargs):
    """
    When a Reminder is deleted, delete its associated Celery periodic task.
    """
    if instance.task:
        try:
            task = PeriodicTask.objects.get(id=instance.task.id)
            task.delete()
        except PeriodicTask.DoesNotExist:
            pass
