import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/results/result_engine.dart';
import 'package:a7sably/models/form_definition.dart';
import 'package:a7sably/models/field_definition.dart';
import 'package:a7sably/models/result_message.dart';

void main() {
  group('ResultEngine - Basic Evaluation', () {
    test('triggers message when condition is true', () {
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
          FieldDefinition(id: 'avg', label: 'Avg', type: 'number', required: false),
        ],
        computed: [],
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'ok',
            when: 'avg != null',
            type: 'success',
            message: 'The average is {avg}.',
          ),
        ],
      );

      final values = {'avg': 30};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.outputs.length, 1);
      expect(evaluation.outputs.first.type, 'success');
      expect(evaluation.outputs.first.renderedMessage, 'The average is 30.00.');
    });

    test('does not trigger message when condition is false', () {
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
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'ok',
            when: 'avg > 50',
            type: 'success',
            message: 'High average!',
          ),
        ],
      );

      final values = {'avg': 30};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.outputs, isEmpty);
    });
  });

  group('ResultEngine - Strategy firstMatch', () {
    test('returns only first matching message', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
          resultStrategy: 'firstMatch',
        ),
        fields: [],
        computed: [],
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'msg1',
            when: 'true',
            type: 'info',
            message: 'First message',
          ),
          ResultMessage(
            id: 'msg2',
            when: 'true',
            type: 'info',
            message: 'Second message',
          ),
        ],
      );

      final values = <String, dynamic>{};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.outputs.length, 1);
      expect(evaluation.outputs.first.id, 'msg1');
    });
  });

  group('ResultEngine - Strategy allMatches', () {
    test('returns all matching messages', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
          resultStrategy: 'allMatches',
        ),
        fields: [],
        computed: [],
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'msg1',
            when: 'true',
            type: 'info',
            message: 'First message',
          ),
          ResultMessage(
            id: 'msg2',
            when: 'true',
            type: 'info',
            message: 'Second message',
          ),
        ],
      );

      final values = <String, dynamic>{};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.outputs.length, 2);
      expect(evaluation.outputs[0].id, 'msg1');
      expect(evaluation.outputs[1].id, 'msg2');
    });
  });

  group('ResultEngine - Priority Ordering', () {
    test('sorts messages by priority', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
          resultStrategy: 'allMatches',
        ),
        fields: [],
        computed: [],
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'low',
            when: 'true',
            type: 'info',
            message: 'Low priority',
            priority: 10,
          ),
          ResultMessage(
            id: 'high',
            when: 'true',
            type: 'info',
            message: 'High priority',
            priority: 1,
          ),
          ResultMessage(
            id: 'medium',
            when: 'true',
            type: 'info',
            message: 'Medium priority',
            priority: 5,
          ),
        ],
      );

      final values = <String, dynamic>{};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.outputs.length, 3);
      expect(evaluation.outputs[0].id, 'high');
      expect(evaluation.outputs[1].id, 'medium');
      expect(evaluation.outputs[2].id, 'low');
    });
  });

  group('ResultEngine - Blocked Submit', () {
    test('skips messages when blocked unless showWhenBlocked', () {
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
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'normal',
            when: 'true',
            type: 'info',
            message: 'Normal message',
          ),
          ResultMessage(
            id: 'blocked_ok',
            when: 'true',
            type: 'info',
            message: 'Shows when blocked',
            showWhenBlocked: true,
          ),
        ],
      );

      final values = <String, dynamic>{};
      final evaluation = ResultEngine.evaluate(
        form: form,
        values: values,
        isBlocked: true,
      );

      expect(evaluation.outputs.length, 1);
      expect(evaluation.outputs.first.id, 'blocked_ok');
    });
  });

  group('ResultEngine - Message Types', () {
    test('categorizes outputs by type', () {
      final form = FormDefinition(
        schemaVersion: 1,
        formId: 'test',
        title: 'Test',
        description: 'Test',
        settings: FormSettings(
          validateOn: 'submit',
          decimalPrecision: 2,
          submitButtonText: 'Submit',
          resultStrategy: 'allMatches',
        ),
        fields: [],
        computed: [],
        rules: [],
        resultMessages: [
          ResultMessage(
            id: 'success_msg',
            when: 'true',
            type: 'success',
            message: 'Success',
          ),
          ResultMessage(
            id: 'info_msg',
            when: 'true',
            type: 'info',
            message: 'Info',
          ),
          ResultMessage(
            id: 'warning_msg',
            when: 'true',
            type: 'warning',
            message: 'Warning',
          ),
        ],
      );

      final values = <String, dynamic>{};
      final evaluation = ResultEngine.evaluate(form: form, values: values);

      expect(evaluation.successOutputs.length, 1);
      expect(evaluation.infoOutputs.length, 1);
      expect(evaluation.warningOutputs.length, 1);
    });
  });
}
