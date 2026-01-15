import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/rule_definition.dart';

void main() {
  group('RuleDefinition', () {
    test('creates from JSON with all properties', () {
      final json = {
        'id': 'positive_check',
        'when': 'value < 0',
        'severity': 'error',
        'message': 'Value must be positive',
      };

      final rule = RuleDefinition.fromJson(json);

      expect(rule.id, 'positive_check');
      expect(rule.when, 'value < 0');
      expect(rule.severity, 'error');
      expect(rule.message, 'Value must be positive');
    });

    test('creates from JSON with default severity', () {
      final json = {
        'id': 'check1',
        'when': 'a > b',
      };

      final rule = RuleDefinition.fromJson(json);

      expect(rule.id, 'check1');
      expect(rule.severity, 'error');
      expect(rule.message, '');
    });

    test('throws ArgumentError when id is missing', () {
      final json = {
        'when': 'value < 0',
      };

      expect(
        () => RuleDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when when is missing', () {
      final json = {
        'id': 'rule1',
      };

      expect(
        () => RuleDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('converts to JSON correctly', () {
      const rule = RuleDefinition(
        id: 'range_check',
        when: 'value < 0 || value > 100',
        severity: 'warning',
        message: 'Value should be between 0 and 100',
      );

      final json = rule.toJson();

      expect(json['id'], 'range_check');
      expect(json['when'], 'value < 0 || value > 100');
      expect(json['severity'], 'warning');
      expect(json['message'], 'Value should be between 0 and 100');
    });
  });
}
