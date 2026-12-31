import 'package:clue_byok/notifiers/app_theme_notifiers.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class Appearance extends ConsumerStatefulWidget {
  const Appearance({super.key});

  @override
  ConsumerState<Appearance> createState() => _AppearanceState();
}

class _AppearanceState extends ConsumerState<Appearance> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: appBackButton(context: context),
        title: appBarTitle('Appearance'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              appCard(
                Column(
                  children: [
                    appFormRow(
                      onTap: () async {
                        final selected = await UI.overlay.showMenu(
                          title: "Appearance",
                          anchorContext: context,
                          items: ThemeMode.values
                              .map(
                                (tm) => UIPopupMenuItem(
                                  label: _themeModeText(tm),
                                  value: tm,
                                ),
                              )
                              .toList(),
                        );
                        if (selected != null) {
                          await ref.themeNotifier.setThemeMode(selected);
                        }
                      },
                      title: "Appearance",
                      value: _themeModeText(ref.themeNotifier.themeMode),
                    ),
                    Divider(height: 1),
                    appFormRow(
                      onTap: () async {
                        final color = await UI.overlay.showMenu(
                          title: 'Accent Color',
                          items: colorMap.entries
                              .map(
                                (c) => UIPopupMenuItem(
                                  leading: CircleAvatar(
                                    backgroundColor: c.value,
                                    radius: 10,
                                  ),
                                  label: c.key.capitalize,
                                  value: c.value,
                                ),
                              )
                              .toList(),
                        );
                        if (color != null) {
                          await ref.themeNotifier.setPrimaryColor(color);
                        }
                      },
                      title: "Accent Color",
                      value: getColorText(ref.themeNotifier.primaryColor)
                          .capitalize,
                      trailing: CircleAvatar(
                        radius: 10,
                        backgroundColor: ref.themeNotifier.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _themeModeText(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => "System",
    ThemeMode.light => "Light",
    ThemeMode.dark => "Dark",
  };
}

String getColorText(Color color) {
  return colorMap.entries
      .firstWhere(
        (entry) => entry.value == color,
        orElse: () => const MapEntry('', Colors.transparent),
      )
      .key;
}
