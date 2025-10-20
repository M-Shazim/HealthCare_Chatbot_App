from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/users/', include('users.urls')), 
    path('api/interactions/', include('interactions.urls')), 
    path('api/reminders/', include('reminders.urls')), # ✅ Add this line
    path('api/doctors/', include('doctor_finder.urls')),
    path('api/reports/', include('reports.urls')),


] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT) 

# ✅ This makes Django serve /media/... files in development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)