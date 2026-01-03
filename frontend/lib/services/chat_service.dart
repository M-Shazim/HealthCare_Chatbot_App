import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/chat_model.dart';
import 'token_service.dart';

class ChatService {
  final TokenService _tokenService = TokenService();

  Future<List<Chat>> fetchChats() async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.chatList),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Chat.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load chats');
    }
  }

  Future<Chat> createChat({String? title, String? llmProvider}) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.chatList),
      headers: <String, String>{
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        if (title != null) 'title': title,
        if (llmProvider != null) 'llm_provider': llmProvider,
      }),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      return Chat.fromJson(responseData);
    } else {
      throw Exception('Failed to create chat. Status code: ${response.statusCode}');
    }
  }

  Future<void> deleteChat(int chatId) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.delete(
      Uri.parse('${ApiConfig.chatList}$chatId/'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete chat. Status code: ${response.statusCode}');
    }
  }

  Future<void> updateChatTitle(int chatId, String title) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.patch(
      Uri.parse('${ApiConfig.chatList}$chatId/'),
      headers: <String, String>{
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{'title': title}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update chat title. Status code: ${response.statusCode}');
    }
  }
}
