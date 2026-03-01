import '../data/models/run_session_summary.dart';

/// Helper class for extracting run session summary information
class RunSummaryHelper {
  /// Extract a primary text summary from a run session
  static String getPrimaryText(RunSessionSummary session) {
    // Try to get from result outputs
    if (session.resultOutputs.isNotEmpty) {
      for (var output in session.resultOutputs) {
        if (output is Map && output['message'] != null) {
          return output['message'].toString();
        }
      }
    }

    // Fallback based on outcome
    switch (session.outcome) {
      case 'blocked':
        return 'Blocked by validation or rules';
      case 'invalid':
        return 'Invalid input';
      case 'success':
        return 'Calculation completed';
      default:
        return 'No result';
    }
  }

  /// Extract key metrics from computed values
  /// Returns up to 3 key-value pairs
  static Map<String, dynamic> getKeyMetrics(RunSessionSummary session) {
    final computed = session.computedValues;
    final metrics = <String, dynamic>{};

    // Preferred keys (common patterns)
    const preferredKeys = [
      'avg',
      'average',
      'final_price',
      'per_person',
      'expected_total',
      'difference',
      'pti',
      'dti',
      'total',
      'result',
      'sum',
    ];

    // First, try to find preferred keys
    for (var key in preferredKeys) {
      if (computed.containsKey(key) && computed[key] != null) {
        metrics[key] = computed[key];
        if (metrics.length >= 3) break;
      }
    }

    // If we don't have 3 metrics yet, add numeric values
    if (metrics.length < 3) {
      for (var entry in computed.entries) {
        if (!metrics.containsKey(entry.key) &&
            entry.value != null &&
            (entry.value is num || entry.value is String && _isNumeric(entry.value))) {
          metrics[entry.key] = entry.value;
          if (metrics.length >= 3) break;
        }
      }
    }

    return metrics;
  }

  /// Format a metric value for display
  static String formatMetricValue(dynamic value) {
    if (value == null) return 'N/A';
    
    if (value is num) {
      // Format numbers with up to 2 decimal places
      if (value % 1 == 0) {
        return value.toInt().toString();
      } else {
        return value.toStringAsFixed(2);
      }
    }
    
    return value.toString();
  }

  /// Format a metric key for display
  static String formatMetricKey(String key) {
    // Convert snake_case or camelCase to Title Case
    return key
        .replaceAllMapped(RegExp(r'_([a-z])'), (match) => ' ${match.group(1)!.toUpperCase()}')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) => '${match.group(1)} ${match.group(2)}')
        .split(' ')
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
        .join(' ');
  }

  static bool _isNumeric(String str) {
    return double.tryParse(str) != null;
  }

  /// Format a relative time string
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    } else {
      // Return formatted date
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  /// Get a date header for grouping
  static String getDateHeader(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else if (date.isAfter(today.subtract(const Duration(days: 7)))) {
      // Within last week
      const weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      return weekDays[dateTime.weekday - 1];
    } else {
      // Older
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
