import 'package:clue_byok/app/settings/views/account.dart';
import 'package:clue_byok/app/settings/views/core/appearance.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

class Settings extends ConsumerWidget {
  final UserModel user;
  const Settings({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: appBackButton(context: context),
        title: appBarTitle('Settings'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              appCard(
                appFormRow(
                  onTap: () {
                    context.push(Account());
                  },
                  leading: buildUserAvatar(user: user, width: 40, height: 40),
                  title: user.name,

                  subtitle: 'Account',
                ),
              ),

              const SizedBox(height: 36),

              appCard(
                Column(
                  children: [
                    appFormRow(
                      leading: Icon(HugeIconsStroke.moon02),

                      onTap: () {
                        context.push(Appearance());
                      },
                      title: "Appearance",
                    ),
                    Divider(height: 1),
                    appFormRow(
                      leading: Icon(HugeIconsStroke.clean),

                      onTap: clearAppCache,
                      title: "Clear Cache",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              appCard(
                Column(
                  children: [
                    appFormRow(
                      leading: Icon(HugeIconsStroke.inLove),
                      onTap: () {},
                      trailing: Icon(HugeIconsStroke.share04),
                      title: "Rate this app",
                    ),
                    Divider(height: 1),
                    appFormRow(
                      leading: Icon(HugeIconsStroke.helpCircle),
                      trailing: Icon(HugeIconsStroke.share04),

                      onTap: () {},
                      title: "Get Help",
                    ),
                    Divider(height: 1),
                    appFormRow(
                      leading: Icon(HugeIconsStroke.bug01),
                      trailing: Icon(HugeIconsStroke.share04),

                      onTap: () {},
                      title: "Report a bug",
                    ),
                    Divider(height: 1),
                    appFormRow(
                      leading: Icon(HugeIconsStroke.distribution),
                      trailing: const SizedBox.shrink(),
                      onTap: () {},
                      value: '0.0.1',
                      title: "Version",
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

Future<void> clearAppCache() async {
  try {
    final cacheDir = await getTemporaryDirectory();

    if (await cacheDir.exists()) {
      final res = await UI.overlay.showMenu(
        title: 'Clear cache',
        subtitle: 'Clearing cache may cause content to reload.',

        items: [
          UIPopupMenuItem(label: 'Cancel', value: false),
          UIPopupMenuItem(label: 'Clear', destructive: true, value: true),
        ],
      );
      if (res == true) {
        await cacheDir.delete(recursive: true);
        UI.overlay.show(title: "Cache cleared");
      }
    } else {
      UI.overlay.show(title: "No cache to cleared");
    }
  } catch (err) {
    UI.overlay.show(title: err.toString());
  }
}
