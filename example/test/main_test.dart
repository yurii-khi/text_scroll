import 'package:example/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_scroll/text_scroll.dart';

Future<void> play(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  for (final size in const [Size(320, 640), Size(1280, 800)]) {
    testWidgets('every sample builds at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CatalogApp());
      await tester.scrollUntilVisible(
        find.byTooltip('Next track'),
        300,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
      );
      await tester.ensureVisible(find.byTooltip('Next track'));
      await tester.pump();
      await tester.tap(find.byTooltip('Next track'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.textContaining('Track 2'), findsOneWidget);
    });
  }

  testWidgets('Pause all stops every sample', (tester) async {
    await tester.pumpWidget(const CatalogApp());
    await play(tester);
    double x() => tester
        .getTopLeft(
          find
              .descendant(
                of: find.byType(TextScroll).first,
                matching: find.byType(Text),
              )
              .first,
        )
        .dx;
    final start = x();
    await play(tester);
    expect(x(), isNot(start));

    await tester.tap(find.text('Pause all'));
    await tester.pump();
    final paused = x();
    await play(tester);
    expect(x(), paused);
  });
}
