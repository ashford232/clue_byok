import 'dart:io';

import 'package:clue_byok/app/settings/views/settings.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/app/workflow/views/workflow.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/auth/views/error_view.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/themes/app_fonts.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class Home extends ConsumerStatefulWidget {
  final UserModel user;
  const Home({super.key, required this.user});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  File? image;
  final descriptionController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final colors = ref.theme.colorScheme;
    final historyAsync = ref.watch(getHistoryProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,

        title: Text(
          'clue',
          style: TextStyle(
            fontFamily: AppFonts.sofia,
            fontSize: 30,
            fontWeight: .bold,
          ),
        ),
        actions: [
          appIconButton(
            icon: HugeIconsStroke.menu04,

            size: 25,
            onPressed: () {
              context.push(Settings(user: widget.user));
            },
          ),
          const SizedBox(width: 18),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            historyAsync.when(
              data: (clues) {
                if (clues.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: Image.asset(
                        ref.theme.brightness == .dark
                            ? 'assets/icons/app_image_transparent_white.png'
                            : 'assets/icons/app_image_transparent.png',
                        width: 150,
                      ),
                    ),
                  );
                }
                return Expanded(
                  child: SingleChildScrollView(
                    child: ListView.builder(
                      itemCount: clues.length,
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final clue = clues[index];
                        return appFormRow(
                          leading: Icon(
                            HugeIconsStroke.message01,
                            fontWeight: .bold,
                          ),
                          onTap: () async {
                            await context.push(
                              Workflow(user: widget.user, oldClue: clue),
                            );

                            ref.invalidate(getHistoryProvider);
                          },
                          title: clue.title.isEmpty
                              ? clue.description ?? "Untitled"
                              : clue.title,
                          subtitle: formatTimeAgo(clue.createdAt),
                        );
                      },
                    ),
                  ),
                );
              },
              error: (err, st) => ErrorView(err: err, st: st),
              loading: () => Expanded(child: UI.skeleton.list()),
            ),

            Container(
              padding: EdgeInsets.only(right: 12, left: 12, top: 0, bottom: 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outline),
              ),
              child: Column(
                crossAxisAlignment: .end,
                children: [
                  if (image != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      clipBehavior: .antiAlias,
                      borderRadius: .circular(12),
                      child: Image.file(
                        fit: .cover,
                        image!,
                        width: 200,
                        height: 200,
                      ),
                    ),
                  ],
                  TextField(
                    controller: descriptionController,
                    keyboardType: .multiline,
                    minLines: 1,
                    maxLines: 5,

                    onTapOutside: (event) {
                      FocusScope.of(context).unfocus();
                    },

                    decoration: InputDecoration(
                      contentPadding: .zero,
                      hintText: 'Add more context (optional)...',
                      border: .none,
                      hintStyle: TextStyle(
                        color: colors.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  image != null
                      ? CircleAvatar(
                          child: appIconButton(
                            onPressed: () async {
                              await context.push(
                                Workflow(
                                  user: widget.user,
                                  image: image!,

                                  description: descriptionController.text,
                                ),
                              );
                              ref.invalidate(getHistoryProvider);

                              descriptionController.clear();
                              image = null;
                              setState(() {});
                            },
                            icon: HugeIconsSolid.arrowUp02,
                            color: colors.onPrimary,
                          ),
                        )
                      : CircleAvatar(
                          backgroundColor: Colors.transparent,
                          child: appIconButton(
                            onPressed: () async {
                              final res = await UI.overlay.showMenu(
                                items: ImageSource.values
                                    .map(
                                      (s) => UIPopupMenuItem(
                                        leading: Icon(
                                          s == .camera
                                              ? HugeIconsSolid.camera01
                                              : HugeIconsSolid.album02,
                                        ),
                                        label: s.name.capitalize,
                                        value: s,
                                        dividerAfter: s == .gallery
                                            ? false
                                            : true,
                                      ),
                                    )
                                    .toList(),
                                title: "",
                              );

                              if (res != null) {
                                final i = await ImagePicker().pickImage(
                                  source: res,
                                  imageQuality: 80,
                                  maxHeight: 1600,
                                  maxWidth: 1600,
                                );
                                if (i != null) {
                                  setState(() {
                                    image = File(i.path);
                                  });
                                }
                              }
                            },
                            color: ref.theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                            icon: HugeIconsStroke.imageAdd01,
                            size: 25,
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatTimeAgo(DateTime dateTime) {
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inSeconds < 60) {
    return 'Just now';
  } else if (difference.inMinutes < 60) {
    final mins = difference.inMinutes;
    return '$mins${mins == 1 ? 'm' : 'm'}';
  } else if (difference.inHours < 24) {
    final hours = difference.inHours;
    return '$hours${hours == 1 ? 'h' : 'h'}';
  } else {
    return DateFormat.yMMMd().format(dateTime);
  }
}
