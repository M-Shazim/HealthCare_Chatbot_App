from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from users.views import CustomUserCreate, CustomUserRetrieveUpdateDestroy

urlpatterns = [
    path('register/', CustomUserCreate.as_view(), name='register'),
    path("all-users/", CustomUserCreate.as_view(), name="custom-user-create"),
    path('user/<int:pk>/', CustomUserRetrieveUpdateDestroy.as_view(), name='user-detail'),
    path('login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
]
