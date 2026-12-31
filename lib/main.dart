import 'package:clue_byok/auth/layers/auth_layer.dart';
import 'package:clue_byok/firebase_options.dart';
import 'package:clue_byok/notifiers/app_theme_notifiers.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: AndroidDebugProvider(),
  );
  runApp(const ProviderScope(child: Main()));
}

class Main extends ConsumerWidget {
  const Main({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _ = ref.watch(appThemeProvider);
    final notifier = ref.read(appThemeProvider.notifier);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Clue BYOK',
      theme: ref.themeNotifier.lightTheme,
      darkTheme: notifier.darkTheme,
      themeMode: notifier.themeMode,
      debugShowCheckedModeBanner: false,
      home: AuthLayer(),
    );
  }
}
