import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../design_system.dart';

class StatisticsFormatters {
  StatisticsFormatters._();

  static final NumberFormat _intFormatter = NumberFormat('#,##0', 'es_CO');

  static String formatInt(num value) => _intFormatter.format(value.round());

  static String formatDecimal(double value) {
    if (value == value.roundToDouble()) {
      return formatInt(value);
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  static String formatCurrency(num amount) {
    final absVal = amount.abs().round();
    final formatted = _intFormatter.format(absVal);
    return amount < 0 ? '-\$$formatted' : '\$$formatted';
  }

  static String formatCompactCurrency(num amount) {
    final sign = amount < 0 ? '-' : '';
    final abs = amount.abs().toDouble();
    if (abs >= 1000000000) {
      return '$sign\$${_trimZero(abs / 1000000000)}B';
    }
    if (abs >= 1000000) {
      return '$sign\$${_trimZero(abs / 1000000)}M';
    }
    if (abs >= 1000) {
      return '$sign\$${_trimZero(abs / 1000)}K';
    }
    return '$sign\$${abs.round()}';
  }

  static String formatCompactNumber(num value) {
    final sign = value < 0 ? '-' : '';
    final abs = value.abs().toDouble();
    if (abs >= 1000000) {
      return '$sign${_trimZero(abs / 1000000)}M';
    }
    if (abs >= 1000) {
      return '$sign${_trimZero(abs / 1000)}K';
    }
    return '$sign${formatDecimal(abs)}';
  }

  static String formatGrowth(double percentage) {
    final sign = percentage > 0 ? '+' : '';
    final rounded = percentage.toStringAsFixed(1);
    final clean = rounded.endsWith('.0')
        ? rounded.substring(0, rounded.length - 2)
        : rounded;
    return '$sign$clean%';
  }

  static String _trimZero(double val) {
    final s = val.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  static Color parseHexColor(String? hex, {required Color fallback}) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  static const List<Color> chartPalette = [
    LuminaFaithDesignSystem.primary, // Deep Forest Green
    Color(0xFF0EA5E9), // Sky Blue
    Color(0xFFF59E0B), // Amber Gold
    Color(0xFF8B5CF6), // Violet
    Color(0xFF10B981), // Emerald
    Color(0xFFEF4444), // Coral Red
  ];

  static Color resolveSeriesColor(String colorToken, int index) {
    if (colorToken.startsWith('#')) {
      return parseHexColor(
        colorToken,
        fallback: chartPalette[index % chartPalette.length],
      );
    }
    return switch (colorToken) {
      'var(--chart-1)' => LuminaFaithDesignSystem.primary,
      'var(--chart-2)' => const Color(0xFF10B981),
      'var(--chart-3)' => const Color(0xFFF59E0B),
      'var(--chart-4)' => const Color(0xFFEF4444),
      'var(--chart-5)' => const Color(0xFF0EA5E9),
      _ => chartPalette[index % chartPalette.length],
    };
  }

  static String shortAxisLabel(String period) {
    if (period.isEmpty) return '';
    // "Enero 2026" -> "Ene", "Sem 21 (25/05)" -> "S21", "25/05" -> "25/05"
    if (period.startsWith('Sem ')) {
      final parts = period.split(' ');
      if (parts.length >= 2) return 'S${parts[1]}';
    }
    final firstWord = period.split(' ').first;
    if (firstWord.length > 3 && !firstWord.contains('/')) {
      return firstWord.substring(0, 3);
    }
    return firstWord;
  }
}
