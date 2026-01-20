/// Severity level for validation errors
enum ValidationSeverity {
  error,
  warning,
  info;

  /// Returns true if this is an error (blocking)
  bool get isError => this == ValidationSeverity.error;

  /// Returns true if this is a warning or info (non-blocking)
  bool get isWarning => this == ValidationSeverity.warning;
  
  bool get isInfo => this == ValidationSeverity.info;
}

/// Represents a single validation error or warning
class ValidationError {
  /// JSON path to the problematic field (e.g., "$.fields[2].type")
  final String path;
  
  /// Human-readable error message
  final String message;
  
  /// Severity level
  final ValidationSeverity severity;
  
  /// Optional hint or suggestion for fixing
  final String? hint;

  const ValidationError({
    required this.path,
    required this.message,
    required this.severity,
    this.hint,
  });

  /// Creates an error-level validation issue
  factory ValidationError.error({
    required String path,
    required String message,
    String? hint,
  }) {
    return ValidationError(
      path: path,
      message: message,
      severity: ValidationSeverity.error,
      hint: hint,
    );
  }

  /// Creates a warning-level validation issue
  factory ValidationError.warning({
    required String path,
    required String message,
    String? hint,
  }) {
    return ValidationError(
      path: path,
      message: message,
      severity: ValidationSeverity.warning,
      hint: hint,
    );
  }

  /// Creates an info-level validation issue
  factory ValidationError.info({
    required String path,
    required String message,
    String? hint,
  }) {
    return ValidationError(
      path: path,
      message: message,
      severity: ValidationSeverity.info,
      hint: hint,
    );
  }

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.write('[${severity.name.toUpperCase()}] $path: $message');
    if (hint != null) {
      buffer.write(' (Hint: $hint)');
    }
    return buffer.toString();
  }
}

/// Report containing validation results
class ValidationReport {
  /// Whether the schema is valid (no errors)
  final bool isValid;
  
  /// List of all validation errors and warnings
  final List<ValidationError> errors;
  
  /// Summary statistics about the form
  final Map<String, int> stats;

  const ValidationReport({
    required this.isValid,
    required this.errors,
    required this.stats,
  });

  /// Creates a successful validation report
  factory ValidationReport.success({
    required Map<String, int> stats,
    List<ValidationError> warnings = const [],
  }) {
    return ValidationReport(
      isValid: true,
      errors: warnings,
      stats: stats,
    );
  }

  /// Creates a failed validation report
  factory ValidationReport.failure({
    required List<ValidationError> errors,
    Map<String, int> stats = const {},
  }) {
    return ValidationReport(
      isValid: false,
      errors: errors,
      stats: stats,
    );
  }

  /// Returns only error-level issues
  List<ValidationError> get errorIssues =>
      errors.where((e) => e.severity.isError).toList();

  /// Returns only warning-level issues
  List<ValidationError> get warningIssues =>
      errors.where((e) => e.severity.isWarning).toList();

  /// Alias for warningIssues
  List<ValidationError> get warnings => warningIssues;

  /// Returns only info-level issues
  List<ValidationError> get infoIssues =>
      errors.where((e) => e.severity.isInfo).toList();

  /// Returns true if there are any errors (blocking issues)
  bool get hasErrors => errorIssues.isNotEmpty;

  /// Returns true if there are any warnings (non-blocking)
  bool get hasWarnings => warningIssues.isNotEmpty;

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.writeln('ValidationReport(isValid: $isValid)');
    buffer.writeln('Stats: $stats');
    if (errors.isNotEmpty) {
      buffer.writeln('Issues (${errors.length}):');
      for (final error in errors) {
        buffer.writeln('  $error');
      }
    }
    return buffer.toString();
  }
}
