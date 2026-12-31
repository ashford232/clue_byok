import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ClueApiService {
  final FlutterSecureStorage _secureStorage;
  static const _geminiApiKey = 'gemini_api_key';

  new({required this._secureStorage});

  Future<void> setGeminiApiKey(String apiKey) async {
    final key = apiKey.trim();

    if (key.isEmpty) {
      await removeGeminiApiKey();
      return;
    }

    await _secureStorage.write(key: _geminiApiKey, value: key);
  }

  Future<String?> getGeminiApiKey() async {
    return _secureStorage.read(key: _geminiApiKey);
  }

  Future<void> removeGeminiApiKey() async {
    await _secureStorage.delete(key: _geminiApiKey);
  }

  Future<bool> hasGeminiApiKey() async {
    final key = await getGeminiApiKey();
    return key != null && key.isNotEmpty;
  }
}
