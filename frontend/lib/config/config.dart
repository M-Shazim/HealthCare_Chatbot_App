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
}
