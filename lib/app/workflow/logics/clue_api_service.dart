import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum ClueGeminiModel {
  gemini35FlashLite('gemini-3.5-flash-lite', 'Gemini 3.5 Flash-Lite'),
  gemini38Flash('gemini-3.8-flash', 'Gemini 3.8 Flash'),
  geminiHelium('gemini-helium', 'Gemini Helium'),
  gemini25Flash('gemini-2.5-flash','gemini 2.5 Flash');

  const ClueGeminiModel(this.id, this.label);
  final String id;
  final String label;

  static ClueGeminiModel fromId(String? raw) {
    final normalized = raw?.trim();
    return ClueGeminiModel.values.firstWhere(
      (m) => m.id == normalized,
      orElse: () => ClueGeminiModel.gemini35FlashLite,
    );
  }
}

class ClueApiService {
  ClueApiService({required this._secureStorage});

  final FlutterSecureStorage _secureStorage;

  static const _geminiApiKey = 'gemini_api_key';
  static const _geminiModelKey = 'gemini_model_id';

  Future<void> setGeminiApiKey(String apiKey) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      await removeGeminiApiKey();
      return;
    }
    await _secureStorage.write(key: _geminiApiKey, value: key);
  }

  Future<String?> getGeminiApiKey() => _secureStorage.read(key: _geminiApiKey);

  Future<void> removeGeminiApiKey() => _secureStorage.delete(key: _geminiApiKey);

  Future<bool> hasGeminiApiKey() async {
    final key = await getGeminiApiKey();
    return key != null && key.isNotEmpty;
  }

  Future<void> setGeminiModel(ClueGeminiModel model) async {
    await _secureStorage.write(key: _geminiModelKey, value: model.id);
  }

  Future<ClueGeminiModel> getGeminiModel() async {
    final saved = await _secureStorage.read(key: _geminiModelKey);
    return ClueGeminiModel.fromId(saved);
  }
}

final flutterSecureStorageProvider = Provider((_) => const FlutterSecureStorage());

final clueApiServiceProvider = Provider(
  (ref) => ClueApiService(secureStorage: ref.watch(flutterSecureStorageProvider)),
);

final getClueApi = FutureProvider(
  (ref) => ref.watch(clueApiServiceProvider).getGeminiApiKey(),
);

final clueModelProvider = FutureProvider<ClueGeminiModel>(
  (ref) => ref.watch(clueApiServiceProvider).getGeminiModel(),
);