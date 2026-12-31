import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/app_cached_image.dart';
import 'package:clue_byok/shared/ui/resources.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/models/user_model.dart';
import '../themes/app_fonts.dart';

Widget buildUserAvatar({
  required UserModel user,
  double? width,
  double? height,
  double? borderRadius,
  ShapeBorder? shape,
}) {
  final avatarShape =
      shape ??
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          borderRadius ?? (width != null ? (width / 1.3) : 30 / 1.3),
        ),
      );

  if (user.avatar.isNotEmpty) {
    return AppCachedImage(
      url: user.avatar,
      width: width ?? 50,
      height: height ?? 50,
      shape: avatarShape,
    );
  }

  return Container(
    width: width ?? 30,
    height: height ?? 30,
    decoration: ShapeDecoration(color: userColor(user.id), shape: avatarShape),
    child: Center(
      child: Text(
        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: userColor(user.id).onColor,
          fontFamily: AppFonts.material,
          fontSize: (((width ?? 30) + (height ?? 30)) / 2) * 0.56,
        ),
      ),
    ),
  );
}
