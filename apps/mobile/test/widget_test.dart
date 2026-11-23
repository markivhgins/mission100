import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Mission100 basic sanity test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Mission100 Hospital')),
        ),
      ),
    );

    expect(find.text('Mission100 Hospital'), findsOneWidget);
  });
}
