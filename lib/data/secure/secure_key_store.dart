import 'package:brom_ai/brom_ai.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores BYOK LLM API keys exclusively via [FlutterSecureStorage] (RNF-SEG-001).
class SecureKeyStore {
  SecureKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _keyFor(LlmProviderId provider) =>
      'brom_api_key_${provider.name}';

  Future<void> saveApiKey(LlmProviderId provider, String apiKey) async {
    await _storage.write(key: _keyFor(provider), value: apiKey.trim());
  }

  Future<String?> readApiKey(LlmProviderId provider) async {
    final value = await _storage.read(key: _keyFor(provider));
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  Future<void> deleteApiKey(LlmProviderId provider) async {
    await _storage.delete(key: _keyFor(provider));
  }
}
