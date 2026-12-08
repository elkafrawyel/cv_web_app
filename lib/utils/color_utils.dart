import 'package:flutter/painting.dart';

/// Parses "#RRGGBB" or "#AARRGGBB", falling back to the brand color.
Color parseHexColor(String value) {
  final hex = value.replaceFirst('#', '');
  final argb = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  return argb == null ? const Color(0xFF6366F1) : Color(argb);
}
