import io
import datetime
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak
from reportlab.lib.units import inch
from reportlab.lib import colors

# Django models
from interactions.models import Interaction
from reminders.models import Reminder
from notifications.models import CustomNotification
from users.models import CustomUser


def generate_health_report(user_id, start_date, end_date, report_type):
    """
    Generates a PDF health report for a user based on a date range and report type.
    """
    buffer = io.BytesIO()
    doc = SimpleDocTemplate(
        buffer,
        pagesize=letter,
        rightMargin=40,
        leftMargin=40,
        topMargin=60,
        bottomMargin=40
    )

    elements = []
    styles = getSampleStyleSheet()

    # Custom styles
    title_style = styles['Title']
    heading2_style = styles['Heading2']
    heading3_style = styles['Heading3']
    body_style = styles['Normal']

    subtitle_style = ParagraphStyle(
        'subtitle',
        parent=styles['Normal'],
        fontSize=11,
        leading=14,
        spaceAfter=6,
    )

    bold_body = ParagraphStyle(
        'bold_body',
        parent=styles['Normal'],
        fontSize=10,
        leading=14,
        textColor=colors.black,
        spaceAfter=6
    )

    # Fetch user
    try:
        user = CustomUser.objects.get(id=user_id)
        patient_name = user.username
    except CustomUser.DoesNotExist:
        patient_name = "Unknown Patient"

    # Title
    title = f"Health Report for {patient_name}"
    elements.append(Paragraph(title, title_style))
    elements.append(Spacer(1, 0.25 * inch))

    # Date range
    period = f"Period: {start_date.strftime('%Y-%m-%d')} to {end_date.strftime('%Y-%m-%d')}"
    elements.append(Paragraph(period, subtitle_style))
    elements.append(Spacer(1, 0.15 * inch))

    # Fetch data
    interactions = Interaction.objects.filter(
        user_id=user_id,
        timestamp__range=[start_date, end_date]
    ).order_by('timestamp')

    reminders = Reminder.objects.filter(
        user_id=user_id,
        created_at__range=[start_date, end_date]
    ).order_by('created_at')

    notifications = CustomNotification.objects.filter(
        target_user_id=user_id,
        sent_at__range=[start_date, end_date]
    ).order_by('sent_at')

    print(f"Querying interactions for user {user_id} between {start_date} and {end_date}")
    print(f"Found {interactions.count()} interactions")

    # Add report content
    if report_type == 'Summary':
        elements.append(Paragraph("📊 Summary of Health Data", heading2_style))
        elements.append(Spacer(1, 0.15 * inch))

        summary_data = [
            ["Data Type", "Count"],
            ["AI Interactions", str(interactions.count())],
            ["Reminders Set", str(reminders.count())],
            ["Notifications Received", str(notifications.count())],
        ]

        table = Table(summary_data, colWidths=[3 * inch, 3 * inch])
        table.setStyle(TableStyle([
            ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
            ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
            ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
            ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
            ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
            ('GRID', (0, 0), (-1, -1), 1, colors.black),
            ('BACKGROUND', (0, 1), (-1, -1), colors.beige)
        ]))
        elements.append(table)

    elif report_type == 'Full History':
        elements.append(Paragraph("📜 Full Health History", heading2_style))
        elements.append(Spacer(1, 0.15 * inch))

        # --- AI Interactions ---
        elements.append(Paragraph("🤖 AI Interactions", heading3_style))
        elements.append(Spacer(1, 0.05 * inch))

        if interactions.exists():
            for i, interaction in enumerate(interactions, start=1):
                elements.append(Paragraph(f"<b>{i}. Date:</b> {interaction.timestamp.strftime('%Y-%m-%d %H:%M')}", body_style))
                elements.append(Paragraph(f"<b>Symptom Input:</b> {interaction.symptom_input}", body_style))
                
                # Show structured fields if available, otherwise show ai_response
                if interaction.ai_diagnosis or interaction.ai_specialty or interaction.ai_medication:
                    # Structured output available (from Gemini or OpenBioLLM with JSON)
                    if interaction.ai_diagnosis:
                        elements.append(Paragraph(f"<b>Diagnosis:</b> {interaction.ai_diagnosis}", body_style))
                    if interaction.ai_specialty:
                        elements.append(Paragraph(f"<b>Specialty:</b> {interaction.ai_specialty}", body_style))
                    if interaction.ai_medication:
                        elements.append(Paragraph(f"<b>Medication:</b> {interaction.ai_medication}", body_style))
                    if interaction.ai_conclusion:
                        elements.append(Paragraph(f"<b>Conclusion:</b> {interaction.ai_conclusion}", body_style))
                else:
                    # Fallback to ai_response if no structured data
                    elements.append(Paragraph(f"<b>AI Response:</b> {interaction.ai_response}", body_style))
                elements.append(Spacer(1, 0.15 * inch))

            elements.append(PageBreak())
        else:
            elements.append(Paragraph("No AI interactions found for this period.", body_style))

        # --- Reminders ---
        elements.append(Paragraph("⏰ Reminders", heading3_style))
        elements.append(Spacer(1, 0.1 * inch))

        if reminders.exists():
            reminder_data = [['Date', 'Title', 'Notes']]
            for reminder in reminders:
                reminder_data.append([
                    reminder.created_at.strftime('%Y-%m-%d'),
                    reminder.title or '-',
                    reminder.notes or '-'
                ])
            table = Table(reminder_data, colWidths=[1.5 * inch, 2.5 * inch, 2.5 * inch])
            table.setStyle(TableStyle([
                ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
                ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
                ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
                ('BACKGROUND', (0, 1), (-1, -1), colors.beige),
                ('GRID', (0, 0), (-1, -1), 1, colors.black)
            ]))
            elements.append(table)
        else:
            elements.append(Paragraph("No reminders found for this period.", body_style))

    elif report_type == 'Prescriptions Only':
        elements.append(Paragraph("💊 Prescription History", heading2_style))
        elements.append(Spacer(1, 0.1 * inch))

        prescription_interactions = interactions.filter(
            ai_response__icontains="prescription"
        )

        if prescription_interactions.exists():
            for interaction in prescription_interactions:
                elements.append(Paragraph(f"<b>{interaction.timestamp.strftime('%Y-%m-%d')}:</b>", body_style))
                
                # Show medication field if available, otherwise search in ai_response
                if interaction.ai_medication:
                    elements.append(Paragraph(f"<b>Medication:</b> {interaction.ai_medication}", body_style))
                    if interaction.ai_diagnosis:
                        elements.append(Paragraph(f"<b>Diagnosis:</b> {interaction.ai_diagnosis}", body_style))
                    if interaction.ai_specialty:
                        elements.append(Paragraph(f"<b>Specialty:</b> {interaction.ai_specialty}", body_style))
                else:
                    # Fallback to ai_response if no structured medication data
                    elements.append(Paragraph(f"<b>Details:</b> {interaction.ai_response}", body_style))
                
                elements.append(Spacer(1, 0.1 * inch))
        else:
            elements.append(Paragraph("No prescriptions found for this period.", body_style))

    # Build PDF
    doc.build(elements)

    pdf_value = buffer.getvalue()
    buffer.close()
    return pdf_value




