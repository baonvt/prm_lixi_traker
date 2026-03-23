import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lixi_manage/main.dart';

void main() {
  testWidgets('App khởi động được', (WidgetTester tester) async {
    await tester.pumpWidget(const LixiApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
