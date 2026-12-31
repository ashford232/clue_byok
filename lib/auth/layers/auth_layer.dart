import 'package:clue_byok/app/home/views/home.dart';
import 'package:clue_byok/auth/logic/auth_extensions.dart';
import 'package:clue_byok/auth/views/auth.dart';
import 'package:clue_byok/auth/views/error_view.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AuthLayer extends ConsumerWidget {
  const AuthLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.authUser.when(
      data: (user) {
        if (user == null) return Auth();

        return Home(user: user);
      },
      error: (err, st) {
        return ErrorView(err: err, st: st);
      },
      loading: () => UI.loader.circular(size: 30),
    );
  }
}
