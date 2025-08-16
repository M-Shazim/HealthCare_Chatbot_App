import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/interaction_model.dart';
import 'token_service.dart';

class InteractionService {
  final TokenService _tokenService = TokenService();

  Future<List<Interaction>> fetchInteractions() async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      throw Exception('Authentication token not available');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.interactionHistory),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Interaction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load interactions');
    }
  }
}