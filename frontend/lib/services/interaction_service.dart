import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/interaction_model.dart';
import 'token_service.dart';

class InteractionService {
  final TokenService _tokenService = TokenService();

  Future<List<Interaction>> fetchInteractions({int? chatId}) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    // Build URL with optional chat_id parameter
    String url = ApiConfig.interactionHistory;
    if (chatId != null) {
      url += '?chat_id=$chatId';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Interaction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load interactions');
    }
  }

  // 💡 NEW: Method to handle the chatbot conversation
  Future<Interaction> chatWithAI(String message, {int? chatId, String? llmProvider}) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final Map<String, dynamic> requestBody = {'message': message};
    if (chatId != null) {
      requestBody['chat_id'] = chatId;
    }
    if (llmProvider != null) {
      requestBody['llm_provider'] = llmProvider;
    }

    final response = await http.post(
      Uri.parse(ApiConfig.chat),
      headers: <String, String>{
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(requestBody),
    );

    // ✅ Change from 200 OK to 201 Created
    if (response.statusCode == 201) {
      final Map<String, dynamic> responseData = json.decode(response.body);

      // ✅ Return a new Interaction object from the parsed JSON, and set sender to 'ai'
      // The `symptomInput` is now part of the received data.
      return Interaction.fromJson(responseData);
    } else {
      throw Exception('Failed to chat with the AI. Status code: ${response.statusCode}');
    }
  }

  // ✅ New method to delete the entire chat history
  Future<void> deleteChatHistory() async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.delete(
      Uri.parse(ApiConfig.deleteChatHistory),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete chat history. Status code: ${response.statusCode}');
    }
  }





}
