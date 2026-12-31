import 'package:clue_byok/shared/themes/app_colors_scheme.dart';
import 'package:clue_byok/shared/themes/app_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeNotifiers extends Notifier<ThemeData>
    with WidgetsBindingObserver {
  static const _themeModeKey = 'theme_mode';
  static const _primaryColorKey = 'primary_color';

  ThemeMode _themeMode = ThemeMode.system;
  Color _primaryColor = colorMap['blue']!;

  bool _disposed = false;

  ThemeMode get themeMode => _themeMode;
  Color get primaryColor => _primaryColor;

  ThemeData get lightTheme => _generateTheme(Brightness.light);
  ThemeData get darkTheme => _generateTheme(Brightness.dark);

  @override
  ThemeData build() {
    WidgetsBinding.instance.addObserver(this);

    ref.onDispose(() {
      _disposed = true;
      WidgetsBinding.instance.removeObserver(this);
    });

    Future.microtask(_restorePreferences);

    return _generateTheme(_effectiveBrightness);
  }

  Brightness get _effectiveBrightness {
    if (_themeMode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    }

    return _themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light;
  }

  ThemeData _generateTheme(Brightness brightness) {
    final colors = AppColorScheme.generate(
      primary: _primaryColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors.scheme,
      scaffoldBackgroundColor: colors.scaffoldBackground,
      fontFamily: AppFonts.material,
      appBarTheme: AppBarTheme(backgroundColor: colors.appBarBackground),
    );
  }

  void _updateTheme() {
    state = _generateTheme(_effectiveBrightness);
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode == ThemeMode.system) {
      _updateTheme();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    _updateTheme();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> setPrimaryColor(Color color) async {
    _primaryColor = color;
    _updateTheme();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_primaryColorKey, color.toARGB32());
  }

  Future<void> _restorePreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (_disposed) return;

    final savedMode = prefs.getString(_themeModeKey);
    final savedColor = prefs.getInt(_primaryColorKey);

    if (savedMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == savedMode,
        orElse: () => ThemeMode.system,
      );
    }

    if (savedColor != null) {
      _primaryColor = Color(savedColor);
    }

    _updateTheme();
  }
}

final appThemeProvider = NotifierProvider<AppThemeNotifiers, ThemeData>(
  AppThemeNotifiers.new,
);

const Map<String, Color> colorMap = {
  'purple': Color(0xFF6750A4), // 0.113
  'deepPurple': Color(0xFF512DA8), // 0.065
  'indigo': Color(0xFF303F9F), // 0.067
  'blue': Color(0xFF1565C0), // 0.133
  'lightBlue': Color(0xFF0277BD), // 0.169
  'teal': Color(0xFF00796B), // 0.147
  'green': Color(0xFF2E7D32), // 0.155
  'red': Color(0xFFC62828), // 0.137
  'pink': Color(0xFFC2185B), // 0.129
  'rose': Color(0xFFAD1457), // 0.101
  'brown': Color(0xFF795548), // 0.110
  'blueGrey': Color(0xFF455A64), // 0.095
  'slate': Color(0xFF334155), // 0.051
};
