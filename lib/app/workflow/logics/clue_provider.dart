import 'package:clue_byok/app/workflow/logics/clue_api_service.dart';
import 'package:clue_byok/app/workflow/logics/clue_model.dart';
import 'package:clue_byok/app/workflow/logics/clue_service.dart';
import 'package:clue_byok/app/workflow/logics/gemini_service.dart';
import 'package:clue_byok/auth/logic/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final clueProvider = Provider(
  (ref) => ClueService(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
  ),
);

final getHistoryProvider = FutureProvider(
  (ref) => ref.watch(clueProvider).getAllClues(),
);
final getClueProvider = FutureProvider.family<ClueModel?, String>(
  (ref, id) => ref.watch(clueProvider).getClue(id),
);

// apis

final flutterSecureStorageProvider = Provider((_) => FlutterSecureStorage());

final clueApiServiceProvider = Provider(
  (ref) =>
      ClueApiService(secureStorage: ref.watch(flutterSecureStorageProvider)),
);
final getClueApi = FutureProvider(
  (ref) => ref.watch(clueApiServiceProvider).getGeminiApiKey(),
);
final getGeminiModel = FutureProvider(
  (ref) => ref.watch(clueApiServiceProvider).getGeminiModel(),
);

final geminiServiceProvider = Provider((ref) => GeminiService());

final clueModelProvider = FutureProvider<ClueGeminiModel>(
  (ref) => ref.watch(clueApiServiceProvider).getGeminiModel(),
);
