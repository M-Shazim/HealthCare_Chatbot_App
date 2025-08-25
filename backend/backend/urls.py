from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/users/', include('users.urls')), 
    path('api/interactions/', include('interactions.urls')), 
    path('api/reminders/', include('reminders.urls')), # ✅ Add this line
    path('api/doctors/', include('doctor_finder.urls')),
    path('api/reports/', include('reports.urls')),


]
