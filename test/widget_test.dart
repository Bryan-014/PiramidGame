import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MaterialApp renders a basic screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('PiramidGame'))),
    );
    expect(find.text('PiramidGame'), findsOneWidget);
  });
}
