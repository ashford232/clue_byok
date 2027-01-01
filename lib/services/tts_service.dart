import 'dart:convert';

import 'package:clue_byok/services/tts_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService(this._storage) {
    _init();
  }

  final FlutterTts _tts = FlutterTts();
  final FlutterSecureStorage _storage;

  static const _settingsKey = 'tts_settings';

  void Function()? onStart;
  void Function()? onComplete;
  void Function()? onCancel;
  void Function(String message)? onError;

  Future<void> _init() async {
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSharedInstance(true);

    _tts.setStartHandler(() => onStart?.call());
    _tts.setCompletionHandler(() => onComplete?.call());
    _tts.setCancelHandler(() => onCancel?.call());
    _tts.setErrorHandler((msg) => onError?.call(msg.toString()));
  }

  Future<TtsSettings> loadSettings() async {
    final data = await _storage.read(key: _settingsKey);
    if (data == null) return const TtsSettings();

    try {
      return TtsSettings.fromJson(jsonDecode(data) as Map<String, dynamic>);
    } catch (_) {
      return const TtsSettings();
    }
  }

  Future<void> saveSettings(TtsSettings settings) async {
    await _storage.write(
      key: _settingsKey,
      value: jsonEncode(settings.toJson()),
    );
  }

  Future<void> applySettings(TtsSettings settings) async {
    if (settings.language.isNotEmpty) {
      await _tts.setLanguage(settings.language);
    }
    await _tts.setSpeechRate(settings.speechRate.clamp(0.0, 1.0));
    await _tts.setPitch(settings.pitch.clamp(0.5, 2.0));
    await _tts.setVolume(settings.volume.clamp(0.0, 1.0));
  }

  Future<void> speak(String markdownText, TtsSettings settings) async {
    final cleaned = _markdownToSpeakableText(markdownText);
    if (cleaned.isEmpty) return;

    await _tts.stop();
    await applySettings(settings);
    await _tts.speak(cleaned);
  }

  Future<void> stop() async {
    await _tts.stop();
    onCancel?.call();
  }

  Future<void> pause() async {
    await _tts.pause();
  }

Future<void> clearSettings() async {
    await _storage.delete(key: _settingsKey);
  }

  Future<TtsSettings> restoreDefaults({bool stopPlayback = true}) async {
    const defaults = TtsSettings();

    if (stopPlayback) {
      await stop();
    }

    await clearSettings(); // or: await saveSettings(defaults);
    await applySettings(defaults);
    return defaults;
  }

  Future<List<dynamic>> getLanguages() async => await _tts.getLanguages ?? [];

  Future<List<dynamic>> getVoices() async => await _tts.getVoices ?? [];

  String _markdownToSpeakableText(String input) {
    return input
        .replaceAll(RegExp(r'```[\s\S]*?```'), ' ')
        .replaceAll(RegExp(r'`([^`]+)`'), r'$1')
        .replaceAll(RegExp(r'!\[[^\]]*\]\([^\)]*\)'), ' ')
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]*\)'), r'$1')
        .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
        .replaceAll(RegExp(r'[*_~>#-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
