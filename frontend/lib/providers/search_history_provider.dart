import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/search_history_service.dart';

// Provider for the SearchHistoryService instance
final searchHistoryServiceProvider = Provider<SearchHistoryService>((ref) {
  return SearchHistoryService();
});

// FutureProvider to fetch and cache the user's search history
final searchHistoryProvider = FutureProvider<List<String>>((ref) async {
  final service = ref.watch(searchHistoryServiceProvider);
  return service.getSearchHistory();
});