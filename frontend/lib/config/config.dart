import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // Base URL from .env
  static final String baseUrl = dotenv.env['API_BASE_URL']!;

  // Endpoint URLs
  static String get login => "$baseUrl/api/users/login/";
  static String get register => "$baseUrl/api/users/register/";
  static String get logout => "$baseUrl/api/users/logout/";
  static String get profile => "$baseUrl/api/users/me/";
  static String get refreshToken => "$baseUrl/api/users/refresh/";
  static String get passwordResetRequest => "$baseUrl/api/users/password-reset-request/";
  static String passwordResetConfirm(String uid, String token) =>
      "$baseUrl/api/users/password-reset-confirm/$uid/$token/";


  // ✅ New Endpoints for Chatbot Interactions
  static String get chat => "$baseUrl/api/interactions/chat/";
  static String get chatList => "$baseUrl/api/interactions/chats/";
  static String chatDetail(int id) => "$baseUrl/api/interactions/chats/$id/";
  static String get interactionHistory => "$baseUrl/api/interactions/history/";
  static String interactionDetail(int id) => "$baseUrl/api/interactions/history/$id/";

  // ✅ New Endpoints for Reminders
  static String get reminderUrl => "$baseUrl/api/reminders/";
  static String reminderDetailUrl(int id) => "$baseUrl/api/reminders/$id/";

  static String get updateFcmToken => "$baseUrl/api/users/update-fcm-token/";


  // ✅ New Endpoint for Doctor Search
  static String get doctorSearch => "$baseUrl/api/doctors/";

  static String searchHistory = "$baseUrl/api/users/search-history/";

  static String reportGeneration = '$baseUrl/api/reports/generate/';

  // ✅ New endpoint for deleting chat history
  static String deleteChatHistory = '$baseUrl/api/interactions/delete-history/';
}
