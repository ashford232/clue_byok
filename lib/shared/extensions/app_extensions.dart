import 'package:clue_byok/notifiers/app_theme_notifiers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension ToTextColor on Color {
  /// Returns the most readable text color: black or white.
  Color get onColor {
    return computeLuminance() > 0.179
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }
}

extension AppThemeExtension on WidgetRef {
  ThemeData get theme => watch(appThemeProvider);

  AppThemeNotifiers get themeNotifier => watch(appThemeProvider.notifier);
}

extension StringCapitalization on String {
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension AppNavigation on BuildContext {
  Future<T?> push<T>(Widget page) {
    return Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
  }

  Future<T?> replace<T>(Widget page) {
    return Navigator.of(this)
        .pushReplacement<T, dynamic>(MaterialPageRoute(builder: (_) => page));
  }

  Future<T?> pushAndClear<T>(Widget page) {
    return Navigator.of(this).pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (_) => page),
      (_) => false,
    );
  }

  void back<T>([T? result]) {
    Navigator.of(this).pop<T>(result);
  }

  bool get canPop => Navigator.of(this).canPop();
}


// 

