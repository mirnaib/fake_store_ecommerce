import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_store_ecommerce/main.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MyApp(
        initialRoute: '/home',
        initialThemeMode: ThemeMode.light,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsWidgets);
  });
}