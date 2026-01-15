import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/expression/evaluator.dart';
import 'package:a7sably/engine/expression/expression_error.dart';

void main() {
  group('ExpressionEvaluator - Basic Operations', () {
    test('evaluates simple addition', () {
      final result = ExpressionEvaluator.evaluate('a + b', {'a': 10, 'b': 20});
      expect(result, 30);
    });

    test('evaluates simple subtraction', () {
      final result = ExpressionEvaluator.evaluate('a - b', {'a': 30, 'b': 10});
      expect(result, 20);
    });

    test('evaluates simple multiplication', () {
      final result = ExpressionEvaluator.evaluate('a * b', {'a': 5, 'b': 4});
      expect(result, 20);
    });

    test('evaluates simple division', () {
      final result = ExpressionEvaluator.evaluate('a / b', {'a': 20, 'b': 4});
      expect(result, 5);
    });
  });

  group('ExpressionEvaluator - Precedence', () {
    test('multiplication before addition', () {
      final result = ExpressionEvaluator.evaluate('1 + 2 * 3', {});
      expect(result, 7);
    });

    test('division before subtraction', () {
      final result = ExpressionEvaluator.evaluate('10 - 6 / 2', {});
      expect(result, closeTo(7, 0.001));
    });

    test('left to right for same precedence', () {
      final result = ExpressionEvaluator.evaluate('10 - 3 - 2', {});
      expect(result, closeTo(5, 0.001));
    });
  });

  group('ExpressionEvaluator - Parentheses', () {
    test('parentheses override precedence', () {
      final result = ExpressionEvaluator.evaluate('(1 + 2) * 3', {});
      expect(result, 9);
    });

    test('nested parentheses', () {
      final result = ExpressionEvaluator.evaluate('((2 + 3) * 4) / 2', {});
      expect(result, 10);
    });

    test('multiple parentheses groups', () {
      final result = ExpressionEvaluator.evaluate('(1 + 2) * (3 + 4)', {});
      expect(result, 21);
    });
  });

  group('ExpressionEvaluator - Unary Minus', () {
    test('unary minus on number', () {
      final result = ExpressionEvaluator.evaluate('-5', {});
      expect(result, -5);
    });

    test('unary minus on variable', () {
      final result = ExpressionEvaluator.evaluate('-a', {'a': 10});
      expect(result, -10);
    });

    test('unary minus with addition', () {
      final result = ExpressionEvaluator.evaluate('-a + 2', {'a': 3});
      expect(result, -1);
    });

    test('double unary minus', () {
      final result = ExpressionEvaluator.evaluate('--5', {});
      expect(result, 5);
    });

    test('unary minus in parentheses', () {
      final result = ExpressionEvaluator.evaluate('(-2) * 3', {});
      expect(result, -6);
    });
  });

  group('ExpressionEvaluator - Variables', () {
    test('single variable', () {
      final result = ExpressionEvaluator.evaluate('x', {'x': 42});
      expect(result, 42);
    });

    test('multiple variables', () {
      final result = ExpressionEvaluator.evaluate(
        'a + b + c',
        {'a': 1, 'b': 2, 'c': 3},
      );
      expect(result, 6);
    });

    test('variable names with underscores', () {
      final result = ExpressionEvaluator.evaluate(
        'field_1 + field_2',
        {'field_1': 10, 'field_2': 20},
      );
      expect(result, 30);
    });
  });

  group('ExpressionEvaluator - Average Calculator', () {
    test('average formula: (a + b) / 2', () {
      final result = ExpressionEvaluator.evaluate(
        '(a + b) / 2',
        {'a': 50, 'b': 10},
      );
      expect(result, 30);
    });

    test('average with decimals', () {
      final result = ExpressionEvaluator.evaluate(
        '(a + b) / 2',
        {'a': 10, 'b': 15},
      );
      expect(result, 12.5);
    });
  });

  group('ExpressionEvaluator - Null Handling', () {
    test('missing variable returns null', () {
      final result = ExpressionEvaluator.evaluate('a + b', {'a': 10});
      expect(result, isNull);
    });

    test('null variable returns null', () {
      final result = ExpressionEvaluator.evaluate(
        'a + b',
        {'a': 10, 'b': null},
      );
      expect(result, isNull);
    });

    test('all variables null returns null', () {
      final result = ExpressionEvaluator.evaluate(
        'a + b',
        {'a': null, 'b': null},
      );
      expect(result, isNull);
    });

    test('empty expression returns null', () {
      final result = ExpressionEvaluator.evaluate('', {});
      expect(result, isNull);
    });

    test('whitespace-only expression returns null', () {
      final result = ExpressionEvaluator.evaluate('   ', {});
      expect(result, isNull);
    });
  });

  group('ExpressionEvaluator - Error Handling', () {
    test('division by zero throws error', () {
      expect(
        () => ExpressionEvaluator.evaluate('10 / 0', {}),
        throwsA(isA<ExpressionError>()),
      );
    });

    test('division by zero in expression throws error', () {
      expect(
        () => ExpressionEvaluator.evaluate('a / (b - b)', {'a': 10, 'b': 5}),
        throwsA(isA<ExpressionError>()),
      );
    });

    test('invalid character throws error', () {
      expect(
        () => ExpressionEvaluator.evaluate('a @ b', {'a': 1, 'b': 2}),
        throwsA(isA<ExpressionError>()),
      );
    });

    test('mismatched parentheses throws error', () {
      expect(
        () => ExpressionEvaluator.evaluate('(a + b', {'a': 1, 'b': 2}),
        throwsA(isA<ExpressionError>()),
      );
    });

    test('unexpected token throws error', () {
      expect(
        () => ExpressionEvaluator.evaluate('a +', {'a': 1}),
        throwsA(isA<ExpressionError>()),
      );
    });
  });

  group('ExpressionEvaluator - Safe Evaluation', () {
    test('evaluateSafe returns value on success', () {
      final result = ExpressionEvaluator.evaluateSafe(
        'a + b',
        {'a': 10, 'b': 20},
      );
      expect(result['value'], 30);
      expect(result['error'], isNull);
    });

    test('evaluateSafe returns error on failure', () {
      final result = ExpressionEvaluator.evaluateSafe('10 / 0', {});
      expect(result['value'], isNull);
      expect(result['error'], isNotNull);
      // Error could be tokenizer or division error
      expect(result['error'], isNotNull);
    });

    test('evaluateSafe returns null for missing variable', () {
      final result = ExpressionEvaluator.evaluateSafe('a + b', {'a': 10});
      expect(result['value'], isNull);
      expect(result['error'], isNull);
    });
  });

  group('ExpressionEvaluator - Complex Expressions', () {
    test('complex arithmetic', () {
      final result = ExpressionEvaluator.evaluate(
        '(a + b) * c - d / e',
        {'a': 2, 'b': 3, 'c': 4, 'd': 10, 'e': 2},
      );
      expect(result, 15); // (2+3)*4 - 10/2 = 20 - 5 = 15
    });

    test('deeply nested parentheses', () {
      final result = ExpressionEvaluator.evaluate(
        '(((1 + 2) * 3) + 4) * 5',
        {},
      );
      expect(result, 65); // (((3)*3)+4)*5 = (9+4)*5 = 13*5 = 65
    });
  });

  group('ExpressionEvaluator - Whitespace', () {
    test('handles spaces', () {
      final result = ExpressionEvaluator.evaluate(
        '  a  +  b  ',
        {'a': 10, 'b': 20},
      );
      expect(result, 30);
    });

    test('handles tabs and newlines', () {
      final result = ExpressionEvaluator.evaluate(
        'a\t+\nb',
        {'a': 10, 'b': 20},
      );
      expect(result, 30);
    });
  });

  group('ExpressionEvaluator - Decimal Numbers', () {
    test('decimal literals', () {
      final result = ExpressionEvaluator.evaluate('3.14 * 2', {});
      expect(result, closeTo(6.28, 0.001));
    });

    test('decimal variables', () {
      final result = ExpressionEvaluator.evaluate(
        'a * b',
        {'a': 2.5, 'b': 4.0},
      );
      expect(result, 10.0);
    });
  });
}
