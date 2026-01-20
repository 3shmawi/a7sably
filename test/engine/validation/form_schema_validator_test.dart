import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/validation/form_schema_validator.dart';
import 'package:a7sably/engine/validation/validation_error.dart';

void main() {
  group('FormSchemaValidator', () {
    group('Root validation', () {
      test('rejects missing schemaVersion', () {
        final json = {
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('schemaVersion')),
          true,
        );
      });

      test('rejects invalid schemaVersion', () {
        final json = {
          'schemaVersion': 2,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('must be 1')),
          true,
        );
      });

      test('rejects missing formId', () {
        final json = {
          'schemaVersion': 1,
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('formId')),
          true,
        );
      });

      test('rejects empty fields array', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('must not be empty')),
          true,
        );
      });

      test('warns about missing description', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(
          report.warnings.any((e) => e.message.contains('description')),
          true,
        );
      });
    });

    group('Fields validation', () {
      test('rejects invalid field type', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'invalid', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.path.contains('fields[0].type')),
          true,
        );
      });

      test('rejects duplicate field IDs', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false},
            {'id': 'a', 'label': 'B', 'type': 'text', 'required': false},
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('Duplicate')),
          true,
        );
      });

      test('rejects invalid ID pattern', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': '123invalid', 'label': 'A', 'type': 'number', 'required': false}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('pattern')),
          true,
        );
      });

      test('validates number constraints', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {
              'id': 'a',
              'label': 'A',
              'type': 'number',
              'required': false,
              'constraints': {'min': 10, 'max': 5}
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('min cannot be greater')),
          true,
        );
      });
    });

    group('Computed validation', () {
      test('rejects computed with missing dependsOn', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'computed': [
            {
              'id': 'b',
              'label': 'B',
              'type': 'number',
              'expression': 'a * 2'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('dependsOn')),
          true,
        );
      });

      test('rejects computed with unknown dependency', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'computed': [
            {
              'id': 'b',
              'label': 'B',
              'type': 'number',
              'dependsOn': ['x'],
              'expression': 'x * 2'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('does not exist')),
          true,
        );
      });

      test('rejects duplicate ID across fields and computed', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'description': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'computed': [
            {
              'id': 'a',
              'label': 'A Computed',
              'type': 'number',
              'dependsOn': [],
              'expression': 'a * 2'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('globally unique')),
          true,
        );
      });

      test('detects dependency cycles', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'description': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'computed': [
            {
              'id': 'b',
              'label': 'B',
              'type': 'number',
              'dependsOn': ['c'],
              'expression': 'c + 1'
            },
            {
              'id': 'c',
              'label': 'C',
              'type': 'number',
              'dependsOn': ['b'],
              'expression': 'b + 1'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.toLowerCase().contains('cycle')),
          true,
        );
      });
    });

    group('Rules validation', () {
      test('rejects rule with invalid severity', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'rules': [
            {
              'id': 'rule1',
              'when': 'a > 10',
              'severity': 'critical',
              'message': 'Too high'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.path.contains('severity')),
          true,
        );
      });

      test('rejects rule with unknown targetFieldId', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'rules': [
            {
              'id': 'rule1',
              'when': 'a > 10',
              'severity': 'error',
              'message': 'Too high',
              'targetFieldId': 'unknown'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('does not exist')),
          true,
        );
      });
    });

    group('Result messages validation', () {
      test('rejects result with invalid type', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'resultMessages': [
            {
              'id': 'result1',
              'when': 'a > 10',
              'type': 'invalid',
              'message': 'Result'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.path.contains('type')),
          true,
        );
      });

      test('warns about unknown placeholders', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'resultMessages': [
            {
              'id': 'result1',
              'when': 'a > 10',
              'type': 'info',
              'message': 'Value is {unknown_field}'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(
          report.warnings.any((e) => e.message.contains('Placeholder')),
          true,
        );
      });
    });

    group('Expression validation', () {
      test('rejects invalid expressions in strict mode', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test',
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': false}
          ],
          'computed': [
            {
              'id': 'b',
              'label': 'B',
              'type': 'number',
              'dependsOn': ['a'],
              'expression': 'a +++ 2' // invalid syntax
            }
          ],
        };

        final report = FormSchemaValidator.validate(json, strict: true);

        expect(report.isValid, false);
        expect(
          report.errors.any((e) => e.message.contains('Invalid expression')),
          true,
        );
      });
    });

    group('Valid schemas', () {
      test('accepts valid minimal schema', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Test Calculator',
          'description': 'A test',
          'fields': [
            {'id': 'a', 'label': 'Value A', 'type': 'number', 'required': true}
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, true);
        expect(report.stats['fields'], 1);
      });

      test('accepts valid complex schema', () {
        final json = {
          'schemaVersion': 1,
          'formId': 'test',
          'title': 'Complex Calculator',
          'description': 'A complex test',
          'settings': {
            'validateOn': 'submit',
            'decimalPrecision': 2,
            'submitButtonText': 'Calculate',
          },
          'fields': [
            {'id': 'a', 'label': 'A', 'type': 'number', 'required': true},
            {'id': 'b', 'label': 'B', 'type': 'number', 'required': true},
          ],
          'computed': [
            {
              'id': 'sum',
              'label': 'Sum',
              'type': 'number',
              'dependsOn': ['a', 'b'],
              'expression': 'a + b'
            }
          ],
          'rules': [
            {
              'id': 'rule1',
              'when': 'sum > 100',
              'severity': 'warning',
              'message': 'Sum is large'
            }
          ],
          'resultMessages': [
            {
              'id': 'result1',
              'when': 'sum < 50',
              'type': 'success',
              'message': 'Sum is {sum}'
            }
          ],
        };

        final report = FormSchemaValidator.validate(json);

        expect(report.isValid, true);
        expect(report.stats['fields'], 2);
        expect(report.stats['computed'], 1);
        expect(report.stats['rules'], 1);
        expect(report.stats['resultMessages'], 1);
      });
    });
  });
}
