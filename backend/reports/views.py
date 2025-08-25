# In your app's views.py file
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.http import FileResponse
from django.utils import timezone
import datetime
import io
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
        except ValueError:
            return Response({"error": "Invalid date format. Use ISO 8601."}, status=status.HTTP_400_BAD_REQUEST)

        # 3. Generate the PDF
        # Use the current user's ID
        user_id = request.user.id
        pdf_content = generate_health_report(user_id, start_date, end_date, report_type)

        # 4. Return the PDF as a file response
        response = FileResponse(
            io.BytesIO(pdf_content), 
            as_attachment=True,
            filename=f"health_report_{patient_name}.pdf",
            content_type='application/pdf'
        )
        return response