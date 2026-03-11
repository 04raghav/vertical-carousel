import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_carousel/vertical_carousel.dart';

void main() {
  group('CarouselConfig', () {
    test('copyWith overrides selected fields', () {
      const base = CarouselConfig();
      final updated = base.copyWith(cardHeight: 220, visibleCardCount: 5);

      expect(updated.cardHeight, 220);
      expect(updated.visibleCardCount, 5);
      expect(updated.stackOffset, base.stackOffset);
    });
  });

  group('VerticalCarousel', () {
    testWidgets('renders and calls builder for visible items', (tester) async {
      var builderCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCarousel<String>(
              items: const ['A', 'B', 'C', 'D', 'E'],
              itemBuilder: (context, item, properties, index) {
                builderCalls += 1;
                return Card(child: Center(child: Text(item)));
              },
            ),
          ),
        ),
      );

      expect(find.byType(VerticalCarousel<String>), findsOneWidget);
      expect(builderCalls, greaterThan(0));
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('applies custom card height in layout', (tester) async {
      const cardHeight = 180.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCarousel<String>(
              items: const ['One', 'Two', 'Three'],
              config: const CarouselConfig(cardHeight: cardHeight),
              itemBuilder: (context, item, properties, index) {
                return Card(child: Text(item));
              },
            ),
          ),
        ),
      );

      final sizedBoxes = find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == cardHeight,
      );
      expect(sizedBoxes, findsWidgets);
    });

    testWidgets('supports drag and snap to next item', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCarousel<String>(
              items: const ['0', '1', '2', '3'],
              itemBuilder: (context, item, properties, index) {
                return Card(child: Center(child: Text(item)));
              },
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(const Offset(200, 320));
      await gesture.moveBy(const Offset(0, -140));
      await gesture.up();

      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('auto-scroll advances after delay', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCarousel<String>(
              items: const ['Alpha', 'Beta', 'Gamma'],
              autoScrollEnabled: true,
              autoScrollDelay: const Duration(milliseconds: 200),
              animationDuration: const Duration(milliseconds: 120),
              autoScrollCount: 1,
              itemBuilder: (context, item, properties, index) {
                return Card(child: Center(child: Text(item)));
              },
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump(const Duration(milliseconds: 160));

      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('empty items renders shrink widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCarousel<String>(
              items: const [],
              itemBuilder: (context, item, properties, index) {
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsWidgets);
    });
  });
}
