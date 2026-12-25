import 'package:flutter_test/flutter_test.dart';

import 'package:ruang_kata/main.dart';

void main() {
  testWidgets('App renders RuangKata title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('RuangKata'), findsOneWidget);
  });
}
