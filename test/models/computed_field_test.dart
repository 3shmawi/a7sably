import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/computed_field.dart';

void main() {
  group('ComputedField', () {
    test('creates from JSON with all properties', () {
      final json = {
        'id': 'avg',
        'label': 'Average',
        'type': 'number',
        'dependsOn': ['a', 'b'],
        'expression': '(a + b) / 2',
        'ui': {'show': true},
      };

      final computed = ComputedField.fromJson(json);

      expect(computed.id, 'avg');
      expect(computed.label, 'Average');
      expect(computed.type, 'number');
      expect(computed.dependsOn, ['a', 'b']);
      expect(computed.expression, '(a + b) / 2');
      expect(computed.ui, isNotNull);
      expect(computed.ui!['show'], true);
    });

    test('creates from JSON with minimal properties', () {
      final json = {
        'id': 'result',
        'expression': 'a * 2',
      };

      final computed = ComputedField.fromJson(json);

      expect(computed.id, 'result');
      expect(computed.label, '');
      expect(computed.type, 'number');
      expect(computed.dependsOn, isEmpty);
      expect(computed.expression, 'a * 2');
      expect(computed.ui, isNull);
    });

    test('throws ArgumentError when id is missing', () {
      final json = {
        'expression': 'a + b',
      };

      expect(
        () => ComputedField.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when id is empty', () {
      final json = {
        'id': '',
        'expression': 'a + b',
      };

      expect(
        () => ComputedField.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when expression is missing', () {
      final json = {
        'id': 'result',
      };

      expect(
        () => ComputedField.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('converts to JSON correctly', () {
      const computed = ComputedField(
        id: 'total',
        label: 'Total',
        type: 'number',
        dependsOn: ['price', 'quantity'],
        expression: 'price * quantity',
        ui: {'decimals': 2},
      );

      final json = computed.toJson();

      expect(json['id'], 'total');
      expect(json['label'], 'Total');
      expect(json['type'], 'number');
      expect(json['dependsOn'], ['price', 'quantity']);
      expect(json['expression'], 'price * quantity');
      expect(json['ui'], {'decimals': 2});
    });
  });
}
