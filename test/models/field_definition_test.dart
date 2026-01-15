import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/field_definition.dart';

void main() {
  group('FieldUI', () {
    test('creates from JSON with all properties', () {
      final json = {
        'hint': 'Enter value',
        'keyboard': 'number',
      };

      final fieldUI = FieldUI.fromJson(json);

      expect(fieldUI.hint, 'Enter value');
      expect(fieldUI.keyboard, 'number');
    });

    test('creates from JSON with missing properties', () {
      final json = <String, dynamic>{};

      final fieldUI = FieldUI.fromJson(json);

      expect(fieldUI.hint, isNull);
      expect(fieldUI.keyboard, isNull);
    });

    test('converts to JSON correctly', () {
      const fieldUI = FieldUI(hint: 'Test hint', keyboard: 'text');

      final json = fieldUI.toJson();

      expect(json['hint'], 'Test hint');
      expect(json['keyboard'], 'text');
    });
  });

  group('FieldConstraints', () {
    test('creates from JSON with numeric constraints', () {
      final json = {
        'min': 0,
        'max': 100,
        'step': 5,
      };

      final constraints = FieldConstraints.fromJson(json);

      expect(constraints.min, 0);
      expect(constraints.max, 100);
      expect(constraints.step, 5);
    });

    test('creates from JSON with string constraints', () {
      final json = {
        'minLength': 3,
        'maxLength': 50,
        'pattern': 'email',
      };

      final constraints = FieldConstraints.fromJson(json);

      expect(constraints.minLength, 3);
      expect(constraints.maxLength, 50);
      expect(constraints.pattern, 'email');
    });

    test('creates from JSON with missing properties', () {
      final json = <String, dynamic>{};

      final constraints = FieldConstraints.fromJson(json);

      expect(constraints.min, isNull);
      expect(constraints.max, isNull);
      expect(constraints.step, isNull);
      expect(constraints.minLength, isNull);
      expect(constraints.maxLength, isNull);
      expect(constraints.pattern, isNull);
    });

    test('converts to JSON correctly', () {
      const constraints = FieldConstraints(
        min: 0,
        max: 1000,
        step: 1,
      );

      final json = constraints.toJson();

      expect(json['min'], 0);
      expect(json['max'], 1000);
      expect(json['step'], 1);
    });
  });

  group('FieldDefinition', () {
    test('creates from JSON with all properties', () {
      final json = {
        'id': 'field1',
        'label': 'Test Field',
        'type': 'number',
        'required': true,
        'ui': {
          'hint': 'Enter number',
          'keyboard': 'number',
        },
        'constraints': {
          'min': 0,
          'max': 100,
        },
      };

      final field = FieldDefinition.fromJson(json);

      expect(field.id, 'field1');
      expect(field.label, 'Test Field');
      expect(field.type, 'number');
      expect(field.required, true);
      expect(field.ui, isNotNull);
      expect(field.ui?.hint, 'Enter number');
      expect(field.constraints, isNotNull);
      expect(field.constraints?.min, 0);
    });

    test('creates from JSON with required=false when not specified', () {
      final json = {
        'id': 'field1',
        'label': 'Test Field',
        'type': 'text',
      };

      final field = FieldDefinition.fromJson(json);

      expect(field.required, false);
    });

    test('throws ArgumentError when id is missing', () {
      final json = {
        'label': 'Test Field',
        'type': 'text',
      };

      expect(
        () => FieldDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when label is missing', () {
      final json = {
        'id': 'field1',
        'type': 'text',
      };

      expect(
        () => FieldDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when type is missing', () {
      final json = {
        'id': 'field1',
        'label': 'Test Field',
      };

      expect(
        () => FieldDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('converts to JSON correctly', () {
      const field = FieldDefinition(
        id: 'test_field',
        label: 'Test Label',
        type: 'number',
        required: true,
        ui: FieldUI(hint: 'Test hint'),
        constraints: FieldConstraints(min: 0, max: 100),
      );

      final json = field.toJson();

      expect(json['id'], 'test_field');
      expect(json['label'], 'Test Label');
      expect(json['type'], 'number');
      expect(json['required'], true);
      expect(json['ui'], isNotNull);
      expect(json['constraints'], isNotNull);
    });
  });
}
