import 'package:hive_flutter/hive_flutter.dart';

class PreferencesService {
  static const String _boxName = 'preferences';
  static const String _llmProviderKey = 'llm_provider';
  
  static Box? _box;

  // Initialize Hive box
  static Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  // Get the default LLM provider
  static String getDefaultLLMProvider() {
    return _box?.get(_llmProviderKey, defaultValue: 'gemini') ?? 'gemini';
  }

  // Set the default LLM provider
  static Future<void> setDefaultLLMProvider(String provider) async {
    await _box?.put(_llmProviderKey, provider);
  }
}