# # reports/report_generator.py
# import io
# import datetime
# from reportlab.pdfgen import canvas
# from reportlab.lib.pagesizes import letter
# from reportlab.lib.styles import getSampleStyleSheet
# from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle
# from reportlab.lib.units import inch
# from reportlab.lib import colors

# # ℹ️ Import your Django models here
# from interactions.models import Interaction
# from reminders.models import Reminder
# from notifications.models import CustomNotification
# from users.models import CustomUser

# def generate_health_report(user_id, start_date, end_date, report_type):
#     """
#     Generates a PDF health report for a user based on a date range and report type.
#     """
#     buffer = io.BytesIO()
#     doc = SimpleDocTemplate(buffer, pagesize=letter)
    
#     elements = []
#     styles = getSampleStyleSheet()
#     title_style = styles['Title']
#     heading2_style = styles['Heading2']
#     body_style = styles['Normal']

#     # ✅ Fetch the user object to get the name
#     try:
#         user = CustomUser.objects.get(id=user_id)
#         patient_name = user.username
#     except CustomUser.DoesNotExist:
#         patient_name = "Unknown Patient"

#     # Add a title to the report
#     title = f"Health Report for {patient_name}"
#     elements.append(Paragraph(title, title_style))
#     elements.append(Spacer(1, 0.25 * inch))

