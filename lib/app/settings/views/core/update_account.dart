import 'dart:io';

import 'package:clue_byok/app/workflow/logics/clue_api_service.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/auth/logic/auth_extensions.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/services/object_storage.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/themes/app_fonts.dart';
import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAccount extends ConsumerStatefulWidget {
  final UpdatableField field;
  final UserModel user;
  final String initialData;
  const UpdateAccount({
    super.key,
    required this.field,
    required this.initialData,
    required this.user,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _UpdateAccountState();
}

class _UpdateAccountState extends ConsumerState<UpdateAccount> {
  final controller = TextEditingController();
  XFile? image;

  Future<void> pickImage() async {
    final res = await UI.overlay.showMenu(
      items: ImageSource.values
          .map(
            (s) => UIPopupMenuItem(
              leading: Icon(
                s == .camera ? HugeIconsSolid.camera01 : HugeIconsSolid.album02,
              ),
              label: s.name.capitalize,
              value: s,
            ),
          )
          .toList(),
      title: "Image Source",
    );
    if (res != null) {
      final i = await ImagePicker().pickImage(
        source: res,
        imageQuality: 80,
        maxHeight: 1600,
        maxWidth: 1600,
      );
      if (i != null) {
        final res = await UI.overlay.showMenu(
          items: [
            UIPopupMenuItem(label: "Cancel", value: false),

            UIPopupMenuItem(label: "Update", value: true),
          ],
          title: "Update Avatar",
        );

        if (res == false) {
          return;
        }
        try {
          await UI.overlay.runWithLoading(() async {
            final url = await ref
                .read(objectStorageProvider)
                .uploadAvatar(file: File(i.path), userId: widget.user.id);
            if (url.isNotEmpty) {
              await ref.auth.updateUserField(key: "avatar", value: url);
            }
          });
          UI.overlay.show(title: "Avatar updated");

          setState(() {
            image = i;
          });
        } catch (err) {
          UI.overlay.show(title: err.toString());
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    controller.text = widget.initialData;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.theme.colorScheme;
    final isDark = ref.theme.brightness == .dark;
    final model = ref.watch(getGeminiModel).value;
    final border = OutlineInputBorder(
      borderRadius: .circular(12),
      borderSide: BorderSide(
        color: colors.outline.withValues(alpha: 0.8),
        width: 0.5,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        leading: appBackButton(context: context),
        title: appBarTitle("Edit ${_getFieldName(widget.field)}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (widget.field == .avatar) ...[
                      Center(
                        child: image != null
                            ? ClipRRect(
                                borderRadius: .circular(40),
                                child: Image.file(
                                  File(image!.path),
                                  height: 80,
                                  width: 80,
                                  fit: .cover,
                                ),
                              )
                            : buildUserAvatar(
                                user: widget.user,

                                width: 80,
                                height: 80,
                              ),
                      ),
                      const SizedBox(height: 36),
                      GestureDetector(
                        onTap: pickImage,
                        child: Text(
                          'Tap to change profile avatar',
                          style: TextStyle(
                            color: ref.theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        textCapitalization: .sentences,
                        autofillHints: switch (widget.field) {
                          UpdatableField.name => [AutofillHints.name],
                          UpdatableField.phone => [
                            AutofillHints.telephoneNumber,
                          ],
                          UpdatableField.avatar => [AutofillHints.name],
                          UpdatableField.geminiApiKey => [AutofillHints.name],
                        },
                        onTapOutside: (event) {
                          FocusScope.of(context).unfocus();
                        },
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          border: border,

                          focusedBorder: border,
                          enabledBorder: border,
                          filled: true,
                          fillColor: isDark
                              ? colors.surfaceContainerLow
                              : colors.surfaceContainerLowest,
                          hintText: _getFieldName(widget.field),
                          hintStyle: TextStyle(
                            color: colors.onSurface,
                            fontFamily: AppFonts.figtree,
                          ),
                        ),
                        controller: controller,

                        style: TextStyle(
                          color: colors.onSurface,
                          fontFamily: AppFonts.figtree,
                        ),
                        onSubmitted: (value) async {
                          if (value.isEmpty) {
                            return;
                          }
                          try {
                            if (widget.field == .name) {
                              ref.auth.updateUserField(
                                key: 'name',
                                value: value,
                              );
                              UI.overlay.show(title: "Name updated");
                            }
                            if (widget.field == .phone) {
                              final phone = value.trim();

                              if (!RegExp(r'^\+?[0-9]{7,15}$')
                                  .hasMatch(phone)) {
                                UI.overlay.show(
                                  title: 'Enter a valid phone number',
                                );
                                return;
                              }

                              await ref.auth.updateUserField(
                                key: 'phone',
                                value: phone,
                              );

                              UI.overlay.show(title: 'Phone updated');
                            }

                            if (widget.field == .geminiApiKey) {
                              await ref.api.setGeminiApiKey(value);
                              UI.overlay.show(title: "Gemini API Key updated");
                            }
                          } catch (err) {
                            UI.overlay.show(title: "$err");
                          }
                        },
                      ),

                      if (widget.field == .geminiApiKey) ...[
                        const SizedBox(height: 36),
                        appCard(
                          appFormRow(
                            onTap: () async {
                              final res = await UI.overlay.showMenu(
                                items: ClueGeminiModel.values
                                    .map(
                                      (m) => UIPopupMenuItem(
                                        dividerAfter: m != .gemini25Flash
                                            ? true
                                            : false,
                                        label: m.label,
                                        value: m,
                                      ),
                                    )
                                    .toList(),

                                title: "Select Model",
                              );

                              if (res != null) {
                                await ref.api.setGeminiModel(res);
                                UI.overlay.show(title: "Model updated");
                                ref.invalidate(clueApiServiceProvider);
                              }
                            },
                            value: model?.label,
                            title: "Model",
                          ),
                        ),
                        const SizedBox(height: 36),

                        Text(
                          'Enter your Gemini API key to enable AI features. '
                          'You can obtain a free API key from Google AI Studio.',
                          //style: textTheme.bodyMedium,
                        ),
                        UI.button.button(
                          fullWidth: false,
                          onPressed: () => launchUrl(
                            Uri.parse('https://aistudio.google.com/apikey'),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: const Text('Get Gemini API key'),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum UpdatableField { name, phone, avatar, geminiApiKey }

String _getFieldName(UpdatableField field) {
  if (field == .geminiApiKey) {
    return "Gemini Api Key";
  }
  return field.name.capitalize;
}
