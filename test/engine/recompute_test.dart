import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/computed_recalculator.dart';
import 'package:a7sably/models/form_definition.dart';
import 'package:a7sably/models/field_definition.dart';
import 'package:a7sably/models/computed_field.dart';

void main() {
  group('ComputedRecalculator - Basic Computation', () {
    test('computes single computed field', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['a'],
            expression: 'a * 2',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': 10, 'c1': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['c1'],
        targets: {'c1'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['c1'], 20.0);
      expect(result.errors['c1'], isNull);
    });

    test('computes chain of computed fields', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['a'],
            expression: 'a * 2',
          ),
          ComputedField(
            id: 'c2',
            label: 'C2',
            type: 'number',
            dependsOn: ['c1'],
            expression: 'c1 + 10',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': 5, 'c1': null, 'c2': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['c1', 'c2'],
        targets: {'c1', 'c2'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['c1'], 10.0);
      expect(result.values['c2'], 20.0);
      expect(result.errors['c1'], isNull);
      expect(result.errors['c2'], isNull);
    });
  });

  group('ComputedRecalculator - Average Calculator', () {
    test('computes average correctly', () {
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
        computed: [
          ComputedField(
            id: 'avg',
            label: 'Average',
            type: 'number',
            dependsOn: ['a', 'b'],
            expression: '(a + b) / 2',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': 50, 'b': 10, 'avg': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['avg'],
        targets: {'avg'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['avg'], 30.0);
      expect(result.errors['avg'], isNull);
    });

    test('computes average with score', () {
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
        computed: [
          ComputedField(
            id: 'avg',
            label: 'Average',
            type: 'number',
            dependsOn: ['a', 'b'],
            expression: '(a + b) / 2',
          ),
          ComputedField(
            id: 'score',
            label: 'Score',
            type: 'number',
            dependsOn: ['avg'],
            expression: 'avg * 2',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': 50, 'b': 10, 'avg': null, 'score': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['avg', 'score'],
        targets: {'avg', 'score'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['avg'], 30.0);
      expect(result.values['score'], 60.0);
    });
  });

  group('ComputedRecalculator - Null Handling', () {
    test('returns null when dependency is null', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['a'],
            expression: 'a * 2',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': null, 'c1': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['c1'],
        targets: {'c1'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['c1'], isNull);
      expect(result.errors['c1'], isNull); // Not an error, just null
    });
  });

  group('ComputedRecalculator - Incremental Recompute', () {
    test('recomputes only affected fields', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['a'],
            expression: 'a * 2',
          ),
          ComputedField(
            id: 'c2',
            label: 'C2',
            type: 'number',
            dependsOn: ['b'],
            expression: 'b * 3',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{
        'a': 10,
        'b': 20,
        'c1': 20.0, // Already computed
        'c2': 60.0, // Already computed
      };
      
      // Only recompute c1 (affected by a)
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['c1', 'c2'],
        targets: {'c1'}, // Only c1
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['c1'], 20.0); // Recomputed
      expect(result.values['c2'], 60.0); // Unchanged
    });
  });

  group('ComputedRecalculator - Decimal Precision', () {
    test('applies decimal precision', () {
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
        computed: [
          ComputedField(
            id: 'avg',
            label: 'Average',
            type: 'number',
            dependsOn: ['a', 'b'],
            expression: '(a + b) / 2',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final values = <String, dynamic>{'a': 10, 'b': 15, 'avg': null};
      
      final result = ComputedRecalculator.recompute(
        form: form,
        topoOrder: ['avg'],
        targets: {'avg'},
        values: values,
        decimalPrecision: 2,
      );

      expect(result.values['avg'], 12.5);
    });
  });
}
