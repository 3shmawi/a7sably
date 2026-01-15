import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/form_definition.dart';

void main() {
  group('FormSettings', () {
    test('creates from JSON with all properties', () {
      final json = {
        'validateOn': 'change',
        'decimalPrecision': 3,
        'submitButtonText': 'Calculate Now',
      };

      final settings = FormSettings.fromJson(json);

      expect(settings.validateOn, 'change');
      expect(settings.decimalPrecision, 3);
      expect(settings.submitButtonText, 'Calculate Now');
    });

    test('creates from JSON with default values', () {
      final json = <String, dynamic>{};

      final settings = FormSettings.fromJson(json);

      expect(settings.validateOn, 'submit');
      expect(settings.decimalPrecision, 2);
      expect(settings.submitButtonText, 'Submit');
    });

    test('converts to JSON correctly', () {
      const settings = FormSettings(
        validateOn: 'blur',
        decimalPrecision: 4,
        submitButtonText: 'Process',
      );

      final json = settings.toJson();

      expect(json['validateOn'], 'blur');
      expect(json['decimalPrecision'], 4);
      expect(json['submitButtonText'], 'Process');
    });
  });

  group('FormDefinition', () {
    test('creates from JSON with complete specification', () {
      final json = {
        'schemaVersion': 1,
        'formId': 'test_form',
        'title': 'Test Calculator',
        'description': 'A test form',
        'settings': {
          'validateOn': 'submit',
          'decimalPrecision': 2,
          'submitButtonText': 'Calculate',
        },
        'fields': [
          {
            'id': 'a',
            'label': 'First Number',
            'type': 'number',
            'required': true,
          },
        ],
        'computed': [
          {
            'id': 'result',
            'expression': 'a * 2',
          },
        ],
        'rules': [
          {
            'id': 'check1',
            'when': 'a < 0',
          },
        ],
        'resultMessages': [
          {
            'id': 'msg1',
          },
        ],
      };

      final form = FormDefinition.fromJson(json);

      expect(form.schemaVersion, 1);
      expect(form.formId, 'test_form');
      expect(form.title, 'Test Calculator');
      expect(form.description, 'A test form');
      expect(form.settings.validateOn, 'submit');
      expect(form.fields, hasLength(1));
      expect(form.fields[0].id, 'a');
      expect(form.computed, hasLength(1));
      expect(form.rules, hasLength(1));
      expect(form.resultMessages, hasLength(1));
    });

    test('creates from JSON with minimal properties', () {
      final json = {
        'formId': 'minimal_form',
        'title': 'Minimal Form',
        'settings': {
          'validateOn': 'submit',
          'decimalPrecision': 2,
          'submitButtonText': 'Submit',
        },
        'fields': [
          {
            'id': 'field1',
            'label': 'Field',
            'type': 'text',
            'required': false,
          },
        ],
      };

      final form = FormDefinition.fromJson(json);

      expect(form.schemaVersion, 1); // Default
      expect(form.description, ''); // Default
      expect(form.computed, isEmpty);
      expect(form.rules, isEmpty);
      expect(form.resultMessages, isEmpty);
    });

    test('throws ArgumentError when formId is missing', () {
      final json = {
        'title': 'Test',
        'settings': {},
        'fields': [
          {'id': 'f1', 'label': 'Field', 'type': 'text', 'required': false}
        ],
      };

      expect(
        () => FormDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when title is missing', () {
      final json = {
        'formId': 'test',
        'settings': {},
        'fields': [
          {'id': 'f1', 'label': 'Field', 'type': 'text', 'required': false}
        ],
      };

      expect(
        () => FormDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when settings is missing', () {
      final json = <String, dynamic>{
        'formId': 'test',
        'title': 'Test',
        'fields': [
          <String, dynamic>{'id': 'f1', 'label': 'Field', 'type': 'text', 'required': false}
        ],
      };

      expect(
        () => FormDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when fields is missing', () {
      final json = <String, dynamic>{
        'formId': 'test',
        'title': 'Test',
        'settings': <String, dynamic>{},
      };

      expect(
        () => FormDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when fields is empty', () {
      final json = <String, dynamic>{
        'formId': 'test',
        'title': 'Test',
        'settings': <String, dynamic>{},
        'fields': <Map<String, dynamic>>[],
      };

      expect(
        () => FormDefinition.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('converts to JSON correctly', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test_form',
        title: 'Test',
        description: 'Description',
        settings: const FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
        ),
        fields: const [],
        computed: const [],
        rules: const [],
        resultMessages: const [],
      );

      final json = form.toJson();

      expect(json['schemaVersion'], 1);
      expect(json['formId'], 'test_form');
      expect(json['title'], 'Test');
      expect(json['settings'], isNotNull);
      expect(json['fields'], isList);
      expect(json['computed'], isList);
      expect(json['rules'], isList);
      expect(json['resultMessages'], isList);
    });
  });
}
