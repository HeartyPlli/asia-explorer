import 'package:flutter_test/flutter_test.dart';

import 'package:api_activity/main.dart';

void main() {
  testWidgets('app shows the countries screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Asia Explorer'), findsOneWidget);
  });
}
