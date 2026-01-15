/// Result of a field validation operation.
class ValidationResult {
  /// Whether the field value is valid.
  final bool isValid;

  /// Error message if validation failed, null if valid.
  final String? message;

  const ValidationResult({
    required this.isValid,
    this.message,
  });

  /// Creates a valid result.
  const ValidationResult.valid()
      : isValid = true,
        message = null;

  /// Creates an invalid result with an error message.
  const ValidationResult.invalid(String this.message) : isValid = false;

  @override
  String toString() {
    return isValid ? 'Valid' : 'Invalid: $message';
  }
}
