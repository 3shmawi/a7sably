import '../../models/form_definition.dart';
import 'formatters.dart';

/// Result of placeholder interpolation
class InterpolationResult {
  final String rendered;
  final List<String> issues;

  InterpolationResult({
    required this.rendered,
    this.issues = const [],
  });

  bool get hasIssues => issues.isNotEmpty;
}

/// Interpolates placeholders in result message templates
class PlaceholderInterpolator {
  /// Renders a template string by replacing placeholders with values
  /// 
  /// Supports:
  /// - {key} - plain value
  /// - {key:N2} - number with 2 decimals
  /// - {key:P2} - percent with 2 decimals
  /// - {key:C} - currency
  static InterpolationResult render(
    String template,
    Map<String, dynamic> values,
    FormSettings settings,
  ) {
    final issues = <String>[];
    
    // Regex to match {key} or {key:FORMAT}
    final placeholderRegex = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)(?::([^}]+))?\}');
    
    final rendered = template.replaceAllMapped(placeholderRegex, (match) {
      final key = match.group(1)!;
      final format = match.group(2);
      
      // Get value
      final value = values[key];
      
      // No format - just toString
      if (format == null || format.isEmpty) {
        if (value == null) return '—';
        if (value is num) {
          // Use default precision for numbers
          return value.toStringAsFixed(settings.decimalPrecision);
        }
        return value.toString();
      }
      
      // Parse format
      final (formatType, decimals) = Formatters.parseFormat(format);
      
      switch (formatType) {
        case 'N':
          final result = Formatters.formatNumber(value, decimals ?? settings.decimalPrecision);
          if (result == '—' && value != null) {
            issues.add('Cannot format "$key" as number: value is ${value.runtimeType}');
          }
          return result;
          
        case 'P':
          final result = Formatters.formatPercent(value, decimals ?? 2);
          if (result == '—' && value != null) {
            issues.add('Cannot format "$key" as percent: value is ${value.runtimeType}');
          }
          return result;
          
        case 'C':
          final currencyDecimals = decimals ?? settings.decimalPrecision;
          final result = Formatters.formatCurrency(
            value,
            settings.currencyCode,
            currencyDecimals,
          );
          if (result == '—' && value != null) {
            issues.add('Cannot format "$key" as currency: value is ${value.runtimeType}');
          }
          return result;
          
        default:
          issues.add('Unknown format type "$format" for placeholder {$key}');
          return value?.toString() ?? '—';
      }
    });
    
    return InterpolationResult(
      rendered: rendered,
      issues: issues,
    );
  }
}
