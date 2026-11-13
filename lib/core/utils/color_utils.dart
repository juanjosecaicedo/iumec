import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';

Color parseHexColor(String? hex, {Color? fallback}) {
  final defaultColor = fallback ?? LuminaFaithDesignSystem.primary;
  if (hex == null || hex.isEmpty) return defaultColor;
  final h = hex.replaceFirst('#', '');
  if (h.length == 6) {
    final val = int.tryParse('FF$h', radix: 16);
    if (val != null) return Color(val);
  }
  return defaultColor;
}

