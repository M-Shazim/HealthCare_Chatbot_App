from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
# from users.views import RegisterUserView, ListUsersView, UserDetailView, MyTokenObtainPairView, MyProfileView, *
from users.views import *

urlpatterns = [
    path('login/', MyTokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('register/', RegisterUserView.as_view(), name='register'),

    path('all-users/', ListUsersView.as_view(), name='all-users'),
    path('user/<int:pk>/', UserDetailView.as_view(), name='user-detail'),

    path('me/', MyProfileView.as_view(), name='my-profile'),

    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),

    path('password-reset-request/', PasswordResetRequestView.as_view(), name='password_reset_request'),
    path('password-reset-confirm/<uidb64>/<token>/', PasswordResetConfirmView.as_view(), name='password_reset_confirm'),

    path('logout/', LogoutView.as_view(), name='logout'),

    path('update-fcm-token/', UpdateFcmTokenView.as_view(), name='update-fcm-token'),

    path('search-history/', SearchHistoryView.as_view(), name='search-history'),

]


# from django.urls import path
# from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
# from users.views import CustomUserCreate, CustomUserRetrieveUpdateDestroy

# urlpatterns = [
#     path('register/', CustomUserCreate.as_view(), name='register'),
#     path("all-users/", CustomUserCreate.as_view(), name="custom-user-create"),
#     path('user/<int:pk>/', CustomUserRetrieveUpdateDestroy.as_view(), name='user-detail'),
#     path('login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
#     path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
# ]
