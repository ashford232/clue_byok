import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Widget appTextFormField({
  required String hintText,
  String? labelText,
  required TextEditingController controller,

  TextInputType keyboardType = TextInputType.text,
  TextInputAction? textInputAction,
  TextCapitalization textCapitalization = TextCapitalization.sentences,
  bool autocorrect = false,
  bool autofocus = false,
  EdgeInsets? padding,
  bool obscureText = false,
  bool readOnly = false,
  bool enabled = true,
  bool enableSuggestions = true,
  bool? enableInteractiveSelection,

  int? maxLength,
  int? maxLines = 1,
  int? minLines,
  int? minLength,
  int? minWords,
  int? maxWords,
  List<TextInputFormatter>? inputFormatters,

  Iterable<String>? autofillHints,

  FocusNode? focusNode,
  void Function(String)? onChanged,
  String? Function(String?)? validator,
  void Function(String)? onSubmitted,
  void Function()? onEditingComplete,
  VoidCallback? onTap,

  BorderRadius? borderRadius,
  BoxDecoration? decoration,
  TextStyle? style,
  TextStyle? hintStyleStyle,

  Color? cursorColor,
  double? cursorHeight,
  double? cursorWidth,
  Radius? cursorRadius,

  Widget? prefix,
  Widget? suffix,

  String? errorText,

  bool expands = false,
  bool clearButtonMode = false,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    textCapitalization: textCapitalization,
    autocorrect: autocorrect,
    autofocus: autofocus,
    obscureText: obscureText,
    readOnly: readOnly,

    enabled: enabled,
    enableSuggestions: enableSuggestions,
    enableInteractiveSelection: enableInteractiveSelection,
    maxLength: maxLength,
    maxLines: maxLines,
    minLines: minLines,

    inputFormatters: inputFormatters,
    autofillHints: autofillHints,
    focusNode: focusNode,
    onChanged: onChanged,
    validator: validator,
    onFieldSubmitted: onSubmitted,
    onEditingComplete: onEditingComplete,
    onTap: onTap,
    decoration: InputDecoration(
      border: OutlineInputBorder(),
      hintText: hintText,
      labelText: labelText,
      prefix: prefix,
      suffix: suffix,
      isCollapsed: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 12),
    ),
    cursorColor: cursorColor,
    cursorWidth: cursorWidth ?? 2,

    expands: expands,
  );
}
