import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import 'token_service.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';


class FirebaseMessagingService {
  final _firebaseMessaging = FirebaseMessaging.instance;
  final _tokenService = TokenService();

  Future<void> initNotifications() async {
    print("initnotification running");
    // Request permission from the user
    NotificationSettings settings = await _firebaseMessaging.requestPermission();

    // Check if user granted permissions
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      print("iOS notification permission denied");
    }

    try {
      // Get the FCM token
      final fcmToken = await _firebaseMessaging.getToken();

      if (fcmToken != null) {
        print('FCM Token: $fcmToken');
        await _sendTokenToServer(fcmToken);
      } else {
        print("FCM token not available yet (iOS APNs may still be registering).");
        // Schedule a retry in a few seconds if needed
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          Future.delayed(Duration(seconds: 5), () => initNotifications());
        }
      }
    } catch (e) {
      print("Error fetching FCM token: $e");
      // Do not block login; just log the error
    }
  }


  Future<void> _sendTokenToServer(String token) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      print('Access token not available. Cannot send FCM token.');
      return;
    }

    try {
      final response = await http.put(
        Uri.parse(ApiConfig.updateFcmToken),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({'fcm_token': token}),
      );

      if (response.statusCode == 200) {
        print('FCM token successfully sent to backend.');
      } else {
        print('Failed to send FCM token. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending FCM token: $e');
    }
  }
}