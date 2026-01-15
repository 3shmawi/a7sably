import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/rules/rule_engine.dart';
import 'package:a7sably/models/form_definition.dart';
import 'package:a7sably/models/field_definition.dart';
import 'package:a7sably/models/rule_definition.dart';

void main() {
  group('RuleEngine - Simple Rules', () {
    test('triggers rule when condition is true', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
          FieldDefinition(id: 'b', label: 'B', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'rule1',
            when: 'a > b',
            severity: 'error',
            message: 'A must not be greater than B',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': 10, 'b': 5};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules.length, 1);
      expect(evaluation.triggeredRules.first.id, 'rule1');
      expect(evaluation.triggeredRules.first.severity, 'error');
    });

    test('does not trigger rule when condition is false', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
          FieldDefinition(id: 'b', label: 'B', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'rule1',
            when: 'a > b',
            severity: 'error',
            message: 'A must not be greater than B',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': 5, 'b': 10};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules, isEmpty);
    });
  });

  group('RuleEngine - Severity Levels', () {
    test('categorizes rules by severity', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'error_rule',
            when: 'a < 0',
            severity: 'error',
            message: 'Must be positive',
          ),
          RuleDefinition(
            id: 'warning_rule',
            when: 'a > 100',
            severity: 'warning',
            message: 'Value is high',
          ),
          RuleDefinition(
            id: 'info_rule',
            when: 'a == 50',
            severity: 'info',
            message: 'Halfway there',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': -5};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.errors.length, 1);
      expect(evaluation.hasErrors, true);
    });
  });

  group('RuleEngine - Field Targeting', () {
    test('attaches rule to specific field', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'rule1',
            when: 'a < 0',
            severity: 'error',
            message: 'Cannot be negative',
            targetFieldId: 'a',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': -5};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules.length, 1);
      expect(evaluation.triggeredRules.first.targetFieldId, 'a');
      expect(evaluation.fieldTargetedRules.length, 1);
      expect(evaluation.globalRules, isEmpty);
    });
  });

  group('RuleEngine - Null Safety', () {
    test('missing variable makes rule false', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'rule1',
            when: 'a > 5',
            severity: 'error',
            message: 'Error',
          ),
        ],
        resultMessages: [],
      );

      final values = <String, dynamic>{};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules, isEmpty);
    });

    test('null variable makes comparison false', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'rule1',
            when: 'a > 5',
            severity: 'error',
            message: 'Error',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': null};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules, isEmpty);
    });
  });

  group('RuleEngine - Complex Rules', () {
    test('rule with computed values', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: [
          FieldDefinition(id: 'a', label: 'A', type: 'number', required: false),
          FieldDefinition(id: 'b', label: 'B', type: 'number', required: false),
        ],
        computed: [],
        rules: [
          RuleDefinition(
            id: 'sanity_check',
            when: '(a >= 0 && b >= 0) && avg != null',
            severity: 'error',
            message: 'Sanity check failed',
          ),
        ],
        resultMessages: [],
      );

      final values = {'a': 10, 'b': 20, 'avg': 15};
      final evaluation = RuleEngine.evaluate(form: form, values: values);

      expect(evaluation.triggeredRules.length, 1);
    });
  });
}
