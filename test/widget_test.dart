import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/main.dart';

void main() {
  testWidgets('Food App title test', (WidgetTester tester) async {
    await tester.pumpWidget(const FoodApp());

    expect(find.text('Food App'), findsOneWidget);
    expect(find.text('Search meals...'), findsOneWidget);
  });
}
