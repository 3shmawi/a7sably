// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:a7sably/main.dart';
import 'package:a7sably/ui/screens/form_runner_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('A7sablyApp', () {
    testWidgets('builds without errors', (WidgetTester tester) async {
      await tester.pumpWidget(const A7sablyApp());

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('uses FormRunnerScreen as home', (WidgetTester tester) async {
      await tester.pumpWidget(const A7sablyApp());

      expect(find.byType(FormRunnerScreen), findsOneWidget);
    });

    testWidgets('has correct app title', (WidgetTester tester) async {
      await tester.pumpWidget(const A7sablyApp());

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.title, 'A7sably - Calculation Engine');
    });

    testWidgets('has Material 3 theme configured', (WidgetTester tester) async {
      await tester.pumpWidget(const A7sablyApp());

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.theme, isNotNull);
      expect(app.darkTheme, isNotNull);
      expect(app.themeMode, ThemeMode.system);
    });

    testWidgets('does not show debug banner', (WidgetTester tester) async {
      await tester.pumpWidget(const A7sablyApp());

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.debugShowCheckedModeBanner, false);
    });
  });
}
