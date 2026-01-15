import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/form_schema_validator.dart';
import 'package:a7sably/models/form_definition.dart';
import 'package:a7sably/models/field_definition.dart';
import 'package:a7sably/models/computed_field.dart';

void main() {
  group('FormSchemaValidator', () {
    test('validates form with duplicate field IDs', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test Form',
        description: '',
        settings: const FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: const [
          FieldDefinition(
            id: 'field1',
            label: 'Field 1',
            type: 'text',
            required: false,
          ),
          FieldDefinition(
            id: 'field1', // Duplicate!
            label: 'Field 2',
            type: 'text',
            required: false,
          ),
        ],
        computed: const [],
        rules: const [],
        resultMessages: const [],
      );

      final issues = FormSchemaValidator.validate(form);

      expect(issues, isNotEmpty);
      expect(
        issues.any((issue) =>
            issue.isError && issue.message.contains('Duplicate field ID')),
        true,
      );
      expect(FormSchemaValidator.hasErrors(issues), true);
    });

    test('validates form with empty formId', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: '', // Empty!
        title: 'Test Form',
        description: '',
        settings: const FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: const [
          FieldDefinition(
            id: 'field1',
            label: 'Field 1',
            type: 'text',
            required: false,
          ),
        ],
        computed: const [],
        rules: const [],
        resultMessages: const [],
      );

      final issues = FormSchemaValidator.validate(form);

      expect(issues, isNotEmpty);
      expect(
        issues.any((issue) =>
            issue.isError && issue.message.contains('Form ID cannot be empty')),
        true,
      );
    });

    test('validates form with computed field depending on non-existent field', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test Form',
        description: '',
        settings: const FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: const [
          FieldDefinition(
            id: 'a',
            label: 'Field A',
            type: 'number',
            required: false,
          ),
        ],
        computed: const [
          ComputedField(
            id: 'result',
            label: 'Result',
            type: 'number',
            dependsOn: ['a', 'nonexistent'], // nonexistent doesn't exist!
            expression: 'a + nonexistent',
          ),
        ],
        rules: const [],
        resultMessages: const [],
      );

      final issues = FormSchemaValidator.validate(form);

      expect(issues, isNotEmpty);
      expect(
        issues.any((issue) =>
            issue.isError && issue.message.contains('non-existent field')),
        true,
      );
    });

    test('validates valid form with no issues', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'valid_form',
        title: 'Valid Form',
        description: 'A valid form',
        settings: const FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: const [
          FieldDefinition(
            id: 'field1',
            label: 'Field 1',
            type: 'text',
            required: false,
          ),
          FieldDefinition(
            id: 'field2',
            label: 'Field 2',
            type: 'number',
            required: true,
          ),
        ],
        computed: const [],
        rules: const [],
        resultMessages: const [],
      );

      final issues = FormSchemaValidator.validate(form);

      expect(issues, isEmpty);
      expect(FormSchemaValidator.hasErrors(issues), false);
    });
  });
}
