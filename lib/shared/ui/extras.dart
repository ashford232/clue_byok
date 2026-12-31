import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/themes/app_fonts.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

Widget appBackButton({
  required BuildContext context,
  VoidCallback? onPressed,
  Color? color,
}) {
  return CupertinoButton(
    onPressed:
        onPressed ??
        () {
          if (context.canPop == true) {
            context.back();
          }
        },
    child: Icon(
      CupertinoIcons.chevron_left,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: 22,
    ),
  );
}

Widget appBackButtonX({
  required BuildContext context,
  VoidCallback? onPressed,
  Color? color,
}) {
  return CupertinoButton(
    onPressed:
        onPressed ??
        () {
          if (context.canPop == true) {
            context.back();
          }
        },
    child: Icon(
      HugeIconsSolid.cancel01,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: 22,
    ),
  );
}

Widget appIconButton({
  VoidCallback? onPressed,
  Color? color,
  double? size,
  FontWeight? fontWeight,
  required IconData icon,
  ValueKey? key,
}) {
  return Builder(
    builder: (context) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        sizeStyle: .small,
        onPressed: onPressed,
        child: Icon(
          weight: 1,
          icon,
          color: color ?? Theme.of(context).colorScheme.onSurface,
          size: size ?? 20,
          fontWeight: fontWeight ?? FontWeight.w900,
        ),
      );
    },
  );
}

Widget appBarTitle(String text,{double? fontSize}) {
  return Builder(
    builder: (context) {
      final theme = Theme.of(context);

      return Text(
        text,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w500,
          fontSize:fontSize?? 16,
          fontFamily: AppFonts.material,
          letterSpacing: -0.8,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
        ),
      );
    },
  );
}

Widget appCard(Widget child, {Color? backgroundColor, double? radius}) {
  return Consumer(
    builder: (context, ref, c) {
      final colors = ref.theme.colorScheme;
      final isDark = ref.theme.brightness == .dark;
      return Card(
        clipBehavior: .antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(radius ?? 12),
          side: BorderSide(
            color: colors.outline.withValues(alpha: 0.8),
            width: 0.5,
          ),
        ),
        elevation: 0,
        color:
            backgroundColor ??
            (isDark
                ? colors.surfaceContainerLow
                : colors.surfaceContainerLowest),
        child: child,
      );
    },
  );
}

Widget appFormRow({
  required VoidCallback onTap,
  String? value,
  bool? danger,
  required String title,
  String? subtitle,
  Widget? trailing,
  Widget? leading,
  EdgeInsets? padding,
}) {
  return Consumer(
    builder: (context, ref, child) {
      final colors = ref.theme.colorScheme;

      return CupertinoButton(
        padding: .zero,
        onPressed: onTap,
        child: ListTile(
          leading: leading,
          contentPadding: padding ?? .symmetric(horizontal: 10),
          minTileHeight: 0,

          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: .w600,
              letterSpacing: 0,
              color: danger == true ? colors.error : null,
            ),
          ),

          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle,
                  style: TextStyle(
                    color: colors.onSurface.withValues(alpha: 0.6),
                  ),
                ),

          trailing: Row(
            mainAxisSize: .min,
            children: [
              if (value != null) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 180),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      letterSpacing: 0,
                      fontSize: 14,
                      color: colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              trailing ?? const Icon(Icons.chevron_right),
            ],
          ),
        ),
      );
    },
  );
}
