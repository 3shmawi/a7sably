import 'expression_error.dart';
import 'parser.dart';
import 'tokenizer.dart';

/// Safe expression evaluator
class ExpressionEvaluator {
  /// Evaluates an expression with the given context
  /// 
  /// Returns null if:
  /// - Any variable is missing or null
  /// - Expression is empty
  /// 
  /// Throws ExpressionError if:
  /// - Syntax error
  /// - Division by zero
  /// - Invalid characters
  static double? evaluate(String expression, Map<String, dynamic> context) {
    // Handle empty expression
    final trimmed = expression.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    try {
      // Tokenize
      final tokenizer = Tokenizer(trimmed);
      final tokens = tokenizer.tokenize();

      // Parse to AST
      final parser = Parser(tokens);
      final ast = parser.parse();

      // Evaluate
      return ast.evaluate(context);
    } on ExpressionError {
      rethrow;
    } catch (e) {
      throw ExpressionError('Evaluation failed: $e');
    }
  }

  /// Evaluates an expression and returns a result with error handling
  /// 
  /// Returns a map with:
  /// - 'value': double? (the result, or null)
  /// - 'error': String? (error message if failed)
  static Map<String, dynamic> evaluateSafe(
    String expression,
    Map<String, dynamic> context,
  ) {
    try {
      final value = evaluate(expression, context);
      return {'value': value, 'error': null};
    } on ExpressionError catch (e) {
      return {'value': null, 'error': e.message};
    } catch (e) {
      return {'value': null, 'error': 'Unexpected error: $e'};
    }
  }
}
