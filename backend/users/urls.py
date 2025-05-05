from django.urls import path
from users import views

urlpatterns = [
    path("users/", views.CustomUserCreate.as_view(), name="custom-user-create"),
    path("users/<int:pk>", views.CustomUserRetrieveUpdateDestroy.as_view(), name="custom-user-update"),

]