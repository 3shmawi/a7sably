import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/form_definition.dart';

void main() {
  group('Form Parsing', () {
    test('parses average calculator JSON correctly', () {
      // JSON fixture (same as assets/forms/average_calc.json)
      final jsonString = '''
      {
        "schemaVersion": 1,
        "formId": "average_calc_v1",
        "title": "Average Calculator",
        "description": "Enter two numbers to calculate the average.",
        "settings": {
          "validateOn": "submit",
          "decimalPrecision": 2,
          "submitButtonText": "Calculate"
        },
        "fields": [
          {
            "id": "a",
            "label": "First number",
            "type": "number",
            "required": true,
            "ui": {
              "hint": "e.g. 10",
              "keyboard": "number"
            },
            "constraints": {
              "min": 0,
              "max": 1000,
              "step": 1
            }
          },
          {
            "id": "b",
            "label": "Second number",
            "type": "number",
            "required": true,
            "ui": {
              "hint": "e.g. 20",
              "keyboard": "number"
            },
            "constraints": {
              "min": 0,
              "max": 1000,
              "step": 1
            }
          }
        ],
        "computed": [
          {
            "id": "avg",
            "label": "Average",
            "type": "number",
            "dependsOn": ["a", "b"],
            "expression": "(a + b) / 2",
            "ui": {
              "show": true
            }
          }
        ],
        "rules": [
          {
            "id": "sanity_check",
            "when": "a < 0 || b < 0",
            "severity": "error",
            "message": "Numbers cannot be negative."
          }
        ],
        "resultMessages": [
          {
            "id": "ok",
            "when": "avg != null",
            "type": "info",
            "message": "The average is {avg}."
          }
        ]
      }
      ''';

      // Parse JSON
      final json = <String, dynamic>{
        ...Map<String, dynamic>.from(
          // ignore: avoid_dynamic_calls
          const JsonDecoder().convert(jsonString) as Map,
        ),
      };

      final form = FormDefinition.fromJson(json);

      // Assertions
      expect(form.formId, 'average_calc_v1');
      expect(form.title, 'Average Calculator');
      expect(form.schemaVersion, 1);
      
      // Check fields
      expect(form.fields.length, 2);
      expect(form.fields[0].id, 'a');
      expect(form.fields[1].id, 'b');
      expect(form.fields[0].type, 'number');
      expect(form.fields[0].required, true);
      
      // Check computed
      expect(form.computed.length, 1);
      expect(form.computed[0].id, 'avg');
      expect(form.computed[0].dependsOn, ['a', 'b']);
      
      // Check rules
      expect(form.rules.length, 1);
      expect(form.rules[0].id, 'sanity_check');
      
      // Check result messages
      expect(form.resultMessages.length, 1);
      expect(form.resultMessages[0].id, 'ok');
    });

    test('parses form with minimal fields', () {
      final json = {
        'formId': 'minimal',
        'title': 'Minimal Form',
        'settings': {
          'validateOn': 'submit',
          'decimalPrecision': 2,
          'submitButtonText': 'Submit',
        },
        'fields': [
          {
            'id': 'field1',
            'label': 'Field 1',
            'type': 'text',
            'required': false,
          },
        ],
      };

      final form = FormDefinition.fromJson(json);

      expect(form.formId, 'minimal');
      expect(form.fields.length, 1);
      expect(form.computed, isEmpty);
      expect(form.rules, isEmpty);
      expect(form.resultMessages, isEmpty);
    });
  });
}
