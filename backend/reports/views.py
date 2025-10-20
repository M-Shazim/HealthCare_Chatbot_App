# In your app's views.py file
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.utils import timezone
import datetime
import os
import uuid # ✅ New import for creating unique file names
from django.conf import settings
from django.core.files.base import ContentFile # ✅ New import

# ℹ️ Import your report generator function
from .report_generator import generate_health_report

class ReportGenerationView(APIView):
    # This view requires authentication
    # permission_classes = [permissions.IsAuthenticated]

    def post(self, request, *args, **kwargs):
        # 1. Get data from the request
        patient_name = request.data.get('patient_name')
        start_date_str = request.data.get('start_date')
        end_date_str = request.data.get('end_date')
        report_type = request.data.get('report_type')

        # 2. Validate input
        if not all([patient_name, start_date_str, end_date_str, report_type]):
            return Response({"error": "Missing required fields."}, status=status.HTTP_400_BAD_REQUEST)
        
        try:
            start_date = datetime.datetime.fromisoformat(start_date_str)
            end_date = datetime.datetime.fromisoformat(end_date_str)
            # ✅ Extend end_date to include the full final day (23:59:59)
            end_date = end_date + datetime.timedelta(days=1) - datetime.timedelta(seconds=1)
        except ValueError:
            return Response({"error": "Invalid date format. Use ISO 8601."}, status=status.HTTP_400_BAD_REQUEST)

        # 3. Generate the PDF
        user_id = request.user.id
        pdf_content = generate_health_report(user_id, start_date, end_date, report_type)

        # 4. Save the PDF to the media directory
        file_name = f"health_report_{uuid.uuid4()}.pdf" # ✅ Create a unique file name
        file_path = os.path.join(settings.MEDIA_ROOT, 'reports', file_name)
        
        # Ensure the reports directory exists
        os.makedirs(os.path.dirname(file_path), exist_ok=True)
        
        with open(file_path, 'wb') as f:
            f.write(pdf_content)


        # ✅ Get the base URL from the request
        protocol = "https" if request.is_secure() else "http"
        host = request.get_host()
        base_url = f"{protocol}://{host}"
        
        # ✅ Return the full, absolute URL
        download_url = f"{base_url}{settings.MEDIA_URL}reports/{file_name}"

        print(download_url)
        
        return Response({"message": "Report generated successfully.", "url": download_url}, status=status.HTTP_200_OK)