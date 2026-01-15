import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/graph/dependency_graph.dart';
import 'package:a7sably/models/form_definition.dart';
import 'package:a7sably/models/field_definition.dart';
import 'package:a7sably/models/computed_field.dart';

void main() {
  group('DependencyGraph - Simple Chain', () {
    test('builds graph for linear dependencies', () {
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
            dependsOn: ['c1'],
            expression: 'c1 + 10',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      expect(graph.computedIds, {'c1', 'c2'});
      expect(graph.inputIds, {'a', 'b'});
      expect(graph.topoOrder, isNotNull);
      expect(graph.topoOrder, ['c1', 'c2']);
      expect(graph.issues, isEmpty);
    });

    test('computes correct topological order', () {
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
            id: 'c3',
            label: 'C3',
            type: 'number',
            dependsOn: ['c1', 'c2'],
            expression: 'c1 + c2',
          ),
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
            dependsOn: ['a'],
            expression: 'a + 10',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      expect(graph.topoOrder, isNotNull);
      // c1 and c2 must come before c3
      final order = graph.topoOrder!;
      expect(order.indexOf('c1') < order.indexOf('c3'), isTrue);
      expect(order.indexOf('c2') < order.indexOf('c3'), isTrue);
    });
  });

  group('DependencyGraph - Cycle Detection', () {
    test('detects simple cycle', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['c2'],
            expression: 'c2 + 1',
          ),
          ComputedField(
            id: 'c2',
            label: 'C2',
            type: 'number',
            dependsOn: ['c1'],
            expression: 'c1 + 1',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      expect(graph.topoOrder, isNull);
      expect(graph.hasErrors, isTrue);
      expect(graph.issues.length, greaterThan(0));
      expect(
        graph.issues.first.message,
        contains('Cycle detected'),
      );
    });

    test('detects three-node cycle', () {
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
        computed: [
          ComputedField(
            id: 'c1',
            label: 'C1',
            type: 'number',
            dependsOn: ['c2'],
            expression: 'c2 + 1',
          ),
          ComputedField(
            id: 'c2',
            label: 'C2',
            type: 'number',
            dependsOn: ['c3'],
            expression: 'c3 + 1',
          ),
          ComputedField(
            id: 'c3',
            label: 'C3',
            type: 'number',
            dependsOn: ['c1'],
            expression: 'c1 + 1',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      expect(graph.topoOrder, isNull);
      expect(graph.hasErrors, isTrue);
      expect(graph.nodesInCycles, {'c1', 'c2', 'c3'});
    });
  });

  group('DependencyGraph - Impact Analysis', () {
    test('finds affected computed by input', () {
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

      final graph = DependencyGraph.build(form);

      final affectedByA = graph.affectedByInput('a');
      expect(affectedByA, {'avg', 'score'});

      final affectedByB = graph.affectedByInput('b');
      expect(affectedByB, {'avg', 'score'});
    });

    test('finds affected computed by computed', () {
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
          ComputedField(
            id: 'c3',
            label: 'C3',
            type: 'number',
            dependsOn: ['c2'],
            expression: 'c2 * 3',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      final affectedByC1 = graph.affectedByComputed('c1');
      expect(affectedByC1, {'c2', 'c3'});

      final affectedByC2 = graph.affectedByComputed('c2');
      expect(affectedByC2, {'c3'});
    });

    test('returns empty set for input with no dependents', () {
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
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      final affectedByB = graph.affectedByInput('b');
      expect(affectedByB, isEmpty);
    });
  });

  group('DependencyGraph - Unknown Dependencies', () {
    test('warns about unknown dependencies', () {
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
            dependsOn: ['a', 'unknown'],
            expression: 'a + unknown',
          ),
        ],
        rules: [],
        resultMessages: [],
      );

      final graph = DependencyGraph.build(form);

      expect(graph.issues.length, greaterThan(0));
      expect(
        graph.issues.first.message,
        contains('unknown'),
      );
    });
  });
}
