import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:frontend/services/token_service.dart';
import 'package:frontend/config/config.dart';

class SearchHistoryService {
  final TokenService _tokenService = TokenService();

  Future<void> saveSearch(String specialty) async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) return;

    final url = Uri.parse(ApiConfig.searchHistory);
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'specialty': specialty}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      // The status code will be 201 (Created) for new searches
      // and 200 (OK) for get_or_create if the item already exists.
      print('Failed to save search history: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
  }

  Future<List<String>> getSearchHistory() async {
    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) return [];

    final url = Uri.parse(ApiConfig.searchHistory);
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => item['specialty'] as String).toList();
    } else {
      print('Failed to get search history: ${response.statusCode}');
      print('Response body: ${response.body}');
      return [];
    }
  }
}