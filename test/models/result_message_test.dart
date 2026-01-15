import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/models/result_message.dart';

void main() {
  group('ResultMessage', () {
    test('creates from JSON with all properties', () {
      final json = {
        'id': 'success_msg',
        'when': 'result != null',
        'type': 'success',
        'message': 'Calculation complete: {result}',
      };

      final message = ResultMessage.fromJson(json);

      expect(message.id, 'success_msg');
      expect(message.when, 'result != null');
      expect(message.type, 'success');
      expect(message.message, 'Calculation complete: {result}');
    });

    test('creates from JSON with default values', () {
      final json = {
        'id': 'msg1',
      };

      final message = ResultMessage.fromJson(json);

      expect(message.id, 'msg1');
      expect(message.when, '');
      expect(message.type, 'info');
      expect(message.message, '');
    });

    test('throws ArgumentError when id is missing', () {
      final json = {
        'message': 'Test message',
      };

      expect(
        () => ResultMessage.fromJson(json),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('converts to JSON correctly', () {
      const message = ResultMessage(
        id: 'error_msg',
        when: 'error != null',
        type: 'error',
        message: 'An error occurred: {error}',
      );

      final json = message.toJson();

      expect(json['id'], 'error_msg');
      expect(json['when'], 'error != null');
      expect(json['type'], 'error');
      expect(json['message'], 'An error occurred: {error}');
    });
  });
}