#     # Add report period
#     period = f"Period: {start_date.strftime('%Y-%m-%d')} to {end_date.strftime('%Y-%m-%d')}"
#     elements.append(Paragraph(period, body_style))
#     elements.append(Spacer(1, 0.1 * inch))

#     # ✅ Query the models based on the date range
#     interactions = Interaction.objects.filter(
#         user_id=user_id, 
#         timestamp__range=[start_date, end_date]
#     ).order_by('timestamp')

#     reminders = Reminder.objects.filter(
#         user_id=user_id, 
#         created_at__range=[start_date, end_date]
#     ).order_by('created_at')

#     notifications = CustomNotification.objects.filter(
#         target_user_id=user_id,
#         sent_at__range=[start_date, end_date] 
#     ).order_by('sent_at')

    
#     print(f"Querying interactions for user {user_id} between {start_date} and {end_date}")
#     print(f"Found {interactions.count()} interactions")

#     # ✅ Based on report_type, add different content
#     if report_type == 'Summary':
#         elements.append(Paragraph("Summary of Health Data", heading2_style))
#         elements.append(Spacer(1, 0.1 * inch))
        
#         # Count and summarize data
#         elements.append(Paragraph(f"- Total AI Interactions: {interactions.count()}", body_style))
#         elements.append(Paragraph(f"- Total Reminders Set: {reminders.count()}", body_style))
#         elements.append(Paragraph(f"- Total Notifications Received: {notifications.count()}", body_style))
    
#     elif report_type == 'Full History':
#         elements.append(Paragraph("Full Health History", heading2_style))
#         elements.append(Spacer(1, 0.1 * inch))

#         # Add Interactions History
#         elements.append(Paragraph("AI Interactions", styles['Heading3']))
#         if interactions.exists():
#             for interaction in interactions:
#                 elements.append(Paragraph(
#                     f"<b>{interaction.timestamp.strftime('%Y-%m-%d %H:%M')}:</b> {interaction.symptom_input}",
#                     body_style
#                 ))
#                 elements.append(Paragraph(
#                     f"<b>Model Response:</b> {interaction.ai_response}",
#                     body_style
#                 ))
#                 elements.append(Spacer(1, 0.1 * inch))
#         else:
#             elements.append(Paragraph("No AI interactions found for this period.", body_style))
#         elements.append(Spacer(1, 0.2 * inch))

#         # Add Reminders History
#         elements.append(Paragraph("Reminders", styles['Heading3']))
#         if reminders.exists():
#             # Create a simple table for reminders
#             reminder_data = [['Date', 'Title', 'Notes']]
#             for reminder in reminders:
#                 reminder_data.append([
#                     reminder.created_at.strftime('%Y-%m-%d'),
#                     reminder.title,
#                     reminder.notes
#                 ])
            
#             table_style = TableStyle([
#                 ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
#                 ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
#                 ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
#                 ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
#                 ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
#                 ('BACKGROUND', (0, 1), (-1, -1), colors.beige),
#                 ('GRID', (0,0), (-1,-1), 1, colors.black)
#             ])
#             table = Table(reminder_data, colWidths=[2*inch, 2*inch, 2*inch])
#             table.setStyle(table_style)
#             elements.append(table)
#         else:
#             elements.append(Paragraph("No reminders found for this period.", body_style))

#     elif report_type == 'Prescriptions Only':
#         elements.append(Paragraph("Prescription History", heading2_style))
#         elements.append(Spacer(1, 0.1 * inch))

#         # You would need a 'prescriptions' model or logic to extract this from interactions.
#         # For now, we'll assume it's part of the interaction history.
#         prescription_interactions = interactions.filter(
#             ai_response__icontains="prescription" # Example filter
#         )
        
#         if prescription_interactions.exists():
#              for interaction in prescription_interactions:
#                 elements.append(Paragraph(
#                     f"<b>{interaction.timestamp.strftime('%Y-%m-%d')}:</b> {interaction.ai_response}",
#                     body_style
#                 ))
#                 elements.append(Spacer(1, 0.1 * inch))
#         else:
#             elements.append(Paragraph("No prescriptions found in your interaction history for this period.", body_style))
    
#     # Build the PDF document
#     doc.build(elements)
    
#     pdf_value = buffer.getvalue()
#     buffer.close()
#     return pdf_value