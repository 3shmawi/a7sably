/// Utilities for formatting values in result messages
class Formatters {
  /// Formats a number with fixed decimal places (e.g., N2 = 2 decimals)
  static String formatNumber(dynamic value, int decimals) {
    if (value == null) return '—';
    if (value is! num) return '—';
    return value.toStringAsFixed(decimals);
  }

  /// Formats a value as percentage (e.g., P2 = 2 decimals + %)
  /// Multiplies value by 100 and adds % sign
  static String formatPercent(dynamic value, int decimals) {
    if (value == null) return '—';
    if (value is! num) return '—';
    final percent = value * 100;
    return '${percent.toStringAsFixed(decimals)}%';
  }

  /// Formats a value as currency
  /// Uses provided currency code or just formats as number
  static String formatCurrency(
    dynamic value,
    String? currencyCode,
    int decimals,
  ) {
    if (value == null) return '—';
    if (value is! num) return '—';
    
    final formatted = value.toStringAsFixed(decimals);
    if (currencyCode != null && currencyCode.isNotEmpty) {
      return '$currencyCode $formatted';
    }
    return formatted;
  }

  /// Parses format string like "N2", "P0", "C"
  /// Returns (formatType, decimals)
  static (String, int?) parseFormat(String format) {
    if (format.isEmpty) return ('', null);
    
    final firstChar = format[0].toUpperCase();
    if (firstChar == 'N' || firstChar == 'P') {
      // Extract decimals (e.g., N2 -> 2, P0 -> 0)
      if (format.length > 1) {
        final decimalsStr = format.substring(1);
        final decimals = int.tryParse(decimalsStr);
        return (firstChar, decimals ?? 2);
      }
      return (firstChar, 2); // Default 2 decimals
    }
    
    if (firstChar == 'C') {
      return ('C', null); // Currency uses settings.decimalPrecision
    }
    
    return ('', null); // Unknown format
  }
}
