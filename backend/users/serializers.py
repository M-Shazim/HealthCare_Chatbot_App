from rest_framework import serializers
from users.models import CustomUser, SearchHistory
from django.contrib.auth.hashers import make_password

from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from django.contrib.auth import authenticate
from django.utils.translation import gettext_lazy as _

from rest_framework import serializers
from django.contrib.auth.tokens import PasswordResetTokenGenerator
from django.utils.http import urlsafe_base64_encode, urlsafe_base64_decode
from django.utils.encoding import force_bytes, force_str
from users.models import CustomUser
from django.core.mail import send_mail
from django.conf import settings

class SearchHistorySerializer(serializers.ModelSerializer):
    class Meta:
        model = SearchHistory
        fields = ['specialty', 'timestamp']
        read_only_fields = ['timestamp']

class CustomUserSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomUser
        fields = [
            'id', 'username', 'email', 'password',
            'first_name', 'last_name',  # Add these
            'bio', 'age', 'gender',
            'phone',  # new
            'location',      # new
        ]
        extra_kwargs = {'password': {'write_only': True}}

    def create(self, validated_data):
        validated_data['password'] = make_password(validated_data['password'])
        return super().create(validated_data)
    

class MyTokenObtainPairSerializer(TokenObtainPairSerializer):
    username_or_email = serializers.CharField()
    password = serializers.CharField(write_only=True)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        # Remove 'username' from fields
        self.fields.pop('username', None)

    def validate(self, attrs):
        username_or_email = attrs.get("username_or_email")
        password = attrs.get("password")

        if not username_or_email or not password:
            raise serializers.ValidationError("Must include 'username or email' and 'password'")

        # Email or username
        if "@" in username_or_email:
            try:
                user_obj = CustomUser.objects.get(email=username_or_email)
                username = user_obj.username
            except CustomUser.DoesNotExist:
                raise serializers.ValidationError("No user with this email found.")
        else:
            username = username_or_email

        # Authenticate
        user = authenticate(username=username, password=password)
        if not user:
            raise serializers.ValidationError("Invalid credentials")

        # Generate tokens using parent method
        refresh = self.get_token(user)

        user_data = CustomUserSerializer(user).data
        user_data.pop('password', None)

        return {
            'refresh': str(refresh),
            'access': str(refresh.access_token),
            'user': user_data,
        }


class PasswordResetRequestSerializer(serializers.Serializer):
    email = serializers.EmailField()

    def validate_email(self, value):
        if not CustomUser.objects.filter(email=value).exists():
            raise serializers.ValidationError("No user with this email found.")
        return value

    def save(self):
        email = self.validated_data['email']
        user = CustomUser.objects.get(email=email)

        token_generator = PasswordResetTokenGenerator()
        uid = urlsafe_base64_encode(force_bytes(user.pk))
        token = token_generator.make_token(user)


        reset_link = f"{settings.FRONTEND_BASE_URL}/api/users/password-reset-confirm/{uid}/{token}/"

        send_mail(
            subject="Password Reset Request",
            message=f"Click the link to reset your password: {reset_link}",
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=[email],
            fail_silently=False,
        )


class PasswordResetConfirmSerializer(serializers.Serializer):
    new_password = serializers.CharField(write_only=True)

    def validate(self, attrs):
        uidb64 = self.context.get('uidb64')
        token = self.context.get('token')

        try:
            uid = force_str(urlsafe_base64_decode(uidb64))
            user = CustomUser.objects.get(pk=uid)
        except (TypeError, ValueError, OverflowError, CustomUser.DoesNotExist):
            raise serializers.ValidationError("Invalid link")

        token_generator = PasswordResetTokenGenerator()
        if not token_generator.check_token(user, token):
            raise serializers.ValidationError("Invalid or expired token")

        attrs['user'] = user
        return attrs

    def save(self):
        user = self.validated_data['user']
        user.set_password(self.validated_data['new_password'])
        user.save()


class FcmTokenSerializer(serializers.Serializer):
    fcm_token = serializers.CharField(max_length=255)
