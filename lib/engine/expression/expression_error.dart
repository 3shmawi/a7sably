/// Error thrown during expression parsing or evaluation
class ExpressionError implements Exception {
  final String message;
  final int? position;

  const ExpressionError(this.message, [this.position]);

  @override
  String toString() {
    if (position != null) {
      return 'ExpressionError at position $position: $message';
    }
    return 'ExpressionError: $message';
  }
}
