from rest_framework import generics, permissions
from users.models import CustomUser, SearchHistory
from users.serializers import CustomUserSerializer

from rest_framework_simplejwt.views import TokenObtainPairView
from users.serializers import MyTokenObtainPairSerializer

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, permissions
from rest_framework_simplejwt.tokens import RefreshToken, TokenError

from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .serializers import PasswordResetRequestSerializer, PasswordResetConfirmSerializer, FcmTokenSerializer, SearchHistorySerializer

# Register endpoint (open to everyone)
class RegisterUserView(generics.CreateAPIView):
    queryset = CustomUser.objects.all()
    serializer_class = CustomUserSerializer
    permission_classes = [permissions.AllowAny]

# Only admins can see all users
class ListUsersView(generics.ListAPIView):
    queryset = CustomUser.objects.all()
    serializer_class = CustomUserSerializer
    permission_classes = [permissions.AllowAny]

# Logged-in users can view/update their profile
class UserDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = CustomUser.objects.all()
    serializer_class = CustomUserSerializer
    permission_classes = [permissions.IsAuthenticated]
    lookup_field = "pk"


class MyTokenObtainPairView(TokenObtainPairView):
    serializer_class = MyTokenObtainPairSerializer

    def post(self, request, *args, **kwargs):
        # If old refresh token is provided, blacklist it
        old_refresh = request.data.get("old_refresh")
        if old_refresh:
            try:
                token = RefreshToken(old_refresh)
                token.blacklist()
            except Exception:
                # If token is invalid/expired, ignore silently
                pass

        # Continue with normal login token generation
        serializer = self.get_serializer(data=request.data)
        try:
            serializer.is_valid(raise_exception=True)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

        return Response(serializer.validated_data, status=status.HTTP_200_OK)


class MyProfileView(generics.RetrieveUpdateAPIView):
    serializer_class = CustomUserSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        return self.request.user
    


class PasswordResetRequestView(generics.GenericAPIView):
    serializer_class = PasswordResetRequestSerializer
    permission_classes = [permissions.AllowAny]

    def post(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response({"detail": "Password reset link sent to your email."})


class PasswordResetConfirmView(generics.GenericAPIView):
    serializer_class = PasswordResetConfirmSerializer
    permission_classes = [permissions.AllowAny]

    def get(self, request, uidb64, token):
        # Show simple HTML page for testing
        html = f"""
        <html>
        <body>
            <h2>Reset Your Password</h2>
            <form method="post">
                <input type="password" name="new_password" placeholder="New Password" required>
                <button type="submit">Reset Password</button>
            </form>
        </body>
        </html>
        """
        return Response(html, content_type='text/html')

    def post(self, request, uidb64, token):
        serializer = self.get_serializer(
            data=request.data,
            context={"uidb64": uidb64, "token": token}
        )
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response({"detail": "Password has been reset successfully."})



class LogoutView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        try:
            refresh_token = request.data["refresh"]
            token = RefreshToken(refresh_token)
            token.blacklist()
            return Response({"message": "Successfully logged out"}, status=status.HTTP_205_RESET_CONTENT)
        except KeyError:
            return Response({"error": "Refresh token is required"}, status=status.HTTP_400_BAD_REQUEST)
        except TokenError:
            return Response({"error": "Invalid or expired token"}, status=status.HTTP_400_BAD_REQUEST)

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, permissions

class UpdateFcmTokenView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def put(self, request):
        serializer = FcmTokenSerializer(data=request.data)
        if serializer.is_valid():
            fcm_token = serializer.validated_data['fcm_token']
            request.user.fcm_token = fcm_token
            request.user.save()
            return Response({'message': 'FCM token updated successfully'}, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
    


class SearchHistoryView(generics.ListCreateAPIView):
    serializer_class = SearchHistorySerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Return the last 10 searches for the current authenticated user
        return SearchHistory.objects.filter(user=self.request.user).order_by('-timestamp')[:10]

    def perform_create(self, serializer):
        # Before saving, associate the search with the current user
        # This prevents saving duplicate searches for the same user
        specialty = serializer.validated_data['specialty']
        SearchHistory.objects.get_or_create(user=self.request.user, specialty=specialty)