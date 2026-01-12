import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rough_notation/rough_notation.dart';

void main() {
  group('RoughAnnotation Widgets', () {
    testWidgets('RoughUnderlineAnnotation renders and animates', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoughUnderlineAnnotation(
                child: const Text('Hello'),
                iterations: 1,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(RoughUnderlineAnnotation), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RoughUnderlineAnnotation),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );

      // Verify no crash on animation
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('RoughBoxAnnotation accepts iterations parameter', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoughBoxAnnotation(
                child: const Text('Box Me'),
                iterations: 3,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Box Me'), findsOneWidget);
      final box = tester.widget<RoughBoxAnnotation>(
        find.byType(RoughBoxAnnotation),
      );
      expect(box.iterations, 3);

      await tester.pumpAndSettle();
    });

    testWidgets('RoughCircleAnnotation renders with default iterations', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoughCircleAnnotation(child: const Text('Circle Me')),
            ),
          ),
        ),
      );

      final circle = tester.widget<RoughCircleAnnotation>(
        find.byType(RoughCircleAnnotation),
      );
      expect(circle.iterations, 2); // default
      await tester.pumpAndSettle();
    });

    testWidgets('RoughHighlightAnnotation respects controller', (tester) async {
      final controller = RoughAnnotationController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoughHighlightAnnotation(
                controller: controller,
                child: const Text('Highlight'),
              ),
            ),
          ),
        ),
      );

      // Should not be animating initially if controller is used without autoPlay (default false)
      // Implementation detail: RoughAnnotationState initializes animation.
      // If controller provided, it binds. Auto play logic is inside initState.

      await tester.pump();
      // We can't easily check internal animation state without finding the State object,
      // but we can ensure calling controller methods doesn't crash.

      controller.show();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      controller.reset();
      await tester.pumpAndSettle();
    });
  });
}
