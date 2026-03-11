// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:vertical_carousel_example/main.dart';

void main() {
  testWidgets('Example app loads with carousel selector',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VerticalCarouselExampleApp());

    // Verify the selector page is shown
    expect(find.text('VerticalCarousel Examples'), findsOneWidget);
    expect(find.text('1) Simple list carousel'), findsOneWidget);
    expect(find.text('2) Bills carousel'), findsOneWidget);
    expect(find.text('3) Products carousel'), findsOneWidget);
    expect(find.text('4) Image carousel'), findsOneWidget);
    expect(find.text('5) Mixed content carousel'), findsOneWidget);
  });

  testWidgets('Simple carousel example loads', (WidgetTester tester) async {
    await tester.pumpWidget(const VerticalCarouselExampleApp());

    // Tap on the simple list example
    await tester.tap(find.text('1) Simple list carousel'));
    await tester.pumpAndSettle();

    // Verify the example loaded
    expect(find.text('Simple List'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
  });
}
