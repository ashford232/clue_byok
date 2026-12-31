import 'package:material_ui/material_ui.dart';

const List<Color> _userColors = [
  Color(0xFF64748B), // Slate
  Color(0xFF0F766E), // Teal
  Color(0xFF2563EB), // Blue
  Color(0xFF7C3AED), // Violet
  Color(0xFFBE185D), // Rose
  Color(0xFFB45309), // Amber
  Color(0xFFEA580C), // Orange
  Color(0xFF15803D), // Green
  Color(0xFF4F46E5), // Indigo
  Color(0xFF475569), // Gray
  Color(0xFF0369A1), // Sky
  Color(0xFF9333EA), // Purple
  Color(0xFFB91C1C), // Red
  Color(0xFF0D9488), // Aqua
  Color(0xFF854D0E), // Brown
  Color(0xFF4D7C0F), // Lime
  Color(0xFF4338CA), // Deep Indigo
  Color(0xFFBE123C), // Crimson
  Color(0xFF0369A1), // Ocean
  Color(0xFF52525B), // Zinc
];

Color userColor(String id) {
  if (id.isEmpty) return _userColors.first;

  var hash = 0;

  for (final unit in id.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }

  return _userColors[hash % _userColors.length];
}
