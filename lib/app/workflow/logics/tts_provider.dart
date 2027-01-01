import 'package:clue_byok/services/tts_model.dart';
import 'package:clue_byok/services/tts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService(const FlutterSecureStorage());
});

final ttsSpeakingProvider = StateProvider<bool>((ref) => false);

final ttsNotifierProvider =
    AsyncNotifierProvider<TtsNotifier, TtsSettings>(TtsNotifier.new);

class TtsNotifier extends AsyncNotifier<TtsSettings> {
  late TtsService _service;

  @override
  Future<TtsSettings> build() async {
    _service = ref.read(ttsServiceProvider);

    _service.onStart = () {
      ref.read(ttsSpeakingProvider.notifier).state = true;
    };
    _service.onComplete = () {
      ref.read(ttsSpeakingProvider.notifier).state = false;
    };
    _service.onCancel = () {
      ref.read(ttsSpeakingProvider.notifier).state = false;
    };
    _service.onError = (_) {
      ref.read(ttsSpeakingProvider.notifier).state = false;
    };

    final settings = await _service.loadSettings();
    await _service.applySettings(settings);
    return settings;
  }


  Future<void> updateSettings(TtsSettings settings) async {
    state = AsyncData(settings);
    await _service.saveSettings(settings);
    await _service.applySettings(settings);
  }
  Future<void> restoreDefaults() async {
    await _service.restoreDefaults();
  }
  Future<void> setLanguage(String language) async {
    final current = state.value ?? const TtsSettings();
    await updateSettings(current.copyWith(language: language));
  }

  Future<void> setSpeechRate(double rate) async {
    final current = state.value ?? const TtsSettings();
    await updateSettings(current.copyWith(speechRate: rate));
  }

  Future<void> setPitch(double pitch) async {
    final current = state.value ?? const TtsSettings();
    await updateSettings(current.copyWith(pitch: pitch));
  }

  Future<void> setVolume(double volume) async {
    final current = state.value ?? const TtsSettings();
    await updateSettings(current.copyWith(volume: volume));
  }

  Future<void> speak(String text) async {
    final settings = state.value ?? await future;
    try {
      await _service.speak(text, settings);
    } finally {
      ref.read(ttsSpeakingProvider.notifier).state = false;
    }
  }

  Future<void> stop() async {
    await _service.stop();
  }
 

  Future<void> pause() async {
    await _service.pause();
  }

  Future<List<dynamic>> getLanguages() => _service.getLanguages();

  Future<List<dynamic>> getVoices() => _service.getVoices();
}