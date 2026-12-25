import 'package:cozycore/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty-state component renders its message', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Empty(
          icon: Icons.book,
          title: 'A quiet shelf',
          sub: 'Your books will appear here.',
        ),
      ),
    ));
    expect(find.text('A quiet shelf'), findsOneWidget);
    expect(find.text('Your books will appear here.'), findsOneWidget);
  });
}
