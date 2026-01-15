import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/ui/widgets/field_list_item.dart';
import 'package:a7sably/models/field_definition.dart';

void main() {
  group('FieldListItem', () {
    testWidgets('displays field label', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'test_field',
        label: 'Test Field',
        type: 'text',
        required: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Test Field'), findsOneWidget);
    });

    testWidgets('displays field type', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'num_field',
        label: 'Number Field',
        type: 'number',
        required: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('number'), findsOneWidget);
    });

    testWidgets('displays required indicator for required fields',
        (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'required_field',
        label: 'Required Field',
        type: 'text',
        required: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('does not display required indicator for optional fields',
        (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'optional_field',
        label: 'Optional Field',
        type: 'text',
        required: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('displays hint when provided', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'field_with_hint',
        label: 'Field',
        type: 'text',
        required: false,
        ui: FieldUI(hint: 'Enter some text here'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Enter some text here'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('displays range constraints', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'range_field',
        label: 'Range Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 0, max: 100),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Range: 0–100'), findsOneWidget);
    });

    testWidgets('displays step constraint', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'step_field',
        label: 'Step Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(step: 5),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Step: 5'), findsOneWidget);
    });

    testWidgets('displays min constraint only', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'min_field',
        label: 'Min Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(min: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Min: 10'), findsOneWidget);
    });

    testWidgets('displays max constraint only', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'max_field',
        label: 'Max Field',
        type: 'number',
        required: false,
        constraints: FieldConstraints(max: 1000),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Max: 1000'), findsOneWidget);
    });

    testWidgets('displays length constraints', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'length_field',
        label: 'Length Field',
        type: 'text',
        required: false,
        constraints: FieldConstraints(minLength: 3, maxLength: 50),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.text('Length: 3–50'), findsOneWidget);
    });

    testWidgets('renders as a Card', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'card_field',
        label: 'Card Field',
        type: 'text',
        required: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('has InkWell for ripple effect', (WidgetTester tester) async {
      const field = FieldDefinition(
        id: 'inkwell_field',
        label: 'InkWell Field',
        type: 'text',
        required: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FieldListItem(field: field),
          ),
        ),
      );

      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('displays correct icon for different field types',
        (WidgetTester tester) async {
      final fieldTypes = [
        ('number', Icons.numbers),
        ('text', Icons.text_fields),
        ('email', Icons.email_outlined),
        ('phone', Icons.phone_outlined),
        ('date', Icons.calendar_today_outlined),
      ];

      for (final (type, icon) in fieldTypes) {
        final field = FieldDefinition(
          id: 'field_$type',
          label: 'Field',
          type: type,
          required: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FieldListItem(field: field),
            ),
          ),
        );

        expect(find.byIcon(icon), findsOneWidget);
        await tester.pumpAndSettle();
      }
    });
  });
}
