import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/reminder_model.dart';
import 'token_service.dart';

class ReminderService {
  final TokenService _tokenService = TokenService();

  Future<List<Reminder>> fetchReminders() async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.reminderUrl),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Reminder.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load reminders');
    }
  }

  // ✅ New method to create a reminder
  Future<Reminder> createReminder(Reminder reminder) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.reminderUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(reminder.toJson()),
    );

    if (response.statusCode == 201) {
      return Reminder.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create reminder');
    }
  }

  // ✅ New method to update a reminder
  Future<void> updateReminder(int id, Reminder reminder) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.put(
      Uri.parse(ApiConfig.reminderDetailUrl(id)),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(reminder.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update reminder');
    }
  }

  // ✅ New method to delete a reminder
  Future<void> deleteReminder(int id) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.delete(
      Uri.parse(ApiConfig.reminderDetailUrl(id)),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (response.statusCode != 204) { // 204 No Content is the standard for successful deletion
      throw Exception('Failed to delete reminder');
    }
  }
}