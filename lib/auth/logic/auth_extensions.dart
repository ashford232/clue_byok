import 'package:clue_byok/app/workflow/logics/clue_api_service.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/auth/logic/auth_providers.dart';
import 'package:clue_byok/auth/logic/auth_service.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension AuthExtension on WidgetRef {
  AuthService get auth => watch(authServiceProvider);
  ClueApiService get api => watch(clueApiServiceProvider);
  AsyncValue<UserModel?> get authUser => watch(authUserProvider);
}
