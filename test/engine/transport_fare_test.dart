import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/expression/evaluator.dart';

void main() {
  group('Transport Fare Calculations', () {
    test('shortage calculation with ternary', () {
      // shortage_amount = difference < 0 ? (0 - difference) : 0
      final values = {
        'difference': -20.0,
      };
      
      final result = ExpressionEvaluator.evaluate(
        'difference < 0 ? (0 - difference) : 0',
        values,
      );
      
      expect(result, closeTo(20, 0.001));
    });

    test('missing people equivalent with ternary', () {
      // missing_people_equivalent = difference < 0 ? (shortage_amount / fare_price) : 0
      final values = {
        'difference': -20.0,
        'shortage_amount': 20.0,
        'fare_price': 2.5,
      };
      
      final result = ExpressionEvaluator.evaluate(
        'difference < 0 ? (shortage_amount / fare_price) : 0',
        values,
      );
      
      expect(result, closeTo(8, 0.001));
    });

    test('full transport fare scenario - shortage', () {
      // Inputs
      final farePrice = 2.5;
      final passengersCount = 12.0;
      final collectedAmount = 10.0;
      
      // Computed
      final expectedTotal = farePrice * passengersCount; // 30
      final difference = collectedAmount - expectedTotal; // -20
      final shortageAmount = difference < 0 ? (0 - difference) : 0; // 20
      final missingPeopleEquivalent = difference < 0 ? (shortageAmount / farePrice) : 0; // 8
      final paidPeopleEquivalent = passengersCount - missingPeopleEquivalent; // 4
      
      expect(expectedTotal, closeTo(30, 0.001));
      expect(difference, closeTo(-20, 0.001));
      expect(shortageAmount, closeTo(20, 0.001));
      expect(missingPeopleEquivalent, closeTo(8, 0.001));
      expect(paidPeopleEquivalent, closeTo(4, 0.001));
    });

    test('full transport fare scenario - exact match', () {
      final farePrice = 2.5;
      final passengersCount = 12.0;
      final collectedAmount = 30.0;
      
      final expectedTotal = farePrice * passengersCount; // 30
      final difference = collectedAmount - expectedTotal; // 0
      final shortageAmount = difference < 0 ? (0 - difference) : 0; // 0
      final missingPeopleEquivalent = difference < 0 ? (shortageAmount / farePrice) : 0; // 0
      final paidPeopleEquivalent = passengersCount - missingPeopleEquivalent; // 12
      
      expect(expectedTotal, closeTo(30, 0.001));
      expect(difference, closeTo(0, 0.001));
      expect(shortageAmount, closeTo(0, 0.001));
      expect(missingPeopleEquivalent, closeTo(0, 0.001));
      expect(paidPeopleEquivalent, closeTo(12, 0.001));
    });

    test('full transport fare scenario - surplus', () {
      final farePrice = 2.5;
      final passengersCount = 12.0;
      final collectedAmount = 40.0;
      
      final expectedTotal = farePrice * passengersCount; // 30
      final difference = collectedAmount - expectedTotal; // 10
      final shortageAmount = difference < 0 ? (0 - difference) : 0; // 0 (no shortage)
      final missingPeopleEquivalent = difference < 0 ? (shortageAmount / farePrice) : 0; // 0
      final paidPeopleEquivalent = passengersCount - missingPeopleEquivalent; // 12
      
      expect(expectedTotal, closeTo(30, 0.001));
      expect(difference, closeTo(10, 0.001));
      expect(shortageAmount, closeTo(0, 0.001));
      expect(missingPeopleEquivalent, closeTo(0, 0.001));
      expect(paidPeopleEquivalent, closeTo(12, 0.001));
    });
  });
}
