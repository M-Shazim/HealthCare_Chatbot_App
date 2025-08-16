// lib/providers/user_profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../services/user_profile_service.dart';
import '../services/token_service.dart';
import '../config/config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';

// ✅ Provides the service itself
final userProfileServiceProvider = Provider<UserProfileService>((ref) {
  return UserProfileService();
});

// ✅ FutureProvider for async fetching
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final service = ref.read(userProfileServiceProvider);

  // Check connectivity
  var connectivityResult = await Connectivity().checkConnectivity();
  final hasInternet = connectivityResult != ConnectivityResult.none;

  // If offline → return Hive cached profile
  if (!hasInternet) {
    return await service.getProfile();
  }

  // Otherwise → fetch from API
  String? accessToken = await TokenService().getValidAccessToken();
  if (accessToken == null) {
    return await service.getProfile(); // fallback
  }

  final response = await http.get(
    Uri.parse(ApiConfig.profile),
    headers: {
      'Authorization': 'Bearer $accessToken',
      'Content-Type': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final profile = UserProfile.fromJson(data);

    // Save to Hive for offline usage
    await service.saveProfile(profile);
    return profile;
  }

  // fallback → Hive
  return await service.getProfile();
});
