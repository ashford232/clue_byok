import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:material_ui/material_ui.dart';

class UIButton {
  const UIButton();

  Widget button({
    VoidCallback? onPressed,
    String? text,
    ButtonVariant variant = ButtonVariant.primary,
    ButtonSize size = ButtonSize.medium,
    ButtonState state = ButtonState.normal,
    Widget? child,
    Widget? prefix,
    Widget? suffix,
    double radius = 30,
    OutlinedBorder? outlinedBorder,
    MainAxisAlignment childMainAxisAlignment = MainAxisAlignment.center,
    bool fullWidth = true,
  }) {
    return Builder(
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        final fgColor = _getForegroundColor(colorScheme, variant);
        final bgColor = _getBackgroundColor(colorScheme, variant);
        final baseStyle = _getButtonStyle(
          size: size,
          variant: variant,
          fullWidth: fullWidth,
        );

        final Widget content;
        if (state == ButtonState.loading) {
          final indicatorSize = _loadingIndicatorSize(size);
          content = SizedBox(
            width: indicatorSize,
            height: indicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          );
        } else {
          final labelWidget =
              child ??
              Text(
                text ?? 'Button',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: _textAlignFor(childMainAxisAlignment),
              );

          content = Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: childMainAxisAlignment,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (prefix != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: fgColor, size: _iconSize(size)),
                  child: prefix,
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: fgColor, fontWeight: FontWeight.bold),
                  child: labelWidget,
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 10),
                IconTheme.merge(
                  data: IconThemeData(color: fgColor, size: _iconSize(size)),
                  child: suffix,
                ),
              ],
            ],
          );
        }

        return ElevatedButton(
          onPressed: _resolveOnPressed(state, onPressed),
          style: baseStyle.copyWith(
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: WidgetStatePropertyAll(bgColor),
            foregroundColor: WidgetStatePropertyAll(fgColor),
            iconColor: WidgetStatePropertyAll(fgColor),
            shape: WidgetStatePropertyAll(
              _getButtonShape(
                colorScheme: colorScheme,
                variant: variant,
                radius: radius,
                outlinedBorder: outlinedBorder,
              ),
            ),
          ),
          child: content,
        );
      },
    );
  }
}

Color _getBackgroundColor(ColorScheme colors, ButtonVariant variant) {
  switch (variant) {
    case ButtonVariant.primary:
      return colors.primary;
    case ButtonVariant.secondary:
      return colors.secondaryContainer;
    case ButtonVariant.tertiary:
      return colors.surfaceContainerHighest;
    case ButtonVariant.outline:
    case ButtonVariant.link:
      return Colors.transparent;
    case ButtonVariant.destructive:
      return colors.error;
    case ButtonVariant.success:
      return Colors.green;
    case ButtonVariant.icon:
      return colors.surfaceContainerHighest;
    case ButtonVariant.opposite:
      return colors.surface.onColor;
  }
}

Color _getForegroundColor(ColorScheme colors, ButtonVariant variant) {
  switch (variant) {
    case ButtonVariant.primary:
      return colors.onPrimary;
    case ButtonVariant.secondary:
      return colors.onSecondaryContainer;
    case ButtonVariant.tertiary:
    case ButtonVariant.icon:
    case ButtonVariant.outline:
    case ButtonVariant.link:
      return colors.onSurface;
    case ButtonVariant.destructive:
      return colors.onError;
    case ButtonVariant.success:
      return Colors.white;
    case ButtonVariant.opposite:
      return colors.surface;
  }
}

OutlinedBorder _getButtonShape({
  required ColorScheme colorScheme,
  required ButtonVariant variant,
  required double radius,
  OutlinedBorder? outlinedBorder,
}) {
  if (variant == ButtonVariant.icon) {
    return outlinedBorder ?? const CircleBorder();
  }

  final subtleSide = BorderSide(
    width: 1,
    color: colorScheme.onSurface.withValues(alpha: 0.2),
  );

  if (outlinedBorder != null) {
    if (outlinedBorder is RoundedRectangleBorder) {
      return outlinedBorder.copyWith(
        side:
            outlinedBorder.side == BorderSide.none &&
                variant == ButtonVariant.outline
            ? subtleSide
            : outlinedBorder.side,
      );
    }
    return outlinedBorder;
  }

  switch (variant) {
    case ButtonVariant.outline:
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: subtleSide,
      );
    case ButtonVariant.primary:
    case ButtonVariant.secondary:
    case ButtonVariant.tertiary:
    case ButtonVariant.opposite:
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: subtleSide,
      );
    case ButtonVariant.destructive:
    case ButtonVariant.success:
    case ButtonVariant.link:
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      );
    case ButtonVariant.icon:
      return const CircleBorder();
  }
}

VoidCallback? _resolveOnPressed(ButtonState state, VoidCallback? callback) {
  switch (state) {
    case ButtonState.disable:
    case ButtonState.loading:
      return null;
    case ButtonState.ignore:
      return () {};
    case ButtonState.normal:
      return callback;
  }
}

ButtonStyle _getButtonStyle({
  required ButtonSize size,
  required ButtonVariant variant,
  required bool fullWidth,
}) {
  final double height;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  switch (size) {
    case ButtonSize.small:
      height = 32;
      padding = variant == ButtonVariant.icon
          ? const EdgeInsets.all(6)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
      fontSize = 12;
    case ButtonSize.large:
      height = 48;
      padding = variant == ButtonVariant.icon
          ? const EdgeInsets.all(12)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
      fontSize = 16;
    case ButtonSize.medium:
      height = 40;
      padding = variant == ButtonVariant.icon
          ? const EdgeInsets.all(8)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      fontSize = 14;
  }

  return ElevatedButton.styleFrom(
    minimumSize: Size(fullWidth ? double.infinity : 0, height),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: padding,
    textStyle: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
  );
}

TextAlign _textAlignFor(MainAxisAlignment alignment) {
  switch (alignment) {
    case MainAxisAlignment.end:
      return TextAlign.right;
    case MainAxisAlignment.center:
      return TextAlign.center;
    case MainAxisAlignment.start:
    case MainAxisAlignment.spaceBetween:
    case MainAxisAlignment.spaceAround:
    case MainAxisAlignment.spaceEvenly:
      return TextAlign.left;
  }
}

double _iconSize(ButtonSize size) {
  switch (size) {
    case ButtonSize.small:
      return 16;
    case ButtonSize.large:
      return 22;
    case ButtonSize.medium:
      return 18;
  }
}

double _loadingIndicatorSize(ButtonSize size) {
  switch (size) {
    case ButtonSize.small:
      return 14;
    case ButtonSize.large:
      return 20;
    case ButtonSize.medium:
      return 16;
  }
}

enum ButtonSize { small, medium, large }

enum ButtonState { normal, disable, ignore, loading }

enum ButtonVariant {
  primary,
  secondary,
  opposite,
  tertiary,
  outline,
  destructive,
  success,
  icon,
  link,
}
