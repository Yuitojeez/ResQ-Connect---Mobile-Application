import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../lib/main.dart';

void main() {
  testWidgets('ResQ Connect smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ResQConnectApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}