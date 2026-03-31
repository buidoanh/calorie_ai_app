import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calorie_app/main.dart';

void main() {
  testWidgets('App load test', (WidgetTester tester) async {
    // Chỉ cần kiểm tra xem ứng dụng có thể khởi chạy mà không bị crash hay không
    await tester.pumpWidget(const CalorieAIApp());

    // Vì SplashScreen có delay, chúng ta kiểm tra sự tồn tại của root widget
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
