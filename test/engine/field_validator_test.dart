import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/field_validator.dart';
import 'package:a7sably/models/field_definition.dart';

void main() {
  group('FieldValidator - Required', () {
    test('required number field with null value returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: true,
      );

      final error = FieldValidator.validate(field, null);
      expect(error, isNotNull);
      expect(error, contains('required'));
    });

    test('required text field with empty string returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: true,
      );

      final error = FieldValidator.validate(field, '');
      expect(error, isNotNull);
      expect(error, contains('required'));
    });

    test('optional field with null value is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
      );

      final error = FieldValidator.validate(field, null);
      expect(error, isNull);
    });
  });

  group('FieldValidator - Number Constraints', () {
    test('number below min returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 10, max: 100),
      );

      final error = FieldValidator.validate(field, 5);
      expect(error, isNotNull);
      expect(error, contains('10'));
    });

    test('number above max returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 10, max: 100),
      );

      final error = FieldValidator.validate(field, 150);
      expect(error, isNotNull);
      expect(error, contains('100'));
    });

    test('number within range is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 10, max: 100),
      );

      final error = FieldValidator.validate(field, 50);
      expect(error, isNull);
    });

    test('number not matching step returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 0, step: 5),
      );

      final error = FieldValidator.validate(field, 7);
      expect(error, isNotNull);
      expect(error, contains('multiple'));
    });

    test('number matching step is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 0, step: 5),
      );

      final error = FieldValidator.validate(field, 15);
      expect(error, isNull);
    });
  });

  group('FieldValidator - Text Constraints', () {
    test('text shorter than minLength returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(minLength: 5),
      );

      final error = FieldValidator.validate(field, 'abc');
      expect(error, isNotNull);
      expect(error, contains('5'));
    });

    test('text longer than maxLength returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(maxLength: 10),
      );

      final error = FieldValidator.validate(field, 'this is a very long text');
      expect(error, isNotNull);
      expect(error, contains('10'));
    });

    test('text within length constraints is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(minLength: 3, maxLength: 10),
      );

      final error = FieldValidator.validate(field, 'hello');
      expect(error, isNull);
    });

    test('text not matching pattern returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(pattern: r'^\d{3}$'), // 3 digits
      );

      final error = FieldValidator.validate(field, 'abc');
      expect(error, isNotNull);
      expect(error, contains('format'));
    });

    test('text matching pattern is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(pattern: r'^\d{3}$'), // 3 digits
      );

      final error = FieldValidator.validate(field, '123');
      expect(error, isNull);
    });

    test('invalid regex pattern returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(pattern: '[invalid(regex'),
      );

      final error = FieldValidator.validate(field, 'test');
      expect(error, isNotNull);
      expect(error, contains('pattern'));
    });
  });

  group('FieldValidator - Select Constraints', () {
    test('required select with null value returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'select',
        required: true,
        options: [
          FieldOption(label: 'Option 1', value: 'opt1'),
          FieldOption(label: 'Option 2', value: 'opt2'),
        ],
      );

      final error = FieldValidator.validate(field, null);
      expect(error, isNotNull);
      expect(error, contains('required'));
    });

    test('select with invalid value returns error', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'select',
        required: false,
        options: [
          FieldOption(label: 'Option 1', value: 'opt1'),
          FieldOption(label: 'Option 2', value: 'opt2'),
        ],
      );

      final error = FieldValidator.validate(field, 'invalid');
      expect(error, isNotNull);
      expect(error, contains('Invalid selection'));
    });

    test('select with valid value is valid', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'select',
        required: false,
        options: [
          FieldOption(label: 'Option 1', value: 'opt1'),
          FieldOption(label: 'Option 2', value: 'opt2'),
        ],
      );

      final error = FieldValidator.validate(field, 'opt1');
      expect(error, isNull);
    });
  });

  group('FieldValidator - Unknown Types', () {
    test('unknown field type is valid (lenient policy)', () {
      final field = FieldDefinition(
        id: 'test',
        label: 'Test Field',
        type: 'unknown',
        required: false,
      );

      final error = FieldValidator.validate(field, 'anything');
      expect(error, isNull);
    });
  });
}
