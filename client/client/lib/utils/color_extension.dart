import 'package:flutter/material.dart';

// Extension to convert hex color string to Color
extension StringColorExtension on String {
  Color toColor() {
    String hexColor = replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor'; // Add alpha if not provided
    }
    return Color(int.parse(hexColor, radix: 16));
  }
}
