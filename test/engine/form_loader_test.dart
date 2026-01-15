import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/form_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FormLoader', () {
    test('loads valid form from assets', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      expect(form, isNotNull);
      expect(form.formId, 'average_calc_v1');
      expect(form.title, 'Average Calculator');
      expect(form.fields, hasLength(2));
      expect(form.fields[0].id, 'a');
      expect(form.fields[1].id, 'b');
      expect(form.computed, hasLength(1));
      expect(form.computed[0].id, 'avg');
      expect(form.rules, hasLength(1));
      expect(form.resultMessages, hasLength(1));
    });

    test('throws exception for non-existent asset', () async {
      expect(
        () => FormLoader.loadForm('assets/forms/nonexistent.json'),
        throwsA(isA<Exception>()),
      );
    });

    test('loaded form has correct settings', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      expect(form.settings.validateOn, 'submit');
      expect(form.settings.decimalPrecision, 2);
      expect(form.settings.submitButtonText, 'Calculate');
    });

    test('loaded form fields have correct properties', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      final firstField = form.fields[0];
      expect(firstField.id, 'a');
      expect(firstField.label, 'First number');
      expect(firstField.type, 'number');
      expect(firstField.required, true);
      expect(firstField.ui, isNotNull);
      expect(firstField.ui?.hint, 'e.g. 10');
      expect(firstField.ui?.keyboard, 'number');
      expect(firstField.constraints, isNotNull);
      expect(firstField.constraints?.min, 0);
      expect(firstField.constraints?.max, 1000);
      expect(firstField.constraints?.step, 1);
    });

    test('loaded form computed fields have correct properties', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      final computed = form.computed[0];
      expect(computed.id, 'avg');
      expect(computed.label, 'Average');
      expect(computed.type, 'number');
      expect(computed.dependsOn, ['a', 'b']);
      expect(computed.expression, '(a + b) / 2');
      expect(computed.ui, isNotNull);
      expect(computed.ui!['show'], true);
    });

    test('loaded form rules have correct properties', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      final rule = form.rules[0];
      expect(rule.id, 'sanity_check');
      expect(rule.when, 'a < 0 || b < 0');
      expect(rule.severity, 'error');
      expect(rule.message, 'Numbers cannot be negative.');
    });

    test('loaded form result messages have correct properties', () async {
      final form = await FormLoader.loadForm('assets/forms/average_calc.json');

      final message = form.resultMessages[0];
      expect(message.id, 'ok');
      expect(message.when, 'avg != null');
      expect(message.type, 'info');
      expect(message.message, 'The average is {avg}.');
    });
  });
}
