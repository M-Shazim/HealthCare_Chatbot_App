# notifications/utils.py
import os
import firebase_admin
from firebase_admin import credentials, messaging

# Get the full path to the service account file
current_dir = os.path.dirname(os.path.abspath(__file__))
service_account_path = os.path.join(current_dir, 'serviceAccountKey.json')

# Push notifications are optional: skip Firebase if the key file isn't present
if os.path.exists(service_account_path):
    firebase_admin.initialize_app(credentials.Certificate(service_account_path))

def send_push_notification(tokens, title, body):
    """
    Sends a push notification to one or more FCM tokens.
    `tokens` can be a single string or a list of strings.
    """
    if not tokens or not firebase_admin._apps:
        return

    # Check if a single token was passed and convert to a list
    if isinstance(tokens, str):
        tokens = [tokens]
        
    message = messaging.MulticastMessage(
        notification=messaging.Notification(
            title=title,
            body=body,
        ),
        tokens=tokens,
    )

    # ✅ Use send_each_for_multicast instead of send_multicast
    try:
        response = messaging.send_each_for_multicast(message)
        print(f"Successfully sent {response.success_count} messages.")
        if response.failure_count > 0:
            for error in response.responses:
                if not error.success:
                    print(f"Failed to send to a token: {error.exception}")
    except Exception as e:
        print(f"An error occurred while sending notifications: {e}")