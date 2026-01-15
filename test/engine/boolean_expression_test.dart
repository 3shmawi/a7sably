import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/expression/evaluator.dart';

void main() {
  group('Boolean Expressions - Literals', () {
    test('evaluates true literal', () {
      final result = ExpressionEvaluator.evaluate('true', {});
      expect(result, true);
    });

    test('evaluates false literal', () {
      final result = ExpressionEvaluator.evaluate('false', {});
      expect(result, false);
    });

    test('evaluates null literal', () {
      final result = ExpressionEvaluator.evaluate('null', {});
      expect(result, isNull);
    });
  });

  group('Boolean Expressions - Comparisons', () {
    test('greater than', () {
      final result = ExpressionEvaluator.evaluate('a > b', {'a': 10, 'b': 5});
      expect(result, true);
    });

    test('greater than false', () {
      final result = ExpressionEvaluator.evaluate('a > b', {'a': 5, 'b': 10});
      expect(result, false);
    });

    test('greater than or equal', () {
      final result = ExpressionEvaluator.evaluate('a >= b', {'a': 10, 'b': 10});
      expect(result, true);
    });

    test('less than', () {
      final result = ExpressionEvaluator.evaluate('a < b', {'a': 5, 'b': 10});
      expect(result, true);
    });

    test('less than or equal', () {
      final result = ExpressionEvaluator.evaluate('a <= b', {'a': 10, 'b': 10});
      expect(result, true);
    });

    test('equal numbers', () {
      final result = ExpressionEvaluator.evaluate('a == b', {'a': 10, 'b': 10});
      expect(result, true);
    });

    test('not equal numbers', () {
      final result = ExpressionEvaluator.evaluate('a != b', {'a': 10, 'b': 5});
      expect(result, true);
    });
  });

  group('Boolean Expressions - Boolean Operators', () {
    test('AND operator - both true', () {
      final result = ExpressionEvaluator.evaluate('true && true', {});
      expect(result, true);
    });

    test('AND operator - one false', () {
      final result = ExpressionEvaluator.evaluate('true && false', {});
      expect(result, false);
    });

    test('OR operator - both false', () {
      final result = ExpressionEvaluator.evaluate('false || false', {});
      expect(result, false);
    });

    test('OR operator - one true', () {
      final result = ExpressionEvaluator.evaluate('false || true', {});
      expect(result, true);
    });

    test('NOT operator', () {
      final result = ExpressionEvaluator.evaluate('!false', {});
      expect(result, true);
    });

    test('NOT operator on true', () {
      final result = ExpressionEvaluator.evaluate('!true', {});
      expect(result, false);
    });
  });

  group('Boolean Expressions - Complex', () {
    test('comparison with AND', () {
      final result = ExpressionEvaluator.evaluate(
        'a > 0 && b > 0',
        {'a': 10, 'b': 20},
      );
      expect(result, true);
    });

    test('comparison with OR', () {
      final result = ExpressionEvaluator.evaluate(
        'a < 0 || b < 0',
        {'a': 10, 'b': -5},
      );
      expect(result, true);
    });

    test('complex rule expression', () {
      final result = ExpressionEvaluator.evaluate(
        '(a >= 0 && b >= 0) && avg != null',
        {'a': 10, 'b': 20, 'avg': 15},
      );
      expect(result, true);
    });

    test('negated comparison', () {
      final result = ExpressionEvaluator.evaluate(
        '!(a > b)',
        {'a': 5, 'b': 10},
      );
      expect(result, true);
    });
  });

  group('Boolean Expressions - Null Handling', () {
    test('null in comparison returns false', () {
      final result = ExpressionEvaluator.evaluate('a > 5', {'a': null});
      expect(result, false);
    });

    test('null == null returns true', () {
      final result = ExpressionEvaluator.evaluate('a == null', {'a': null});
      expect(result, true);
    });

    test('null != value returns true', () {
      final result = ExpressionEvaluator.evaluate('a != 5', {'a': null});
      expect(result, true);
    });

    test('null in AND returns false', () {
      final result = ExpressionEvaluator.evaluate(
        'a && true',
        {'a': null},
      );
      expect(result, false);
    });

    test('null in OR with true returns true', () {
      final result = ExpressionEvaluator.evaluate(
        'a || true',
        {'a': null},
      );
      expect(result, true);
    });
  });

  group('Boolean Expressions - evaluateBool Helper', () {
    test('returns boolean result', () {
      final result = ExpressionEvaluator.evaluateBool('a > 5', {'a': 10});
      expect(result, true);
    });

    test('returns false for null result', () {
      final result = ExpressionEvaluator.evaluateBool('a', {'a': null});
      expect(result, false);
    });

    test('returns false for missing variable', () {
      final result = ExpressionEvaluator.evaluateBool('a > 5', {});
      expect(result, false);
    });
  });

  group('Boolean Expressions - Precedence', () {
    test('AND before OR', () {
      final result = ExpressionEvaluator.evaluate('true || false && false', {});
      expect(result, true); // true || (false && false)
    });

    test('comparison before AND', () {
      final result = ExpressionEvaluator.evaluate(
        'a > 5 && b < 10',
        {'a': 10, 'b': 5},
      );
      expect(result, true);
    });

    test('parentheses override precedence', () {
      final result = ExpressionEvaluator.evaluate(
        '(true || false) && false',
        {},
      );
      expect(result, false);
    });
  });
}
