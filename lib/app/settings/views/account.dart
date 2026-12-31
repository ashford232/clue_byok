import 'package:clue_byok/app/settings/views/core/update_account.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/auth/layers/auth_layer.dart';
import 'package:clue_byok/auth/logic/auth_extensions.dart';
import 'package:clue_byok/auth/logic/auth_providers.dart';
import 'package:clue_byok/auth/views/error_view.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class Account extends ConsumerWidget {
  const Account({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiKeys = ref.watch(getClueApi).value;
    return Scaffold(
      appBar: AppBar(
        leading: appBackButton(context: context),
        title: appBarTitle('Account'),
      ),
      body: ref.authUser.when(
        data: (user) {
          if (user == null) {
            return ErrorView();
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        context.push(
                          UpdateAccount(
                            field: .avatar,
                            user: user,
                            initialData: user.avatar,
                          ),
                        );
                      },
                      child: buildUserAvatar(user: user, width: 80, height: 80),
                    ),
                  ),
                  const SizedBox(height: 36),
                  appCard(
                    Column(
                      children: [
                        appFormRow(
                          title: 'Name',
                          value: user.name,
                          onTap: () {
                            context.push(
                              UpdateAccount(
                                user: user,

                                field: .name,
                                initialData: user.name,
                              ),
                            );
                          },
                        ),
                        Divider(height: 1),
                        appFormRow(
                          title: 'Email',
                          value: user.email,

                          onTap: () {},
                        ),
                        Divider(height: 1),
                        appFormRow(
                          title: 'Phone',
                          value: user.phone,

                          onTap: () {
                            context.push(
                              UpdateAccount(
                                user: user,

                                field: .phone,
                                initialData: user.phone ?? "",
                              ),
                            );
                          },
                        ),
                        Divider(height: 1),
                        appFormRow(
                          title: 'Gemini Api Key',
                          value: apiKeys != null ? "" : 'Not Set',

                          onTap: () async {
                            await context.push(
                              UpdateAccount(
                                user: user,

                                field: .geminiApiKey,
                                initialData: apiKeys ?? "",
                              ),
                            );

                            ref.invalidate(getClueApi);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  appCard(
                    appFormRow(
                      onTap: () async {
                        final res = await UI.overlay.showMenu(
                          items: [
                            UIPopupMenuItem(label: "Cancel", value: false),

                            UIPopupMenuItem(
                              label: "Logout",
                              value: true,
                              destructive: true,
                            ),
                          ],
                          title: "Logout account",
                          subtitle: 'Are you sure you want to logout?',
                        );
                        if (res == true) {
                          await ref.auth.logout();
                          ref.invalidate(authUserProvider);
                          if (context.mounted) {
                            context.pushAndClear(AuthLayer());
                          }
                        }
                      },
                      title: "Logout",
                    ),
                  ),
                  const SizedBox(height: 36),
                  appCard(
                    appFormRow(
                      onTap: () async {
                        try {
                          final res = await UI.overlay.showMenu(
                            items: [
                              UIPopupMenuItem(label: "Cancel", value: false),

                              UIPopupMenuItem(
                                label: "Delete",
                                value: true,
                                destructive: true,
                              ),
                            ],
                            title: "Delete account",
                            subtitle:
                                'Are you sure you want to delete your account?',
                          );
                          if (res == true) {
                            UI.overlay.runWithLoading(() async {
                              await ref.auth.deleteAccountSafely();
                            });
                            ref.invalidate(authUserProvider);
                            if (context.mounted) {
                              context.pushAndClear(AuthLayer());
                            }
                          }
                        } catch (err) {
                          UI.overlay.show(title: err.toString());
                        }
                      },
                      title: "Delete Account",
                      danger: true,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        error: (err, st) => ErrorView(err: err, st: st),
        loading: () => UI.skeleton.account(),
      ),
    );
  }
}
