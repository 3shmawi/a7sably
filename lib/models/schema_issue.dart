/// Severity level of a schema validation issue
enum IssueSeverity {
  error,
  warning,
}

/// Represents a schema validation issue
class SchemaIssue {
  final IssueSeverity severity;
  final String message;
  final String? fieldId;

  const SchemaIssue({
    required this.severity,
    required this.message,
    this.fieldId,
  });

  bool get isError => severity == IssueSeverity.error;
  bool get isWarning => severity == IssueSeverity.warning;

  @override
  String toString() {
    final prefix = severity == IssueSeverity.error ? 'ERROR' : 'WARNING';
    final field = fieldId != null ? ' [field: $fieldId]' : '';
    return '$prefix$field: $message';
  }
}
