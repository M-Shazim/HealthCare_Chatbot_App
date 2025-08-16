// lib/providers/interaction_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/interaction_service.dart';
import '../models/interaction_model.dart';

final interactionProvider = FutureProvider<List<Interaction>>((ref) async {
  final service = InteractionService();
  return service.fetchInteractions();
});