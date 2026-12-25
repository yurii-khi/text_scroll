import 'package:example/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_scroll/text_scroll.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());
  }

  TextScroll stage(WidgetTester tester) =>
      tester.widget(find.byType(TextScroll));

  for (final size in const [Size(320, 640), Size(1280, 800)]) {
    testWidgets('a control changes the stage and the code at $size', (
      tester,
    ) async {
      await open(tester, size);
      await tester.tap(find.text('bouncing'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(stage(tester).mode, TextScrollMode.bouncing);
      expect(
        find.textContaining('mode: TextScrollMode.bouncing,'),
        findsOneWidget,
      );
    });
  }

  testWidgets('the reset button restores the defaults', (tester) async {
    await open(tester, const Size(1280, 800));
    await tester.tap(find.text('bouncing'));
    await tester.enterText(find.byType(TextFormField), "It's \$5");
    await tester.pump();
    expect(find.textContaining(r"'It\'s \$5',"), findsOneWidget);

    await tester.tap(find.byTooltip('Reset all options'));
    await tester.pump();
    expect(stage(tester).mode, TextScrollMode.endless);
    expect(stage(tester).text, Options().text);
  });

  test('the code of the defaults names the text and the size only', () {
    expect(
      Options().code,
      "TextScroll(\n"
      "  'Now playing: Clair de Lune, from the Suite bergamasque. ',\n"
      "  style: TextStyle(fontSize: 24),\n"
      ")",
    );
  });
}
