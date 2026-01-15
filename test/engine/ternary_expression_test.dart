import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/expression/evaluator.dart';

void main() {
  group('Ternary Expression - Basic', () {
    test('simple ternary true branch', () {
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? 10 : 20',
        {'a': 1},
      );
      expect(result, 10);
    });

    test('simple ternary false branch', () {
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? 10 : 20',
        {'a': 2},
      );
      expect(result, 20);
    });

    test('ternary with expressions in branches', () {
      final result = ExpressionEvaluator.evaluate(
        'a > 5 ? a * 2 : a + 10',
        {'a': 3},
      );
      expect(result, closeTo(13, 0.001));
    });

    test('ternary with comparison', () {
      final result = ExpressionEvaluator.evaluate(
        'age >= 18 ? true : false',
        {'age': 20},
      );
      expect(result, true);
    });
  });

  group('Ternary Expression - Lazy Evaluation', () {
    test('does not evaluate false branch when true', () {
      // If false branch was evaluated, would cause division by zero
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? 10 : 1 / 0',
        {'a': 1},
      );
      expect(result, 10);
    });

    test('does not evaluate true branch when false', () {
      // If true branch was evaluated, would cause division by zero
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? 1 / 0 : 20',
        {'a': 2},
      );
      expect(result, 20);
    });
  });

  group('Ternary Expression - Nested', () {
    test('nested ternary (right-associative)', () {
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? 10 : a == 2 ? 20 : 30',
        {'a': 2},
      );
      expect(result, 20);
    });

    test('nested ternary with parentheses', () {
      final result = ExpressionEvaluator.evaluate(
        '(a == 1 ? 10 : 20) + 5',
        {'a': 1},
      );
      expect(result, closeTo(15, 0.001));
    });

    test('complex nested ternary for pow selection', () {
      final result = ExpressionEvaluator.evaluate(
        'tenor == 12 ? pow_12 : tenor == 24 ? pow_24 : tenor == 36 ? pow_36 : 0',
        {'tenor': 24, 'pow_12': 100, 'pow_24': 200, 'pow_36': 300},
      );
      expect(result, closeTo(200, 0.001));
    });
  });

  group('Ternary Expression - Null Handling', () {
    test('null condition evaluates to false', () {
      final result = ExpressionEvaluator.evaluate(
        'a ? 10 : 20',
        {'a': null},
      );
      expect(result, 20);
    });

    test('missing variable in condition', () {
      final result = ExpressionEvaluator.evaluate(
        'missing ? 10 : 20',
        {},
      );
      expect(result, 20);
    });

    test('null in chosen branch propagates', () {
      final result = ExpressionEvaluator.evaluate(
        'a == 1 ? missing : 20',
        {'a': 1},
      );
      expect(result, isNull);
    });
  });

  group('Ternary Expression - Complex', () {
    test('ternary with boolean operators', () {
      final result = ExpressionEvaluator.evaluate(
        'a > 0 && b > 0 ? a + b : 0',
        {'a': 5, 'b': 10},
      );
      expect(result, closeTo(15, 0.001));
    });

    test('ternary in arithmetic expression', () {
      final result = ExpressionEvaluator.evaluate(
        '(a > 5 ? 10 : 5) * 2',
        {'a': 7},
      );
      expect(result, closeTo(20, 0.001));
    });
  });
}
