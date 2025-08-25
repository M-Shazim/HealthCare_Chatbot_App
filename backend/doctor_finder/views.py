# doctor_finder/views.py
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from .serializers import DoctorSerializer
import requests
import os

# 1. Add your Scrapingdog API Key here
SCRAPINGDOG_API_KEY = "REMOVED_SCRAPINGDOG_KEY"

class DoctorSearchView(APIView):
    # ✅ Add this line to ensure the user is authenticated
    permission_classes = [IsAuthenticated]

    def get(self, request, *args, **kwargs):
        specialty = request.query_params.get('specialty', None)
        
        # ✅ Get the user's location from the authenticated user object
        user_location = request.user.location
        # ✅ Check if location is set
        if not specialty:
            return Response(
                {"error": "Specialty parameter is required."},
                status=status.HTTP_400_BAD_REQUEST
            )

        if not user_location:
            return Response(
                {"error": "Please set your location in your profile before searching."},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # ✅ 2. Construct the search query for the Scrapingdog API
        search_query = f"{specialty} doctors near {user_location}"
        
        # Scrape Google Maps results
        scrapingdog_url = "https://api.scrapingdog.com/google_maps"
        
        params = {
            'api_key': SCRAPINGDOG_API_KEY,
            'query': search_query,
        }
        
        try:
            response = requests.get(scrapingdog_url, params=params)
            response.raise_for_status()
            data = response.json()
            
            # 3. Process and format the results
            doctors = []
            for result in data.get('search_results', []):
                gps_coords = result.get('gps_coordinates', {})
                doctor_data = {
                    'name': result.get('title'),
                    'address': result.get('address'),
                    'rating': result.get('rating'),
                    'reviews': result.get('reviews'),
                    'phone_number': result.get('phone'),
                    'website': result.get('website'),
                    'open_state': result.get('open_state'),
                    'hours': result.get('hours'),
                    'type': result.get('type'),
                    'latitude': gps_coords.get('latitude'),
                    'longitude': gps_coords.get('longitude'),
                    'map_url': result.get('google_maps_url'),
                }
                doctors.append(doctor_data)
            
            # ✅ The serializer will handle the validation and formatting
            serializer = DoctorSerializer(doctors, many=True)
            return Response(serializer.data, status=status.HTTP_200_OK)
            
        except requests.exceptions.RequestException as e:
            return Response(
                {"error": f"Failed to retrieve data from Scrapingdog API: {e}"},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )