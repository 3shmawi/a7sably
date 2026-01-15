import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/results/placeholder_interpolator.dart';
import 'package:a7sably/models/form_definition.dart';

void main() {
  final settings = FormSettings(
    validateOn: 'submit',
    decimalPrecision: 2,
    submitButtonText: 'Submit',
  );

  group('PlaceholderInterpolator - Basic', () {
    test('renders plain text without placeholders', () {
      final result = PlaceholderInterpolator.render(
        'Hello World',
        {},
        settings,
      );
      expect(result.rendered, 'Hello World');
      expect(result.hasIssues, false);
    });

    test('replaces simple placeholder', () {
      final result = PlaceholderInterpolator.render(
        'Average is {avg}',
        {'avg': 30},
        settings,
      );
      expect(result.rendered, 'Average is 30.00');
      expect(result.hasIssues, false);
    });

    test('replaces multiple placeholders', () {
      final result = PlaceholderInterpolator.render(
        'a={a}, b={b}, avg={avg}',
        {'a': 50, 'b': 10, 'avg': 30},
        settings,
      );
      expect(result.rendered, 'a=50.00, b=10.00, avg=30.00');
      expect(result.hasIssues, false);
    });

    test('handles missing value with em dash', () {
      final result = PlaceholderInterpolator.render(
        'Value is {missing}',
        {},
        settings,
      );
      expect(result.rendered, 'Value is —');
      expect(result.hasIssues, false);
    });

    test('handles null value with em dash', () {
      final result = PlaceholderInterpolator.render(
        'Value is {value}',
        {'value': null},
        settings,
      );
      expect(result.rendered, 'Value is —');
      expect(result.hasIssues, false);
    });
  });

  group('PlaceholderInterpolator - Number Format', () {
    test('formats number with N2', () {
      final result = PlaceholderInterpolator.render(
        'Avg {avg:N2}',
        {'avg': 30.5},
        settings,
      );
      expect(result.rendered, 'Avg 30.50');
      expect(result.hasIssues, false);
    });

    test('formats number with N0', () {
      final result = PlaceholderInterpolator.render(
        'Count {count:N0}',
        {'count': 42.7},
        settings,
      );
      expect(result.rendered, 'Count 43');
      expect(result.hasIssues, false);
    });

    test('formats number with N3', () {
      final result = PlaceholderInterpolator.render(
        'Pi {pi:N3}',
        {'pi': 3.14159},
        settings,
      );
      expect(result.rendered, 'Pi 3.142');
      expect(result.hasIssues, false);
    });

    test('handles non-numeric value for N format', () {
      final result = PlaceholderInterpolator.render(
        'Value {val:N2}',
        {'val': 'text'},
        settings,
      );
      expect(result.rendered, 'Value —');
      expect(result.hasIssues, true);
    });
  });

  group('PlaceholderInterpolator - Percent Format', () {
    test('formats percent with P2', () {
      final result = PlaceholderInterpolator.render(
        'Ratio {ratio:P2}',
        {'ratio': 0.35},
        settings,
      );
      expect(result.rendered, 'Ratio 35.00%');
      expect(result.hasIssues, false);
    });

    test('formats percent with P0', () {
      final result = PlaceholderInterpolator.render(
        'Rate {rate:P0}',
        {'rate': 0.75},
        settings,
      );
      expect(result.rendered, 'Rate 75%');
      expect(result.hasIssues, false);
    });

    test('handles values greater than 1', () {
      final result = PlaceholderInterpolator.render(
        'Growth {growth:P2}',
        {'growth': 1.5},
        settings,
      );
      expect(result.rendered, 'Growth 150.00%');
      expect(result.hasIssues, false);
    });
  });

  group('PlaceholderInterpolator - Currency Format', () {
    test('formats currency without currency code', () {
      final result = PlaceholderInterpolator.render(
        'Price {price:C}',
        {'price': 99.99},
        settings,
      );
      expect(result.rendered, 'Price 99.99');
      expect(result.hasIssues, false);
    });

    test('formats currency with currency code', () {
      final settingsWithCurrency = FormSettings(
        validateOn: 'submit',
        decimalPrecision: 2,
        submitButtonText: 'Submit',
        currencyCode: 'EGP',
      );
      
      final result = PlaceholderInterpolator.render(
        'Price {price:C}',
        {'price': 150.50},
        settingsWithCurrency,
      );
      expect(result.rendered, 'Price EGP 150.50');
      expect(result.hasIssues, false);
    });
  });

  group('PlaceholderInterpolator - Complex', () {
    test('handles mixed formats', () {
      final result = PlaceholderInterpolator.render(
        'Average: {avg:N2}, Rate: {rate:P0}, Price: {price:C}',
        {'avg': 30.5, 'rate': 0.85, 'price': 100},
        settings,
      );
      expect(result.rendered, 'Average: 30.50, Rate: 85%, Price: 100.00');
      expect(result.hasIssues, false);
    });

    test('handles partial missing values', () {
      final result = PlaceholderInterpolator.render(
        'a={a}, b={b}, c={c}',
        {'a': 10, 'c': 30},
        settings,
      );
      expect(result.rendered, 'a=10.00, b=—, c=30.00');
      expect(result.hasIssues, false);
    });
  });
}
