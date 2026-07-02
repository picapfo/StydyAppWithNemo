import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_app_with_nemo/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Строим наше приложение
    await tester.pumpWidget(const StudyApp());

    // Проверяем, что на главном экране есть приветствие (Greeting)
    expect(find.textContaining('Доброе'), findsOneWidget);
  });
}
