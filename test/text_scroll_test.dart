import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_scroll/text_scroll.dart';

const text = 'ABCDEFGHIJKLMNOPQRST';
const style = TextStyle(fontSize: 10, color: Color(0xFF000000));
const velocity = Velocity(pixelsPerSecond: Offset(100, 0));
const tick = Duration(milliseconds: 50);
const second = Duration(seconds: 1);
const boundaryKey = Key('boundary');

Future<void> mount(WidgetTester tester, Widget widget, {double width = 100}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: SizedBox(width: width, child: widget),
        ),
      ),
    ),
  );
}

/// Mounts [widget] and returns a live list of the timers it starts.
Future<List<Timer>> mountTimed(WidgetTester tester, Widget widget) async {
  final timers = <Timer>[];
  Timer track(Timer timer) {
    timers.add(timer);
    return timer;
  }

  await runZoned(
    () => mount(tester, widget),
    zoneSpecification: ZoneSpecification(
      createTimer: (self, parent, zone, duration, f) =>
          track(parent.createTimer(zone, duration, f)),
      createPeriodicTimer: (self, parent, zone, period, f) =>
          track(parent.createPeriodicTimer(zone, period, f)),
    ),
  );
  return timers;
}

TextScroll scroll({
  String content = text,
  TextStyle textStyle = style,
  TextScrollMode mode = TextScrollMode.endless,
  Velocity velocity = velocity,
  TextDirection textDirection = TextDirection.ltr,
  int? numberOfReps,
  int? intervalSpaces,
  Duration? delayBefore,
  Duration? pauseBetween,
  Duration? pauseOnBounce,
  bool selectable = false,
  bool fadedBorder = false,
  FadeBorderSide fadeBorderSide = FadeBorderSide.both,
  FadeBorderVisibility fadeBorderVisibility = FadeBorderVisibility.auto,
}) {
  return TextScroll(
    content,
    style: textStyle,
    mode: mode,
    velocity: velocity,
    textDirection: textDirection,
    numberOfReps: numberOfReps,
    intervalSpaces: intervalSpaces,
    delayBefore: delayBefore,
    pauseBetween: pauseBetween,
    pauseOnBounce: pauseOnBounce,
    selectable: selectable,
    fadedBorder: fadedBorder,
    fadeBorderSide: fadeBorderSide,
    fadeBorderVisibility: fadeBorderVisibility,
  );
}

class KeepAliveRow extends StatefulWidget {
  const KeepAliveRow({super.key, required this.child});

  final Widget child;

  @override
  State<KeepAliveRow> createState() => _KeepAliveRowState();
}

class _KeepAliveRowState extends State<KeepAliveRow>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class LooseScrollBehavior extends ScrollBehavior {
  const LooseScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const LooseScrollPhysics();
}

class LooseScrollPhysics extends ScrollPhysics {
  const LooseScrollPhysics({super.parent});

  @override
  LooseScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      LooseScrollPhysics(parent: buildParent(ancestor));

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) => const Tolerance(distance: 5);
}

double offset(WidgetTester tester) => tester
    .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
    .controller!
    .offset;

String shown(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: find.byType(TextScroll), matching: find.byType(Text)),
    )
    .textSpan!
    .toPlainText();

Future<List<double>> sample(WidgetTester tester, Duration total) async {
  final offsets = <double>[];
  for (var i = 0; i < total.inMilliseconds ~/ tick.inMilliseconds; i++) {
    await tester.pump(tick);
    offsets.add(offset(tester));
  }
  return offsets;
}

int longestRunAt(List<double> offsets, double value) {
  var longest = 0;
  var run = 0;
  for (final o in offsets) {
    run = (o - value).abs() < 0.5 ? run + 1 : 0;
    if (run > longest) longest = run;
  }
  return longest;
}

int restAfterFirstJumpBack(List<double> offsets) {
  final jump = offsets.indexed
      .skip(1)
      .firstWhere((e) => e.$2 < offsets[e.$1 - 1])
      .$1;
  return offsets.skip(jump).takeWhile((o) => o == 0).length;
}

int jumpBacks(List<double> offsets) => [
  for (var i = 1; i < offsets.length; i++) offsets[i] < offsets[i - 1],
].where((jumped) => jumped).length;

double maxOf(List<double> offsets) => offsets.reduce(max);

Future<List<int>> alphasAt(WidgetTester tester, List<int> xs) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  final image = (await tester.runAsync(boundary.toImage))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final row = image.height ~/ 2;
  return [for (final x in xs) bytes.getUint8((row * image.width + x) * 4 + 3)];
}

void main() {
  group('endless mode', () {
    testWidgets('scrolls the text doubled, one round, then jumps back', (
      tester,
    ) async {
      await mount(tester, scroll());
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(shown(tester), '$text\u00A0$text');
      expect(maxOf(offsets), closeTo(210, 10));
      expect(restAfterFirstJumpBack(offsets), lessThan(5));
    });

    testWidgets('moves at the given velocity', (tester) async {
      await mount(tester, scroll());
      await sample(tester, second);
      final before = offset(tester);
      await sample(tester, const Duration(milliseconds: 500));

      expect(offset(tester) - before, closeTo(50, 1));
    });

    testWidgets('intervalSpaces sets the gap between the copies', (
      tester,
    ) async {
      await mount(tester, scroll(intervalSpaces: 3));
      await sample(tester, second);

      expect(shown(tester), '$text\u00A0\u00A0\u00A0$text');
    });

    testWidgets('pauseBetween holds at the start between rounds', (
      tester,
    ) async {
      await mount(tester, scroll(pauseBetween: second));
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(restAfterFirstJumpBack(offsets), inInclusiveRange(18, 24));
    });

    testWidgets('a late first frame does not use up a round', (tester) async {
      await mount(tester, scroll(numberOfReps: 1));
      await tester.pump(const Duration(milliseconds: 500));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(maxOf(offsets), closeTo(210, 10));
    });

    for (final reps in [1, 2]) {
      testWidgets('numberOfReps: $reps scrolls that many rounds, then stops', (
        tester,
      ) async {
        await mount(tester, scroll(numberOfReps: reps));
        final offsets = await sample(tester, const Duration(seconds: 7));

        expect(maxOf(offsets), closeTo(210, 10));
        expect(jumpBacks(offsets), reps);
        expect(offsets.last, 0);
      });
    }
  });

  group('bouncing mode', () {
    testWidgets('scrolls to the end and back, text not doubled', (
      tester,
    ) async {
      await mount(tester, scroll(mode: TextScrollMode.bouncing));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(shown(tester), text);
      expect(maxOf(offsets), closeTo(100, 0.5));
      expect(offsets.skipWhile((o) => o < 100), contains(0));
    });

    testWidgets('pauseOnBounce holds at the end', (tester) async {
      await mount(
        tester,
        scroll(mode: TextScrollMode.bouncing, pauseOnBounce: second),
      );
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(longestRunAt(offsets, 100), inInclusiveRange(18, 24));
    });

    testWidgets('pauseBetween holds at the start between round trips', (
      tester,
    ) async {
      await mount(
        tester,
        scroll(mode: TextScrollMode.bouncing, pauseBetween: second),
      );
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(
        longestRunAt(offsets.skip(10).toList(), 0),
        inInclusiveRange(18, 24),
      );
    });

    testWidgets('numberOfReps: 1 makes one round trip, then stops', (
      tester,
    ) async {
      await mount(
        tester,
        scroll(mode: TextScrollMode.bouncing, numberOfReps: 1),
      );
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(maxOf(offsets), closeTo(100, 0.5));
      expect(offsets.skip(offsets.length - 20), everyElement(0));
    });
  });

  for (final mode in TextScrollMode.values) {
    testWidgets('${mode.name} mode: delayBefore postpones the first move', (
      tester,
    ) async {
      await mount(tester, scroll(mode: mode, delayBefore: second));
      final offsets = await sample(tester, const Duration(seconds: 2));

      expect(offsets.take(19), everyElement(0));
      expect(offsets.last, greaterThan(0));
    });

    testWidgets('${mode.name} mode: text that fits does not scroll or double', (
      tester,
    ) async {
      await mount(tester, scroll(mode: mode, content: 'ABC'));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(shown(tester), 'ABC');
      expect(maxOf(offsets), 0);
    });
  }

  group('text direction', () {
    Future<double> textShift(
      WidgetTester tester,
      TextDirection direction,
    ) async {
      await mount(tester, scroll(textDirection: direction));
      await sample(tester, const Duration(milliseconds: 500));
      final start = tester.getTopLeft(find.byType(Text)).dx;
      await sample(tester, const Duration(milliseconds: 500));
      return tester.getTopLeft(find.byType(Text)).dx - start;
    }

    testWidgets('ltr moves the text to the left', (tester) async {
      expect(await textShift(tester, TextDirection.ltr), closeTo(-50, 1));
    });

    testWidgets('rtl moves the text to the right', (tester) async {
      expect(await textShift(tester, TextDirection.rtl), closeTo(50, 1));
    });
  });

  group('faded border', () {
    testWidgets('off by default', (tester) async {
      await mount(tester, scroll());
      await tester.pump();

      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('auto: fades long text only', (tester) async {
      await mount(tester, scroll(fadedBorder: true));
      expect(await alphasAt(tester, [2]), [lessThan(40)]);

      await mount(tester, scroll(fadedBorder: true, content: 'ABC'));
      expect(await alphasAt(tester, [2]), [255]);
    });

    testWidgets('auto: judges the text in its inherited style', (tester) async {
      await mount(
        tester,
        DefaultTextStyle(
          style: style,
          child: TextScroll('ABCDEFGHI', fadedBorder: true, velocity: velocity),
        ),
      );

      expect(await alphasAt(tester, [2]), [255]);
    });

    testWidgets('turned on and off mid-scroll, it leaves the text in place', (
      tester,
    ) async {
      await mount(tester, scroll());
      final offsets = await sample(tester, second);
      for (final fadedBorder in [true, false]) {
        await mount(tester, scroll(fadedBorder: fadedBorder));
        expect(await alphasAt(tester, [2]), [fadedBorder ? lessThan(40) : 255]);
        offsets.addAll(await sample(tester, const Duration(milliseconds: 300)));
      }

      expect(jumpBacks(offsets), 0);
      expect(offsets.last, greaterThan(120));
    });

    testWidgets('sizes a parent by its content', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: IntrinsicWidth(
              child: scroll(content: 'ABC', fadedBorder: true),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(TextScroll)).width, 30);
    });

    for (final width in [0.2, 0.3, 0.45, 1.0]) {
      testWidgets('fadedBorderWidth $width fades both edges alike', (
        tester,
      ) async {
        await mount(
          tester,
          TextScroll(
            text,
            style: style,
            fadedBorder: true,
            fadedBorderWidth: width,
            delayBefore: second,
          ),
        );
        final alphas = await alphasAt(tester, [5, 15, 25, 49, 74, 84, 94]);

        for (var i = 0; i < 3; i++) {
          expect(alphas[i], closeTo(alphas[6 - i], 3));
        }
        expect(alphas[3], greaterThan(240));
      });
    }

    testWidgets('always: fades text that fits too', (tester) async {
      await mount(
        tester,
        scroll(
          fadedBorder: true,
          content: 'ABC',
          fadeBorderVisibility: FadeBorderVisibility.always,
        ),
      );

      expect(await alphasAt(tester, [2]), [lessThan(40)]);
    });

    const edges = [0, 50, 99];
    final expectedAlphas = {
      FadeBorderSide.left: [lessThan(16), 255, 255],
      FadeBorderSide.right: [255, 255, lessThan(16)],
      FadeBorderSide.both: [lessThan(16), 255, lessThan(16)],
    };
    for (final side in FadeBorderSide.values) {
      testWidgets('fadeBorderSide ${side.name} fades only its edges', (
        tester,
      ) async {
        await mount(
          tester,
          scroll(fadedBorder: true, fadeBorderSide: side, delayBefore: second),
        );
        await tester.pump();

        expect(await alphasAt(tester, edges), expectedAlphas[side]);
      });
    }
  });

  testWidgets('selectable short text renders at full width', (tester) async {
    await mount(tester, scroll(content: 'ABC', selectable: true));
    await tester.pump();

    expect(tester.getSize(find.byType(Text)).width, 100);
  });

  group('updates', () {
    testWidgets('endless: a text change restarts from the start', (
      tester,
    ) async {
      await mount(tester, scroll());
      await sample(tester, second);
      await mount(tester, scroll(content: 'abcdefghijklmnopqrstuvwxyz'));
      await tester.pump();

      expect(offset(tester), 0);
      await sample(tester, second);
      expect(
        shown(tester),
        'abcdefghijklmnopqrstuvwxyz\u00A0abcdefghijklmnopqrstuvwxyz',
      );
    });

    testWidgets('bouncing: a text change mid-trip resets the scroll (#44)', (
      tester,
    ) async {
      await mount(tester, scroll(mode: TextScrollMode.bouncing));
      await sample(tester, const Duration(milliseconds: 800));
      await mount(
        tester,
        scroll(
          mode: TextScrollMode.bouncing,
          content: 'abcdefghijklmnopqrstuvwxyz',
        ),
      );
      await tester.pump();
      expect(offset(tester), 0);

      final offsets = await sample(tester, const Duration(seconds: 3));
      expect(maxOf(offsets), closeTo(160, 0.5));
    });

    testWidgets('bouncing: a text change during pauseOnBounce restarts', (
      tester,
    ) async {
      TextScroll bounce(String content) => scroll(
        content: content,
        mode: TextScrollMode.bouncing,
        pauseOnBounce: const Duration(seconds: 2),
      );
      await mount(tester, bounce(text));
      await sample(tester, const Duration(milliseconds: 1250));
      await mount(tester, bounce('abcdefghijklmnopqrstuvwxyz'));
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(offsets.last, 130);
    });

    testWidgets('a text change during delayBefore still scrolls after it', (
      tester,
    ) async {
      await mount(tester, scroll(delayBefore: second));
      await tester.pump(const Duration(milliseconds: 500));
      await mount(
        tester,
        scroll(delayBefore: second, content: 'abcdefghijklmnopqrstuvwxyz'),
      );
      final offsets = await sample(tester, const Duration(seconds: 2));

      expect(maxOf(offsets), greaterThan(50));
    });

    testWidgets('a font size change mid-scroll re-measures the round', (
      tester,
    ) async {
      await mount(tester, scroll());
      await sample(tester, second);
      await mount(tester, scroll(textStyle: style.copyWith(fontSize: 7)));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(maxOf(offsets), closeTo(147, 8));
    });

    for (final (label, wrap)
        in <(String, Widget Function(Widget child, bool changed))>[
          (
            'text scale',
            (child, changed) => MediaQuery(
              data: MediaQueryData(
                textScaler: TextScaler.linear(changed ? 0.7 : 1),
              ),
              child: child,
            ),
          ),
          (
            'default text style',
            (child, changed) => DefaultTextStyle(
              style: TextStyle(letterSpacing: changed ? -3 : 0),
              child: child,
            ),
          ),
        ]) {
      testWidgets('a $label change mid-scroll re-measures the round', (
        tester,
      ) async {
        await mount(tester, wrap(scroll(), false));
        await sample(tester, second);
        await mount(tester, wrap(scroll(), true));
        await tester.pump();
        expect(offset(tester), 0);

        final offsets = await sample(tester, const Duration(seconds: 3));
        expect(maxOf(offsets), closeTo(147, 8));
      });
    }

    testWidgets('a parent rebuilding with a fresh Paint completes the round', (
      tester,
    ) async {
      final rebuilds = ValueNotifier(0);
      await mount(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: rebuilds,
          builder: (_, _, _) => scroll(
            textStyle: TextStyle(
              fontSize: 10,
              foreground: Paint()..color = const Color(0xFF000000),
            ),
          ),
        ),
      );
      final offsets = <double>[];
      for (var i = 0; i < 12; i++) {
        rebuilds.value++;
        offsets.addAll(await sample(tester, const Duration(milliseconds: 250)));
      }

      expect(maxOf(offsets), closeTo(210, 10));
      expect(jumpBacks(offsets), 1);
    });

    testWidgets('switching between a Paint and a color does not restart', (
      tester,
    ) async {
      final offsets = <double>[];
      for (final textStyle in [
        TextStyle(fontSize: 10, foreground: Paint()),
        const TextStyle(fontSize: 10, color: Color(0xFF000000)),
        const TextStyle(fontSize: 10),
        TextStyle(fontSize: 10, background: Paint()),
        const TextStyle(fontSize: 10, backgroundColor: Color(0xFFFFFFFF)),
      ]) {
        await mount(tester, scroll(textStyle: textStyle));
        offsets.addAll(await sample(tester, const Duration(milliseconds: 300)));
      }

      expect(jumpBacks(offsets), 0);
      expect(maxOf(offsets), closeTo(140, 10));
    });

    testWidgets('a mode change restarts in the new mode', (tester) async {
      await mount(tester, scroll());
      await sample(tester, second);
      await mount(tester, scroll(mode: TextScrollMode.bouncing));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(shown(tester), text);
      expect(maxOf(offsets), closeTo(100, 0.5));
    });

    testWidgets('an intervalSpaces change restarts with the new gap', (
      tester,
    ) async {
      await mount(tester, scroll());
      await sample(tester, second);
      await mount(tester, scroll(intervalSpaces: 3));
      await tester.pump();
      expect(offset(tester), 0);

      final offsets = await sample(tester, const Duration(seconds: 3));
      expect(shown(tester), '$text\u00A0\u00A0\u00A0$text');
      expect(maxOf(offsets), closeTo(230, 10));
    });

    testWidgets('a text change counts numberOfReps from zero', (tester) async {
      await mount(tester, scroll(numberOfReps: 2));
      await sample(tester, const Duration(seconds: 3));
      await mount(
        tester,
        scroll(numberOfReps: 2, content: 'abcdefghijklmnopqrstuvwxyz'),
      );
      final offsets = await sample(tester, const Duration(seconds: 7));

      expect(jumpBacks(offsets), 2);
    });

    testWidgets('a text change scrolls again after numberOfReps ran out', (
      tester,
    ) async {
      await mount(tester, scroll(numberOfReps: 1));
      await sample(tester, const Duration(seconds: 3));
      await mount(
        tester,
        scroll(numberOfReps: 1, content: 'abcdefghijklmnopqrstuvwxyz'),
      );
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(maxOf(offsets), closeTo(270, 10));
      expect(jumpBacks(offsets), 1);
    });

    for (final (label, raised, rounds) in [
      ('to 2 resumes for one more round', 2, 1),
      ('to null resumes', null, 2),
    ]) {
      testWidgets('raising numberOfReps from 1 $label', (tester) async {
        await mount(tester, scroll(numberOfReps: 1));
        await sample(tester, const Duration(seconds: 3));
        await mount(tester, scroll(numberOfReps: raised));
        final offsets = await sample(tester, const Duration(seconds: 5));

        expect(maxOf(offsets), closeTo(210, 10));
        expect(jumpBacks(offsets), rounds);
      });
    }

    testWidgets('lowering numberOfReps mid-round does not restart', (
      tester,
    ) async {
      await mount(tester, scroll(numberOfReps: 3));
      await sample(tester, second);
      final before = offset(tester);
      await mount(tester, scroll(numberOfReps: 1));
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(offsets.first, greaterThan(before));
      expect(jumpBacks(offsets), 1);
    });

    testWidgets('a velocity change restarts the round at the new speed', (
      tester,
    ) async {
      await mount(tester, scroll(numberOfReps: 2));
      await sample(tester, second);
      await mount(
        tester,
        scroll(
          numberOfReps: 2,
          velocity: const Velocity(pixelsPerSecond: Offset(200, 0)),
        ),
      );
      await tester.pump();
      expect(offset(tester), 0);

      final offsets = await sample(tester, const Duration(seconds: 5));
      expect(offsets[10] - offsets[5], closeTo(50, 1));
      expect(jumpBacks(offsets), 2);
    });

    testWidgets(
      'rebuilds with equal arguments do not disturb the scroll (#38)',
      (tester) async {
        Future<List<double>> run({required bool rebuild}) async {
          final rebuilds = ValueNotifier(0);
          await mount(
            tester,
            ValueListenableBuilder<int>(
              valueListenable: rebuilds,
              builder: (context, _, _) => TextScroll(
                text,
                style: style.copyWith(),
                intervalSpaces: 6,
                velocity: Velocity(pixelsPerSecond: const Offset(60, 0)),
                pauseBetween: second,
                delayBefore: second,
              ),
            ),
          );
          final offsets = <double>[];
          for (var i = 0; i < 100; i++) {
            if (rebuild) rebuilds.value++;
            offsets.addAll(await sample(tester, tick));
          }
          await tester.pumpWidget(const SizedBox());
          return offsets;
        }

        final undisturbed = await run(rebuild: false);
        expect(maxOf(undisturbed), greaterThan(100));
        expect(await run(rebuild: true), undisturbed);
      },
    );
  });

  testWidgets('selectable text that fits is not doubled', (tester) async {
    await mount(tester, scroll(content: 'ABC', selectable: true));
    await sample(tester, second);

    expect(shown(tester), 'ABC');
  });

  for (final direction in TextDirection.values) {
    for (final selectable in [false, true]) {
      testWidgets('a screen reader reads the text once, where it starts, '
          '${direction.name}, selectable: $selectable', (tester) async {
        final semantics = tester.ensureSemantics();
        await mount(
          tester,
          scroll(selectable: selectable, textDirection: direction),
        );
        await sample(tester, const Duration(milliseconds: 500));

        final nodes = find.semantics.byPredicate(
          (node) => '${node.label}${node.value}'.contains(text),
        );
        expect(nodes, findsOne);
        expect(
          nodes.evaluate().single,
          isSemantics(label: text, isHidden: false),
        );
        semantics.dispose();
      });
    }
  }

  testWidgets('does not share a scroll offset with the list around it', (
    tester,
  ) async {
    final list = ScrollController();
    addTearDown(list.dispose);
    final bucket = PageStorageBucket();
    Future<void> mountPage(Widget page) => tester.pumpWidget(
      MaterialApp(
        home: PageStorage(
          bucket: bucket,
          child: Center(child: SizedBox.square(dimension: 100, child: page)),
        ),
      ),
    );
    Widget page() => ListView(
      key: const PageStorageKey('list'),
      controller: list,
      children: [
        const SizedBox(height: 60),
        scroll(numberOfReps: 1),
        const SizedBox(height: 500),
      ],
    );
    await mountPage(page());
    list.jumpTo(40);
    await sample(tester, const Duration(seconds: 4));
    await mountPage(const SizedBox());
    await mountPage(page());

    expect(list.offset, 40);
    expect(offset(tester), 0);
  });

  testWidgets('selectable text scrolls', (tester) async {
    await mount(tester, scroll(selectable: true));
    final offsets = await sample(tester, const Duration(seconds: 2));

    expect(maxOf(offsets), greaterThan(0));
  });

  testWidgets('changes do not notify scroll listeners during build', (
    tester,
  ) async {
    late StateSetter setInner;
    var content = text;
    var speed = velocity;
    await mount(
      tester,
      StatefulBuilder(
        builder: (context, setOuter) =>
            NotificationListener<ScrollNotification>(
              onNotification: (_) {
                setOuter(() {});
                return false;
              },
              child: StatefulBuilder(
                builder: (context, setState) {
                  setInner = setState;
                  return scroll(content: content, velocity: speed);
                },
              ),
            ),
      ),
    );
    await sample(tester, second);
    setInner(() => content = 'abcdefghijklmnopqrstuvwxyz');
    await sample(tester, second);
    setInner(() => speed = const Velocity(pixelsPerSecond: Offset(200, 0)));
    await sample(tester, second);
  });

  for (final (dx, issue) in [(0.0, ''), (-100.0, ' (#43)')]) {
    testWidgets('velocity $dx neither moves nor throws$issue', (tester) async {
      await mount(
        tester,
        scroll(velocity: Velocity(pixelsPerSecond: Offset(dx, 0))),
      );
      final offsets = await sample(tester, const Duration(seconds: 2));

      expect(offsets, everyElement(0));
    });
  }

  group('layout', () {
    testWidgets('waits for layout instead of throwing, then scrolls (#45)', (
      tester,
    ) async {
      final content = ValueNotifier(text);
      final cover = OverlayEntry(
        opaque: true,
        builder: (_) => const SizedBox(),
      );
      await mount(
        tester,
        Overlay(
          initialEntries: [
            OverlayEntry(
              maintainState: true,
              builder: (_) => ValueListenableBuilder<String>(
                valueListenable: content,
                builder: (_, value, _) => scroll(content: value),
              ),
            ),
            cover,
          ],
        ),
      );
      await tester.pump(second);
      content.value = 'abcdefghijklmnopqrstuvwxyz';
      await tester.pump(second);
      cover.remove();
      final offsets = await sample(tester, const Duration(seconds: 2));

      expect(maxOf(offsets), greaterThan(50));
    });

    testWidgets('a text change on a route never shown does not throw (#45)', (
      tester,
    ) async {
      final content = ValueNotifier(text);
      await tester.pumpWidget(
        MaterialApp(
          initialRoute: '/details',
          routes: {
            '/': (_) => ValueListenableBuilder<String>(
              valueListenable: content,
              builder: (_, value, _) => scroll(content: value),
            ),
            '/details': (_) => const SizedBox(),
          },
        ),
      );
      await tester.pump(second);
      content.value = 'abcdefghijklmnopqrstuvwxyz';
      await tester.pump(second);
    });

    testWidgets('centered text stays centered on the frame its text changes', (
      tester,
    ) async {
      Future<void> mountCentered(String content) => mount(
        tester,
        TextScroll(content, style: style, textAlign: TextAlign.center),
      );
      await mountCentered('ABC');
      await sample(tester, second);
      await mountCentered('XYZ');

      expect(tester.getSize(find.text('XYZ')).width, 100);
    });

    testWidgets('text that fits follows the width it is given', (tester) async {
      Future<void> mountIn(BoxConstraints constraints) => tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: ConstrainedBox(
              constraints: constraints,
              child: scroll(content: 'ABC'),
            ),
          ),
        ),
      );
      final widths = <double>[];
      for (final constraints in const [
        BoxConstraints(maxWidth: 200),
        BoxConstraints.tightFor(width: 200),
        BoxConstraints.tightFor(width: 60),
        BoxConstraints(maxWidth: 200),
      ]) {
        await mountIn(constraints);
        widths.add(tester.getSize(find.text('ABC')).width);
        await sample(tester, second);
        expect(shown(tester), 'ABC');
      }

      expect(widths, [30, 200, 60, 30]);
    });

    testWidgets('one line tall in a parent that asks for its height', (
      tester,
    ) async {
      final content = List.filled(8, 'AAAA').join(' ');
      await mount(tester, IntrinsicHeight(child: scroll(content: content)));
      await sample(tester, second);

      expect(tester.getSize(find.byType(TextScroll)).height, 10);
    });

    testWidgets('an intrinsic column shrinks back after a sibling shrinks', (
      tester,
    ) async {
      final sibling = ValueNotifier('X');
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: ValueListenableBuilder<String>(
              valueListenable: sibling,
              builder: (_, value, _) => IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    scroll(content: 'ABC'),
                    Text(value, style: style),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final widths = <double>[];
      for (final value in ['X', 'X' * 60, 'X']) {
        sibling.value = value;
        await sample(tester, second);
        widths.add(tester.getSize(find.byType(TextScroll)).width);
      }

      expect(widths, [30, 600, 30]);
    });
  });

  group('a resize (#40)', () {
    for (final mode in TextScrollMode.values) {
      testWidgets('${mode.name}: stops once the text fits, starts once not', (
        tester,
      ) async {
        await mount(tester, scroll(mode: mode));
        await sample(tester, second);
        await mount(tester, scroll(mode: mode), width: 300);
        await tester.pump();
        expect(shown(tester), text);
        expect(await sample(tester, second), everyElement(0));

        await mount(tester, scroll(mode: mode));
        final offsets = await sample(tester, const Duration(seconds: 3));
        expect(
          maxOf(offsets),
          closeTo(mode == TextScrollMode.endless ? 210 : 100, 10),
        );
      });

      testWidgets('${mode.name}: new overflow scrolls numberOfReps rounds', (
        tester,
      ) async {
        await mount(tester, scroll(mode: mode, numberOfReps: 1), width: 300);
        await sample(tester, second);
        for (var i = 0; i < 2; i++) {
          await mount(tester, scroll(mode: mode, numberOfReps: 1));
          final offsets = await sample(tester, const Duration(seconds: 5));
          expect(
            offsets.where((o) => o > 50 && o < 56),
            hasLength(mode == TextScrollMode.endless ? 1 : 2),
          );
          expect(offsets.last, 0);

          await mount(tester, scroll(mode: mode, numberOfReps: 1), width: 300);
          await sample(tester, second);
          expect(shown(tester), text);
        }
      });

      testWidgets('${mode.name}: does not scroll again after numberOfReps', (
        tester,
      ) async {
        await mount(tester, scroll(mode: mode, numberOfReps: 1));
        await sample(tester, const Duration(seconds: 5));
        await mount(tester, scroll(mode: mode, numberOfReps: 1), width: 50);

        expect(await sample(tester, second), everyElement(0));
      });
    }

    testWidgets('endless: goes on scrolling while the text still overflows', (
      tester,
    ) async {
      await mount(tester, scroll());
      final offsets = await sample(tester, const Duration(milliseconds: 500));
      for (final width in [120.0, 199.0, 60.25, 100.0]) {
        await mount(tester, scroll(), width: width);
        offsets.addAll(await sample(tester, const Duration(milliseconds: 300)));
      }

      expect(jumpBacks(offsets), 0);
      expect(offsets.last, greaterThan(150));
    });

    for (final (label, width, end) in [
      ('wider', 150.0, 50.0),
      ('narrower', 60.0, 140.0),
    ]) {
      testWidgets(
        'bouncing: goes on to the new end in a $label box',
        (tester) async {
          await mount(tester, scroll(mode: TextScrollMode.bouncing));
          final offsets = await sample(
            tester,
            const Duration(milliseconds: 400),
          );
          await mount(
            tester,
            scroll(mode: TextScrollMode.bouncing),
            width: width,
          );
          offsets.addAll(await sample(tester, const Duration(seconds: 3)));

          expect(maxOf(offsets), closeTo(end, 0.5));
          final top = offsets.indexWhere((o) => (o - end).abs() < 0.5);
          expect(jumpBacks(offsets.sublist(0, top + 1)), 0);
          expect(offsets.skip(top), contains(0));
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
      );
    }

    testWidgets('bouncing: goes all the way back in a box that got wider', (
      tester,
    ) async {
      TextScroll once() =>
          scroll(mode: TextScrollMode.bouncing, numberOfReps: 1);
      await mount(tester, once(), width: 60);
      await sample(tester, const Duration(milliseconds: 1600));
      expect(offset(tester), greaterThan(110));
      await mount(tester, once(), width: 150);

      expect((await sample(tester, const Duration(seconds: 2))).last, 0);
    });

    testWidgets('bouncing: keeps moving while its width is animated', (
      tester,
    ) async {
      final offsets = <double>[];
      for (var i = 0; i < 100; i++) {
        await mount(
          tester,
          scroll(mode: TextScrollMode.bouncing),
          width: 100 + i / 2,
        );
        await tester.pump(const Duration(milliseconds: 10));
        offsets.add(offset(tester));
      }

      expect(maxOf(offsets), greaterThan(45));
    });

    testWidgets('settles in a table that sizes its columns by the content', (
      tester,
    ) async {
      final content = List.filled(8, 'AAAA').join(' ');
      final sibling = List.filled(4, 'BBBB').join(' ');
      Future<void> mountTable(double width) => tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: width,
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                children: [
                  TableRow(
                    children: [
                      scroll(content: content),
                      Text(sibling, style: style),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      for (final width in [300.0, 500.0, 800.0, 560.0, 500.0, 300.0]) {
        await mountTable(width);
        final widths = {tester.getSize(find.byType(TextScroll)).width};
        final offsets = <double>[];
        for (var i = 0; i < 100; i++) {
          await tester.pump(tick);
          widths.add(tester.getSize(find.byType(TextScroll)).width);
          offsets.add(offset(tester));
        }
        expect(widths, hasLength(1), reason: '$width');
        expect(
          maxOf(offsets),
          width < 580 ? closeTo(400, 6) : 0,
          reason: '$width',
        );
      }
    });
  });

  for (final (label, content, wait) in [
    ('that fits', scroll(content: 'ABC'), second),
    (
      'that fits, bouncing',
      scroll(content: 'ABC', mode: TextScrollMode.bouncing),
      second,
    ),
    (
      'at zero velocity',
      scroll(velocity: const Velocity(pixelsPerSecond: Offset.zero)),
      second,
    ),
    for (final mode in TextScrollMode.values)
      (
        'after its last round, ${mode.name}',
        scroll(
          mode: mode,
          numberOfReps: 1,
          pauseBetween: const Duration(seconds: 10),
        ),
        const Duration(seconds: 3),
      ),
    (
      'after a round too fast to see',
      scroll(
        numberOfReps: 1,
        velocity: const Velocity(pixelsPerSecond: Offset(1000000, 0)),
      ),
      second,
    ),
  ]) {
    testWidgets('text $label keeps no timer and no frame going', (
      tester,
    ) async {
      final timers = await mountTimed(tester, content);
      await sample(tester, wait);

      expect(timers.where((timer) => timer.isActive), isEmpty);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(offset(tester), 0);
    });
  }

  testWidgets('endless: the next round starts without a rest', (tester) async {
    const frame = Duration(milliseconds: 10);
    await mount(tester, scroll());
    final offsets = <double>[];
    for (var i = 0; i < 300; i++) {
      await tester.pump(frame);
      offsets.add(offset(tester));
    }

    expect(jumpBacks(offsets), 1);
    expect(restAfterFirstJumpBack(offsets), lessThanOrEqualTo(2));
  });

  group('a change on the second frame', () {
    testWidgets('a wider box shows it once', (tester) async {
      await mount(tester, scroll(), width: 150);
      await mount(tester, scroll(), width: 250);

      expect(await sample(tester, second), everyElement(0));
      expect(shown(tester), text);
    });

    for (final (label, size, end) in [
      ('longer', 20.0, 420.0),
      ('shorter', 7.0, 147.0),
      ('that fits', 4.0, 0.0),
    ]) {
      testWidgets('an inherited style that makes the text $label', (
        tester,
      ) async {
        Widget styled(double size) => DefaultTextStyle(
          style: TextStyle(fontSize: size),
          child: const TextScroll(text, velocity: velocity),
        );
        await mount(tester, styled(10));
        await mount(tester, styled(size));
        final offsets = await sample(tester, const Duration(seconds: 6));

        expect(maxOf(offsets), closeTo(end, 6));
        expect(shown(tester), end == 0 ? text : '$text\u00A0$text');
      });
    }

    testWidgets('a text scale is measured', (tester) async {
      Widget scaled(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: scroll(),
      );
      await mount(tester, scaled(1));
      await mount(tester, scaled(2));
      final offsets = await sample(tester, const Duration(seconds: 6));

      expect(maxOf(offsets), closeTo(420, 6));
    });
  });

  for (final mode in TextScrollMode.values) {
    testWidgets('${mode.name}: rests when at most half a pixel is hidden', (
      tester,
    ) async {
      var scrolls = 0;
      Widget box() => NotificationListener<ScrollUpdateNotification>(
        onNotification: (_) {
          scrolls++;
          return false;
        },
        child: scroll(mode: mode, fadedBorder: true),
      );
      await mount(tester, box(), width: 199.8);
      await sample(tester, second);
      expect(scrolls, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await mount(tester, box(), width: 150);
      expect(maxOf(await sample(tester, second)), greaterThan(45));

      await mount(tester, box(), width: 199.8);
      await tester.pump();
      expect(await sample(tester, second), everyElement(0));
      expect(shown(tester), text);
      expect(find.byType(ShaderMask), findsNothing);
    });
  }

  testWidgets('restarts beside a widget that waits for the end of the frame', (
    tester,
  ) async {
    Widget page(String content) => Column(
      children: [
        scroll(content: content),
        Builder(
          key: ValueKey(content),
          builder: (_) {
            WidgetsBinding.instance.endOfFrame;
            return const SizedBox();
          },
        ),
      ],
    );
    await mount(tester, page(text));
    await sample(tester, second);
    await mount(tester, page('abcdefghijklmnopqrstuvwxyz'));

    expect(maxOf(await sample(tester, second)), greaterThan(80));
  });

  for (final (label, changed, end) in [
    (
      'velocity',
      scroll(velocity: const Velocity(pixelsPerSecond: Offset(200, 0))),
      210.0,
    ),
    ('text', scroll(content: 'A' * 60), 610.0),
  ]) {
    testWidgets(
      'a new $label in a row kept alive off screen scrolls once back',
      (tester) async {
        final row = ValueNotifier(scroll());
        final list = ScrollController();
        addTearDown(list.dispose);
        await mount(
          tester,
          SizedBox(
            height: 100,
            child: ListView(
              controller: list,
              children: [
                KeepAliveRow(
                  child: ValueListenableBuilder(
                    valueListenable: row,
                    builder: (_, value, _) => value,
                  ),
                ),
                for (var i = 0; i < 40; i++) const SizedBox(height: 100),
              ],
            ),
          ),
        );
        await sample(tester, second);
        list.jumpTo(3000);
        await tester.pump();
        row.value = changed;
        await tester.pump(second);
        list.jumpTo(0);
        final offsets = await sample(tester, const Duration(seconds: 7));

        expect(maxOf(offsets), closeTo(end, 10));
      },
    );
  }

  group('a pause ends with the scroll it belongs to', () {
    TextScroll paused(String content) => scroll(
      content: content,
      mode: TextScrollMode.bouncing,
      pauseOnBounce: const Duration(seconds: 10),
    );

    for (final (label, change)
        in <(String, Future<void> Function(WidgetTester))>[
          ('a text that fits', (tester) => mount(tester, paused('ABC'))),
          (
            'a box it fits',
            (tester) => mount(tester, paused(text), width: 200),
          ),
          (
            'a wider loose box',
            (tester) => mount(
              tester,
              Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: paused(text),
              ),
              width: 300,
            ),
          ),
        ]) {
      testWidgets(label, (tester) async {
        final timers = await mountTimed(tester, paused(text));
        await sample(tester, const Duration(seconds: 2));
        expect(offset(tester), 100);
        expect(timers.where((timer) => timer.isActive), isNotEmpty);
        await change(tester);
        await sample(tester, second);

        expect(offset(tester), 0);
        expect(timers.where((timer) => timer.isActive), isEmpty);
      });
    }
  });

  testWidgets('a box without a width uses up no round', (tester) async {
    await mount(tester, scroll(numberOfReps: 1), width: 0);
    expect(await sample(tester, second), everyElement(0));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await mount(tester, scroll(numberOfReps: 1));

    expect(
      maxOf(await sample(tester, const Duration(seconds: 3))),
      closeTo(210, 6),
    );
  });

  for (final dx in [2e-11, double.minPositive]) {
    testWidgets('velocity $dx does not throw', (tester) async {
      await mount(
        tester,
        scroll(velocity: Velocity(pixelsPerSecond: Offset(dx, 0))),
      );

      expect(maxOf(await sample(tester, second)), lessThan(1));
    });
  }

  for (final mode in TextScrollMode.values) {
    testWidgets(
      '${mode.name}: at most one round a frame, whatever the app sets',
      (tester) async {
        var ends = 0;
        await mount(
          tester,
          ScrollConfiguration(
            behavior: const LooseScrollBehavior(),
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (_) {
                ends++;
                return false;
              },
              child: scroll(mode: mode, numberOfReps: 50),
            ),
          ),
          width: 198,
        );
        final before = ends;
        await tester.pump(tick);

        expect(ends - before, lessThanOrEqualTo(4));
      },
    );
  }

  group('a muted TickerMode', () {
    for (final (mode, before, step) in [
      (TextScrollMode.endless, 500, 5),
      (TextScrollMode.bouncing, 500, 5),
      (TextScrollMode.bouncing, 1500, -5),
    ]) {
      testWidgets('${mode.name}: holds at $before ms and goes on from there', (
        tester,
      ) async {
        Widget page({required bool enabled}) => TickerMode(
          enabled: enabled,
          child: scroll(mode: mode, numberOfReps: 1),
        );
        await mount(tester, page(enabled: true));
        await sample(tester, Duration(milliseconds: before));
        await mount(tester, page(enabled: false));
        final held = offset(tester);
        expect(
          await sample(tester, const Duration(seconds: 5)),
          everyElement(held),
        );

        await mount(tester, page(enabled: true));
        final after = await sample(tester, const Duration(milliseconds: 300));
        expect(after.last - held, closeTo(step * 5, 6));
        expect((await sample(tester, const Duration(seconds: 3))).last, 0);
      });
    }
  });

  testWidgets('shows a single copy after the last round', (tester) async {
    await mount(tester, scroll(selectable: true, numberOfReps: 1));
    await sample(tester, second);
    expect(shown(tester), '$text\u00A0$text');
    await sample(tester, const Duration(seconds: 2));

    expect(shown(tester), text);
    expect(offset(tester), 0);
  });

  for (final (label, reps) in [
    ('scrolling', null),
    ('after its last round', 1),
  ]) {
    testWidgets('selecting everything around text $label copies it once', (
      tester,
    ) async {
      SelectedContent? selected;
      await mount(
        tester,
        SelectionArea(
          onSelectionChanged: (content) => selected = content,
          child: scroll(numberOfReps: reps),
        ),
      );
      await sample(tester, const Duration(seconds: 3));
      tester
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .selectAll();
      await tester.pump();

      expect(selected?.plainText, text);
    });
  }

  group('after the last round', () {
    Widget styled(double size, {bool enabled = true, int reps = 1}) =>
        TickerMode(
          enabled: enabled,
          child: DefaultTextStyle(
            style: TextStyle(fontSize: size),
            child: TextScroll(text, velocity: velocity, numberOfReps: reps),
          ),
        );

    testWidgets('a muted TickerMode brings no copy back', (tester) async {
      await mount(tester, styled(10));
      await sample(tester, const Duration(seconds: 3));
      for (final enabled in [false, true]) {
        await mount(tester, styled(10, enabled: enabled));
        expect(await sample(tester, second), everyElement(0));
        expect(shown(tester), text);
      }
    });

    testWidgets('a wider text scrolls again', (tester) async {
      await mount(tester, styled(10));
      await sample(tester, const Duration(seconds: 3));
      await mount(tester, styled(12));
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(maxOf(offsets), closeTo(252, 6));
      expect(offsets.last, 0);
      expect(shown(tester), text);
    });
  });

  testWidgets('lowering numberOfReps between rounds leaves a single copy', (
    tester,
  ) async {
    TextScroll paused(int reps) =>
        scroll(numberOfReps: reps, pauseBetween: second);
    await mount(tester, paused(3));
    await sample(tester, const Duration(milliseconds: 2500));
    await mount(tester, paused(1));

    expect(await sample(tester, second), everyElement(0));
    expect(shown(tester), text);
  });

  testWidgets('numberOfReps: 0 never shows a copy', (tester) async {
    await mount(tester, scroll(numberOfReps: 0));
    await mount(tester, scroll(content: '${text}UVW', numberOfReps: 0));

    expect(await sample(tester, second), everyElement(0));
    expect(shown(tester), '${text}UVW');
  });

  for (final mode in TextScrollMode.values) {
    for (final selectable in [false, true]) {
      testWidgets(
        '${mode.name}, selectable $selectable: text that grows out of a box '
        'of fixed height scrolls',
        (tester) async {
          final child = SizedBox(
            height: 30,
            child: scroll(
              content: 'ABCDEFGH',
              mode: mode,
              selectable: selectable,
            ),
          );
          Widget page(double scale) => MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: child,
          );
          await mount(tester, page(1));
          await sample(tester, second);
          await mount(tester, page(2));

          expect(
            maxOf(await sample(tester, const Duration(seconds: 3))),
            closeTo(mode == TextScrollMode.endless ? 180 : 60, 6),
          );
        },
      );
    }
  }

  testWidgets('bouncing: reaches the new end of a box that narrows during '
      'pauseOnBounce', (tester) async {
    Widget box() => scroll(
      mode: TextScrollMode.bouncing,
      pauseOnBounce: second,
      numberOfReps: 1,
    );
    await mount(tester, box());
    await sample(tester, const Duration(milliseconds: 1500));
    await mount(tester, box(), width: 50);

    expect(
      maxOf(await sample(tester, const Duration(seconds: 3))),
      closeTo(150, 1),
    );
  });

  testWidgets('never shows a scrollbar (#35)', (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (_, _) => Center(child: SizedBox(width: 100, child: scroll())),
      ),
    );
    await sample(tester, second);

    expect(find.byType(RawScrollbar), findsNothing);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('selectable text selects with a mouse, without Material', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (_, _) => Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => Center(
                child: SizedBox(
                  width: 100,
                  child: scroll(content: 'ABC', selectable: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final start = tester.getTopLeft(find.byType(Text)) + const Offset(1, 5);
    final mouse = await tester.startGesture(
      start,
      kind: ui.PointerDeviceKind.mouse,
    );
    await tester.pump();
    await mouse.moveTo(start + const Offset(60, 0));
    await tester.pump();
    await mouse.up();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(copied, ['ABC']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  group('draggableWhenDone (#48)', () {
    TextScroll done(TextScrollMode mode, {int reps = 1, bool on = true}) =>
        TextScroll(
          text,
          style: style,
          velocity: velocity,
          mode: mode,
          numberOfReps: reps,
          draggableWhenDone: on,
        );

    for (final mode in TextScrollMode.values) {
      testWidgets('${mode.name}: only drags after the last round', (
        tester,
      ) async {
        await mount(tester, done(mode));
        await sample(tester, const Duration(milliseconds: 500));
        final before = offset(tester);
        await tester.drag(find.byType(TextScroll), const Offset(-60, 0));
        expect(offset(tester), before);

        await sample(tester, const Duration(seconds: 5));
        expect(offset(tester), 0);
        expect(shown(tester), text);
        await tester.drag(find.byType(TextScroll), const Offset(-60, 0));
        await tester.pumpAndSettle();
        expect(offset(tester), greaterThan(30));

        final left = offset(tester);
        await sample(tester, second);
        expect(offset(tester), left);
      });

      testWidgets('${mode.name}: raising numberOfReps starts from the start', (
        tester,
      ) async {
        await mount(tester, done(mode));
        await sample(tester, const Duration(seconds: 5));
        await tester.drag(find.byType(TextScroll), const Offset(-60, 0));
        await tester.pumpAndSettle();
        await mount(tester, done(mode, reps: 2));
        await tester.pump();
        expect(offset(tester), 0);

        final offsets = await sample(tester, const Duration(seconds: 5));
        expect(maxOf(offsets), greaterThan(95));
        expect(offsets.last, 0);
      });
    }

    testWidgets('numberOfReps lowered and raised mid-round goes on', (
      tester,
    ) async {
      TextScroll reps(int? value) => TextScroll(
        text,
        style: style,
        velocity: velocity,
        numberOfReps: value,
        draggableWhenDone: true,
      );
      await mount(tester, reps(null));
      await sample(tester, const Duration(seconds: 3));
      await mount(tester, reps(1));
      final before = (await sample(tester, tick)).last;
      expect(before, greaterThan(50));
      await mount(tester, reps(null));

      expect((await sample(tester, tick)).last, closeTo(before + 5, 6));
    });

    testWidgets('drags with a mouse', (tester) async {
      await mount(tester, done(TextScrollMode.endless));
      await sample(tester, const Duration(seconds: 5));
      await tester.drag(
        find.byType(TextScroll),
        const Offset(-60, 0),
        kind: ui.PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(offset(tester), greaterThan(30));
    });

    testWidgets('off by default', (tester) async {
      await mount(tester, done(TextScrollMode.endless, on: false));
      await sample(tester, const Duration(seconds: 5));
      await tester.drag(find.byType(TextScroll), const Offset(-60, 0));

      expect(offset(tester), 0);
    });
  });

  testWidgets('draggableWhenDone turned on after the last round', (
    tester,
  ) async {
    for (final on in [false, true]) {
      await mount(
        tester,
        TextScroll(
          text,
          style: style,
          velocity: velocity,
          numberOfReps: 1,
          draggableWhenDone: on,
        ),
      );
      await sample(tester, const Duration(seconds: 3));
    }
    await tester.drag(find.byType(TextScroll), const Offset(-60, 0));

    expect(offset(tester), greaterThan(30));
  });

  group('rampDuration (#42)', () {
    TextScroll ramped(
      TextScrollMode mode, {
      Duration ramp = second,
      Duration? pause,
      int? reps,
    }) => TextScroll(
      text,
      style: style,
      velocity: velocity,
      mode: mode,
      numberOfReps: reps,
      pauseBetween: pause,
      rampDuration: ramp,
    );

    List<double> steps(List<double> offsets) => [
      for (var i = 1; i < offsets.length; i++) offsets[i] - offsets[i - 1],
    ];

    testWidgets('endless: speeds up once, then keeps full speed', (
      tester,
    ) async {
      await mount(tester, ramped(TextScrollMode.endless));
      final offsets = await sample(tester, const Duration(seconds: 6));
      final moves = steps(offsets).where((s) => s > 0).toList();

      expect(moves.first, lessThan(1));
      expect(moves[10], closeTo(2.5, 0.6));
      expect(
        moves.skip(21).where((s) => (s - 5).abs() > 0.3),
        hasLength(lessThan(4)),
      );
    });

    testWidgets('endless: slows down before a pause', (tester) async {
      await mount(tester, ramped(TextScrollMode.endless, pause: second));
      final offsets = await sample(tester, const Duration(seconds: 4));
      final top = offsets.indexOf(maxOf(offsets));

      expect(offsets[top], closeTo(210, 1));
      expect(offsets[top] - offsets[top - 1], lessThan(1));
    });

    testWidgets('bouncing: eases at both ends', (tester) async {
      await mount(
        tester,
        ramped(
          TextScrollMode.bouncing,
          ramp: const Duration(milliseconds: 400),
        ),
      );
      final offsets = await sample(tester, const Duration(seconds: 2));
      final top = offsets.indexOf(maxOf(offsets));

      expect(offsets[top], closeTo(100, 0.5));
      expect(offsets[top] - offsets[top - 2], lessThan(3));
      expect(steps(offsets).reduce(max), closeTo(5, 0.1));
    });

    testWidgets('a trip shorter than its ramps still arrives', (tester) async {
      await mount(
        tester,
        ramped(
          TextScrollMode.bouncing,
          ramp: const Duration(seconds: 10),
          reps: 1,
        ),
      );
      final offsets = await sample(tester, const Duration(seconds: 5));

      expect(maxOf(offsets), closeTo(100, 0.5));
      expect(steps(offsets).reduce(max), lessThanOrEqualTo(5.1));
      expect(offsets.last, 0);
    });
  });

  group('fade in pixels (#36)', () {
    TextScroll faded({
      TextScrollMode mode = TextScrollMode.bouncing,
      TextDirection textDirection = TextDirection.ltr,
      FadeBorderVisibility visibility = FadeBorderVisibility.whereHidden,
    }) => TextScroll(
      '$text$text',
      style: style,
      velocity: velocity,
      mode: mode,
      textDirection: textDirection,
      delayBefore: second,
      pauseOnBounce: second,
      fadedBorder: true,
      fadedBorderPixels: 20,
      fadeBorderVisibility: visibility,
    );
    const edges = [0, 50, 99];
    final faint = lessThan(16);

    for (final width in [100.0, 200.0]) {
      testWidgets('is as wide in a box of $width', (tester) async {
        await mount(
          tester,
          faded(visibility: FadeBorderVisibility.auto),
          width: width,
        );

        expect(await alphasAt(tester, [0, 10, 22]), [
          faint,
          closeTo(134, 10),
          255,
        ]);
      });
    }

    testWidgets('whereHidden: clear where the text rests', (tester) async {
      await mount(tester, faded());
      expect(await alphasAt(tester, edges), [255, 255, faint]);

      await sample(tester, const Duration(milliseconds: 1150));
      expect(await alphasAt(tester, edges), [
        inExclusiveRange(16, 250),
        255,
        faint,
      ]);
      await sample(tester, second);
      expect(await alphasAt(tester, edges), [faint, 255, faint]);

      await sample(tester, const Duration(milliseconds: 2500));
      expect(offset(tester), 300);
      expect(await alphasAt(tester, edges), [faint, 255, 255]);
    });

    testWidgets('whereHidden: rtl is clear on the right at the start', (
      tester,
    ) async {
      await mount(tester, faded(textDirection: TextDirection.rtl));

      expect(await alphasAt(tester, edges), [faint, 255, 255]);
    });

    testWidgets('whereHidden: endless clears before it jumps back', (
      tester,
    ) async {
      await mount(tester, faded(mode: TextScrollMode.endless));
      await tester.pump(const Duration(milliseconds: 1000));
      await sample(tester, const Duration(milliseconds: 2000));
      expect(await alphasAt(tester, edges), [faint, 255, faint]);
      while (offset(tester) < 399) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      while (offset(tester) < 408) {
        await tester.pump(const Duration(milliseconds: 5));
      }

      expect((await alphasAt(tester, [2])).single, greaterThan(200));
    });
  });

  group('rich text (#39)', () {
    InlineSpan title(String name, {double size = 10, Widget? icon}) => TextSpan(
      text: 'ABCDEFGHIJ',
      children: [
        if (icon != null) WidgetSpan(child: icon),
        TextSpan(
          text: name,
          style: TextStyle(fontSize: size),
        ),
      ],
    );
    TextScroll rich(
      InlineSpan span, {
      TextScrollMode mode = TextScrollMode.endless,
      bool selectable = false,
      bool fadedBorder = false,
    }) => TextScroll.rich(
      span,
      style: style,
      velocity: velocity,
      mode: mode,
      selectable: selectable,
      fadedBorder: fadedBorder,
    );

    testWidgets('endless: a round covers the spans at their own sizes', (
      tester,
    ) async {
      await mount(tester, rich(title('KLMNO', size: 20)));
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(shown(tester), 'ABCDEFGHIJKLMNO\u00A0ABCDEFGHIJKLMNO');
      expect(maxOf(offsets), closeTo(210, 10));
    });

    testWidgets('bouncing: scrolls an inline widget to the end', (
      tester,
    ) async {
      const icon = SizedBox(width: 50, height: 10);
      await mount(
        tester,
        rich(title('KLMNO', icon: icon), mode: TextScrollMode.bouncing),
      );
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(maxOf(offsets), closeTo(100, 0.5));
    });

    testWidgets('an equal span rebuilt does not disturb the scroll', (
      tester,
    ) async {
      final offsets = <double>[];
      for (var i = 0; i < 8; i++) {
        await mount(tester, rich(title('KLMNO')));
        offsets.addAll(await sample(tester, const Duration(milliseconds: 200)));
      }

      expect(jumpBacks(offsets), lessThanOrEqualTo(1));
      expect(maxOf(offsets), greaterThan(120));
    });

    testWidgets('a new text or size restarts', (tester) async {
      await mount(tester, rich(title('KLMNO')));
      for (final span in [title('VWXYZ'), title('VWXYZ', size: 30)]) {
        await sample(tester, second);
        expect(offset(tester), greaterThan(50));
        await mount(tester, rich(span));
        await tester.pump();
        expect(offset(tester), 0);
      }
    });

    testWidgets('selectable, faded, and read out once', (tester) async {
      final semantics = tester.ensureSemantics();
      await mount(
        tester,
        rich(title('KLMNO'), selectable: true, fadedBorder: true),
      );
      final offsets = await sample(tester, second);

      expect(maxOf(offsets), greaterThan(50));
      expect(
        find.semantics.byPredicate(
          (node) => '${node.label}${node.value}'.contains('ABCDEFGHIJKLMNO'),
        ),
        findsOne,
      );
      semantics.dispose();
    });
  });

  group('keepPositionOnTextChange (#37)', () {
    TextScroll keep(
      String content, {
      TextScrollMode mode = TextScrollMode.endless,
      Duration? pause,
      int? reps,
    }) => TextScroll(
      content,
      style: style,
      velocity: velocity,
      mode: mode,
      numberOfReps: reps,
      pauseOnBounce: pause,
      keepPositionOnTextChange: true,
    );
    final longer = '${text}UVWXYZ';

    testWidgets('a countdown of one width never breaks the scroll', (
      tester,
    ) async {
      await mount(tester, keep('ABCDEFGHIJKLMNOPQ 99'));
      final offsets = <double>[];
      for (var i = 98; i > 58; i--) {
        await mount(tester, keep('ABCDEFGHIJKLMNOPQ $i'));
        offsets.addAll(await sample(tester, const Duration(milliseconds: 100)));
      }

      expect(maxOf(offsets), closeTo(210, 6));
      expect(jumpBacks(offsets), 1);
      expect(shown(tester), startsWith('ABCDEFGHIJKLMNOPQ 59'));
    });

    testWidgets('without it the same countdown restarts every time', (
      tester,
    ) async {
      final offsets = <double>[];
      for (var i = 9; i > 0; i--) {
        await mount(tester, scroll(content: 'ABCDEFGHIJKLMNOPQR $i'));
        offsets.addAll(await sample(tester, const Duration(milliseconds: 400)));
      }

      expect(maxOf(offsets), lessThan(45));
    });

    testWidgets('endless: a longer text moves on and gets a longer round', (
      tester,
    ) async {
      await mount(tester, keep(text));
      final offsets = await sample(tester, second);
      await mount(tester, keep(longer));
      offsets.addAll(await sample(tester, const Duration(seconds: 4)));

      expect(shown(tester), '$longer\u00A0$longer');
      expect(maxOf(offsets), closeTo(270, 6));
      expect(jumpBacks(offsets), 1);
      final steps = [for (var i = 5; i < 45; i++) offsets[i] - offsets[i - 1]];
      expect(steps.where((s) => (s - 5).abs() > 0.5), hasLength(lessThan(2)));
    });

    testWidgets('endless: a shorter text keeps its place in the round', (
      tester,
    ) async {
      await mount(tester, keep(longer));
      await sample(tester, const Duration(milliseconds: 2500));
      final before = offset(tester);
      expect(before, greaterThan(210));
      await mount(tester, keep(text));
      await tester.pump();
      expect(offset(tester), closeTo(before - 210, 1));

      await sample(tester, second);
      expect(offset(tester), closeTo(before - 110, 6));
    });

    testWidgets('bouncing: goes on in its direction to the new end', (
      tester,
    ) async {
      await mount(tester, keep(text, mode: TextScrollMode.bouncing));
      await sample(tester, const Duration(milliseconds: 500));
      await mount(tester, keep(longer, mode: TextScrollMode.bouncing));
      final out = await sample(tester, const Duration(milliseconds: 1800));
      expect(maxOf(out), closeTo(160, 5));

      final before = offset(tester);
      await mount(tester, keep(text, mode: TextScrollMode.bouncing));
      final back = await sample(tester, const Duration(milliseconds: 500));
      expect(back.first, lessThan(before));
      expect(jumpBacks(back), back.length - 1);
    });

    testWidgets('text that starts to fit stops, and one that stops scrolls', (
      tester,
    ) async {
      for (final mode in TextScrollMode.values) {
        await mount(tester, keep(text, mode: mode));
        await sample(tester, second);
        await mount(tester, keep('ABC', mode: mode));
        await tester.pump();
        expect(await sample(tester, second), everyElement(0));
        expect(shown(tester), 'ABC');

        await mount(tester, keep(text, mode: mode));
        expect(maxOf(await sample(tester, second)), greaterThan(50));
      }
    });

    testWidgets('numberOfReps counts on through a change', (tester) async {
      await mount(tester, keep(text, reps: 1));
      final offsets = await sample(tester, second);
      await mount(tester, keep(longer, reps: 1));
      offsets.addAll(await sample(tester, const Duration(seconds: 5)));

      expect(jumpBacks(offsets), 1);
      expect(offsets.last, 0);
    });

    testWidgets('a change during pauseOnBounce pauses once, at the new end', (
      tester,
    ) async {
      Widget paused(String content) =>
          keep(content, mode: TextScrollMode.bouncing, pause: second);
      await mount(tester, paused(text));
      await sample(tester, const Duration(milliseconds: 1500));
      expect(offset(tester), 100);
      await mount(tester, paused(longer));
      final offsets = await sample(tester, const Duration(milliseconds: 2500));

      expect(longestRunAt(offsets, 100), lessThan(3));
      expect(longestRunAt(offsets, 160), closeTo(20, 2));
    });
  });

  testWidgets('keepPositionOnTextChange: a new text does not take the finger', (
    tester,
  ) async {
    TextScroll keep(String content) => TextScroll(
      content,
      style: style,
      velocity: velocity,
      numberOfReps: 1,
      draggableWhenDone: true,
      keepPositionOnTextChange: true,
    );
    await mount(tester, keep(text));
    await sample(tester, const Duration(seconds: 3));
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(TextScroll)),
    );
    await finger.moveBy(const Offset(-40, 0));
    await tester.pump(tick);
    final before = offset(tester);
    await mount(tester, keep('${text}UV'));
    await finger.moveBy(const Offset(-20, 0));
    await tester.pump(tick);

    expect(offset(tester), closeTo(before + 20, 1));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('keeps its place, also when changed as the text is doubled', (
    tester,
  ) async {
    TextScroll keep(String content) => TextScroll(
      content,
      style: style,
      velocity: velocity,
      keepPositionOnTextChange: true,
    );
    await mount(tester, keep(text));
    await mount(tester, keep('${text}UVWXYZ'));

    expect(
      maxOf(await sample(tester, const Duration(seconds: 4))),
      closeTo(270, 6),
    );
  });

  group('singleLine', () {
    for (final mode in TextScrollMode.values) {
      testWidgets('${mode.name}: scrolls the lines as one', (tester) async {
        await mount(
          tester,
          TextScroll(
            'ABCDEFGH\n  IJKLMNOP\r\nQR\n',
            style: style,
            velocity: velocity,
            mode: mode,
            singleLine: true,
          ),
        );
        expect(tester.getSize(find.byType(TextScroll)).height, 10);
        final offsets = await sample(tester, const Duration(seconds: 3));

        expect(shown(tester), startsWith('ABCDEFGH IJKLMNOP QR'));
        expect(
          maxOf(offsets),
          closeTo(mode == TextScrollMode.endless ? 210 : 100, 6),
        );
      });
    }

    testWidgets('off by default', (tester) async {
      await mount(tester, scroll(content: 'ABC\nDEF'));

      expect(shown(tester), 'ABC\nDEF');
      expect(tester.getSize(find.byType(TextScroll)).height, 20);
    });
  });

  for (final (quiet, hears) in [(false, isPositive), (true, isZero)]) {
    testWidgets(
      'absorbScrollNotifications: $quiet, a listener around it hears the scroll or not',
      (tester) async {
        var heard = 0;
        await mount(
          tester,
          NotificationListener<Notification>(
            onNotification: (notification) {
              if (notification is ScrollNotification ||
                  notification is ScrollMetricsNotification) {
                heard++;
              }
              return false;
            },
            child: TextScroll(
              text,
              style: style,
              velocity: velocity,
              absorbScrollNotifications: quiet,
            ),
          ),
        );
        final offsets = await sample(tester, const Duration(seconds: 3));

        expect(maxOf(offsets), closeTo(210, 6));
        expect(heard, hears);
      },
    );
  }

  group('paused', () {
    TextScroll pausable(TextScrollMode mode, {bool paused = false}) =>
        TextScroll(
          text,
          style: style,
          velocity: velocity,
          mode: mode,
          paused: paused,
        );

    for (final (mode, before) in [
      (TextScrollMode.endless, 500),
      (TextScrollMode.bouncing, 500),
      (TextScrollMode.bouncing, 1500),
    ]) {
      testWidgets('${mode.name}: holds at $before ms and goes on from there', (
        tester,
      ) async {
        await mount(tester, pausable(mode));
        final moving = await sample(tester, Duration(milliseconds: before));
        final step = moving.last - moving[moving.length - 2];
        await mount(tester, pausable(mode, paused: true));
        final held = offset(tester);
        expect(await sample(tester, second), everyElement(held));

        await mount(tester, pausable(mode));
        final after = await sample(tester, const Duration(milliseconds: 300));
        expect(after.last - held, closeTo(step * 5, 6));
      });
    }

    testWidgets('from the start: scrolls once it is lifted', (tester) async {
      await mount(tester, pausable(TextScrollMode.endless, paused: true));
      expect(await sample(tester, second), everyElement(0));

      await mount(tester, pausable(TextScrollMode.endless));
      expect(
        maxOf(await sample(tester, const Duration(seconds: 3))),
        closeTo(210, 6),
      );
    });
  });

  group('respectReducedMotion', () {
    for (final (label, features) in [
      ('disableAnimations', FakeAccessibilityFeatures(disableAnimations: true)),
      ('reduceMotion', FakeAccessibilityFeatures(reduceMotion: true)),
    ]) {
      for (final respect in [true, false]) {
        testWidgets('$respect under $label', (tester) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue = features;
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await mount(
            tester,
            TextScroll(
              text,
              style: style,
              velocity: velocity,
              respectReducedMotion: respect,
            ),
          );
          final offsets = await sample(tester, second);

          expect(maxOf(offsets), respect ? 0 : greaterThan(50));

          tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
          expect(maxOf(await sample(tester, second)), greaterThan(50));
        });
      }
    }
  });

  testWidgets('paused after the last round adds no round', (tester) async {
    for (final paused in [false, true, false]) {
      await mount(
        tester,
        TextScroll(
          text,
          style: style,
          velocity: velocity,
          numberOfReps: 1,
          pauseBetween: const Duration(seconds: 2),
          paused: paused,
        ),
      );
      await sample(tester, const Duration(milliseconds: 2600));
      expect(offset(tester), 0);
    }
  });

  group('options together', () {
    TextScroll text20({
      String content = text,
      TextScrollMode mode = TextScrollMode.endless,
      int? reps,
      bool paused = false,
      bool respectReducedMotion = false,
      Duration? ramp,
    }) => TextScroll(
      content,
      style: style,
      velocity: velocity,
      mode: mode,
      numberOfReps: reps,
      draggableWhenDone: true,
      paused: paused,
      respectReducedMotion: respectReducedMotion,
      rampDuration: ramp,
      keepPositionOnTextChange: true,
    );
    Future<void> drag(WidgetTester tester) async {
      await tester.drag(find.byType(TextScroll), const Offset(-60, 0));
      await tester.pumpAndSettle();
    }

    testWidgets('drag and pause: a pause stops the scroll, not the finger '
        'after the last round', (tester) async {
      await mount(tester, text20(reps: 1));
      await sample(tester, const Duration(milliseconds: 500));
      await mount(tester, text20(reps: 1, paused: true));
      final held = offset(tester);
      await drag(tester);
      expect(offset(tester), held);

      await mount(tester, text20(reps: 1));
      await sample(tester, const Duration(seconds: 3));
      expect(offset(tester), 0);
      await mount(tester, text20(reps: 1, paused: true));
      await drag(tester);
      final left = offset(tester);
      expect(left, greaterThan(30));
      await mount(tester, text20(reps: 1));
      expect(await sample(tester, second), everyElement(left));
    });

    testWidgets('drag and pause: a round cut short while paused goes back to '
        'the start', (tester) async {
      await mount(tester, text20());
      await sample(tester, second);
      await mount(tester, text20(reps: 0));
      await mount(tester, text20(reps: 0, paused: true));
      await mount(tester, text20(reps: 0));

      expect(await sample(tester, second), everyElement(0));
    });

    testWidgets('drag and reduced motion: draggable at once, starts over when '
        'motion is back', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await mount(tester, text20(respectReducedMotion: true));
      expect(await sample(tester, second), everyElement(0));
      expect(shown(tester), text);
      await drag(tester);
      final left = offset(tester);
      expect(left, greaterThan(30));
      expect(await sample(tester, second), everyElement(left));

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(offset(tester), 0);
      expect(
        maxOf(await sample(tester, const Duration(seconds: 3))),
        closeTo(210, 6),
      );
    });

    testWidgets('reduced motion in the middle of a round goes back to the '
        'start', (tester) async {
      await mount(tester, text20(respectReducedMotion: true));
      await sample(tester, second);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();

      expect(await sample(tester, second), everyElement(0));
      expect(shown(tester), text);
    });

    for (final mode in TextScrollMode.values) {
      testWidgets('${mode.name}: ramp and a kept place: a longer text does not '
          'slow the scroll down', (tester) async {
        await mount(tester, text20(mode: mode, ramp: second));
        await sample(tester, const Duration(milliseconds: 1200));
        final before = offset(tester);
        await mount(
          tester,
          text20(content: '$text$text', mode: mode, ramp: second),
        );
        await sample(tester, const Duration(milliseconds: 300));

        expect(offset(tester) - before, closeTo(30, 6));
      });
    }

    testWidgets('ramp and pause: speeds up again from the held place', (
      tester,
    ) async {
      await mount(tester, text20(ramp: second));
      await sample(tester, const Duration(milliseconds: 1500));
      await mount(tester, text20(ramp: second, paused: true));
      await sample(tester, second);
      final held = offset(tester);
      await mount(tester, text20(ramp: second));
      await sample(tester, const Duration(milliseconds: 200));

      expect(offset(tester) - held, inExclusiveRange(0, 5));
    });

    testWidgets('fade and rich text: clear at the start, faded at the end', (
      tester,
    ) async {
      TextScroll rich(String name) => TextScroll.rich(
        TextSpan(
          text: 'ABCDEFGHIJ',
          children: [
            TextSpan(text: name, style: const TextStyle(fontSize: 20)),
          ],
        ),
        style: style,
        velocity: velocity,
        delayBefore: second,
        fadedBorder: true,
        fadedBorderPixels: 20,
        fadeBorderVisibility: FadeBorderVisibility.whereHidden,
        keepPositionOnTextChange: true,
      );
      await mount(tester, rich('KLMNO'));
      final edges = await alphasAt(tester, [2, 99]);
      expect(edges.first, 255);
      expect(edges.last, lessThan(40));

      await sample(tester, const Duration(milliseconds: 1500));
      final before = offset(tester);
      expect(before, greaterThan(30));
      await mount(tester, rich('PQRST'));
      await tester.pump(tick);
      expect(offset(tester), closeTo(before + 5, 6));
    });
  });

  group('a font that loads late', () {
    Future<void> load(WidgetTester tester, String family, String file) =>
        tester.runAsync(() async {
          final font = File(
            '${Platform.environment['FLUTTER_ROOT']}'
            '/bin/cache/artifacts/material_fonts/$file',
          );
          await (FontLoader(
            family,
          )..addFont(font.readAsBytes().then(ByteData.sublistView))).load();
        });

    for (final mode in TextScrollMode.values) {
      for (final selectable in [false, true]) {
        for (final (label, narrowFirst) in [
          ('wider', true),
          ('narrower', false),
        ]) {
          testWidgets('$label, ${mode.name}, selectable: $selectable', (
            tester,
          ) async {
            const files = ['RobotoCondensed-Light.ttf', 'Roboto-Black.ttf'];
            final family = 'late $label ${mode.name} $selectable';
            await load(tester, '$family first', files[narrowFirst ? 0 : 1]);
            const content = 'Now playing now';
            final late = TextStyle(
              fontFamily: family,
              fontFamilyFallback: ['$family first'],
              fontSize: 14,
              letterSpacing: 0,
            );
            await mount(
              tester,
              scroll(
                content: content,
                textStyle: late,
                mode: mode,
                selectable: selectable,
              ),
            );
            await sample(tester, second);
            await load(tester, family, files[narrowFirst ? 1 : 0]);
            await sample(tester, const Duration(seconds: 3));
            final reach = maxOf(
              await sample(tester, const Duration(seconds: 3)),
            );

            if (narrowFirst) {
              expect(reach, greaterThan(5));
            } else {
              expect(reach, 0);
            }
            expect(
              tester.getSize(find.byType(TextScroll)).height,
              lessThan(20),
            );
          });
        }
      }
    }
  });

  for (final mode in TextScrollMode.values) {
    testWidgets('${mode.name}: grows in height inside IntrinsicHeight', (
      tester,
    ) async {
      final row = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: scroll(mode: mode))],
        ),
      );
      Widget page(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: row,
      );
      await mount(tester, page(1));
      await sample(tester, second);
      await mount(tester, page(3));
      await tester.pump();

      expect(tester.getSize(find.byType(TextScroll)).height, 30);
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('${direction.name}: a screen reader has the text all round', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await mount(tester, scroll(textDirection: direction, intervalSpaces: 10));
      for (var i = 0; i < 80; i++) {
        await tester.pump(tick);
        expect(
          find.semantics.byLabel(text).evaluate().single,
          isSemantics(label: text, isHidden: false),
          reason: '${offset(tester)}',
        );
      }
      semantics.dispose();
    });
  }

  group('a kept-alive row off screen', () {
    late ScrollController list;
    late ValueNotifier<TextScroll> row;

    Future<void> pass(WidgetTester tester, Duration duration) async {
      for (var at = Duration.zero; at < duration; at += tick) {
        await tester.pump(tick);
      }
    }

    Future<void> mountList(WidgetTester tester, TextScroll first) async {
      list = ScrollController();
      row = ValueNotifier(first);
      addTearDown(list.dispose);
      addTearDown(row.dispose);
      await mount(
        tester,
        SelectionArea(
          child: SizedBox(
            height: 100,
            child: ListView(
              controller: list,
              children: [
                KeepAliveRow(
                  child: ValueListenableBuilder(
                    valueListenable: row,
                    builder: (_, value, _) => value,
                  ),
                ),
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 100, child: Text('$i')),
              ],
            ),
          ),
        ),
      );
    }

    for (final (label, before, after) in [
      ('a last round', scroll(numberOfReps: 1), scroll(numberOfReps: 1)),
      ('a new mode', scroll(), scroll(mode: TextScrollMode.bouncing)),
      ('no rounds', scroll(), scroll(numberOfReps: 0)),
      ('a new text', scroll(), scroll(content: 'ABC')),
    ]) {
      testWidgets('$label does not throw in a SelectionArea', (tester) async {
        await mountList(tester, before);
        await sample(tester, second);
        list.jumpTo(3000);
        await tester.pump();
        row.value = after;
        await pass(tester, const Duration(seconds: 3));
        list.jumpTo(0);
        await tester.pump();
        await sample(tester, const Duration(seconds: 3));
      });
    }

    testWidgets('holds without a frame and goes on once back', (tester) async {
      await mountList(tester, scroll(numberOfReps: 1));
      await sample(tester, second);
      list.jumpTo(3000);
      await pass(tester, second);
      expect(tester.binding.hasScheduledFrame, isFalse);
      list.jumpTo(0);
      await tester.pump();
      final offsets = await sample(tester, const Duration(seconds: 3));

      expect(offsets.first, closeTo(100, 15));
      expect(maxOf(offsets), closeTo(210, 6));
    });

    testWidgets('keeps its place through a new text', (tester) async {
      TextScroll keep(String content) => TextScroll(
        content,
        style: style,
        velocity: velocity,
        keepPositionOnTextChange: true,
      );
      await mountList(tester, keep(text));
      await sample(tester, second);
      list.jumpTo(3000);
      await pass(tester, second);
      row.value = keep('${text}UVW');
      await pass(tester, second);
      list.jumpTo(0);
      await tester.pump();

      expect(
        (await sample(tester, const Duration(milliseconds: 100))).first,
        closeTo(100, 15),
      );
    });

    testWidgets('is back at the start once its rounds are taken away', (
      tester,
    ) async {
      await mountList(tester, scroll());
      await sample(tester, second);
      list.jumpTo(3000);
      await pass(tester, second);
      row.value = scroll(numberOfReps: 0);
      list.jumpTo(0);
      await tester.pump();
      await sample(tester, second);

      expect(offset(tester), 0);
      expect(shown(tester), text);
    });

    testWidgets('keeps its only round when delayBefore ends there', (
      tester,
    ) async {
      await mountList(tester, scroll(numberOfReps: 1, delayBefore: second));
      list.jumpTo(3000);
      await pass(tester, const Duration(seconds: 5));
      list.jumpTo(0);
      await tester.pump();

      expect(
        maxOf(await sample(tester, const Duration(seconds: 3))),
        closeTo(210, 6),
      );
    });
  });

  group('waits', () {
    const wait = Duration(seconds: 4);
    for (final (label, content, start, at) in [
      ('delayBefore', scroll(delayBefore: wait), Duration.zero, 0.0),
      (
        'pauseBetween',
        scroll(pauseBetween: wait),
        const Duration(milliseconds: 2100),
        0.0,
      ),
      (
        'pauseOnBounce',
        scroll(mode: TextScrollMode.bouncing, pauseOnBounce: wait),
        second,
        100.0,
      ),
    ]) {
      testWidgets('$label: a muted TickerMode stops it, the rest follows', (
        tester,
      ) async {
        Widget page({required bool enabled}) =>
            TickerMode(enabled: enabled, child: content);
        final timers = await mountTimed(tester, page(enabled: true));
        await sample(tester, start + const Duration(seconds: 3));
        expect(offset(tester), at);
        await mount(tester, page(enabled: false));
        await sample(tester, const Duration(seconds: 10));
        expect(timers.where((timer) => timer.isActive), isEmpty);
        await mount(tester, page(enabled: true));

        await sample(tester, const Duration(milliseconds: 700));
        expect(offset(tester), at);
        await sample(tester, const Duration(milliseconds: 700));
        expect(offset(tester), isNot(at));
      });
    }

    testWidgets("delayBefore: counts from the app's first frame", (
      tester,
    ) async {
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      final content = scroll(delayBefore: wait);
      tester.binding
        ..attachRootWidget(
          tester.binding.wrapWithDefaultView(
            MaterialApp(
              home: Center(
                child: SizedBox(
                  width: 100,
                  child: ValueListenableBuilder(
                    valueListenable: enabled,
                    builder: (_, value, _) =>
                        TickerMode(enabled: value, child: content),
                  ),
                ),
              ),
            ),
          ),
        )
        ..handleBeginFrame(Duration.zero);
      await tester.idle();
      tester.binding.handleDrawFrame();
      await sample(tester, const Duration(seconds: 3));
      enabled.value = false;
      await sample(tester, second);
      enabled.value = true;

      await sample(tester, const Duration(milliseconds: 700));
      expect(offset(tester), 0);
      await sample(tester, const Duration(milliseconds: 700));
      expect(offset(tester), greaterThan(0));
    });

    testWidgets('delayBefore: no timer behind text that fits', (tester) async {
      final timers = await mountTimed(
        tester,
        scroll(content: 'ABC', delayBefore: const Duration(seconds: 10)),
      );
      await sample(tester, second);

      expect(timers.where((timer) => timer.isActive), isEmpty);
    });

    testWidgets('pauseBetween: ends with the last round taken away', (
      tester,
    ) async {
      TextScroll paused(int reps) =>
          scroll(numberOfReps: reps, pauseBetween: const Duration(seconds: 10));
      final timers = await mountTimed(tester, paused(3));
      await sample(tester, const Duration(seconds: 3));
      await mount(tester, paused(1));
      await sample(tester, const Duration(milliseconds: 100));

      expect(timers.where((timer) => timer.isActive), isEmpty);
      expect(shown(tester), text);
    });

    testWidgets('pauseOnBounce: once, at the new end of a narrowed box', (
      tester,
    ) async {
      Widget box() => scroll(
        mode: TextScrollMode.bouncing,
        pauseOnBounce: const Duration(seconds: 2),
      );
      await mount(tester, box());
      await sample(tester, const Duration(milliseconds: 1500));
      await mount(tester, box(), width: 50);
      final offsets = await sample(tester, const Duration(seconds: 4));

      expect(offsets.where((o) => o == 100).length, lessThan(3));
      expect(offsets.where((o) => o == 150).length, closeTo(40, 3));
    });
  });

  group('the last round taken away', () {
    for (final (label, mode, at, end) in [
      ('mid-round', TextScrollMode.endless, 800, 210.0),
      ('on the bounce', TextScrollMode.bouncing, 1500, 100.0),
    ]) {
      testWidgets('$label: finishes the round', (tester) async {
        TextScroll reps(int? value) =>
            scroll(mode: mode, numberOfReps: value, pauseOnBounce: second);
        await mount(tester, reps(null));
        await sample(tester, Duration(milliseconds: at));
        final before = offset(tester);
        await mount(tester, reps(0));
        final offsets = await sample(tester, const Duration(seconds: 4));

        expect(offsets.first, closeTo(before, 6));
        expect(maxOf(offsets), closeTo(end, 6));
        expect(offsets.last, 0);
        expect(shown(tester), text);
      });
    }

    testWidgets('while held: returns to the start', (tester) async {
      Widget page({required bool enabled, int? reps}) => TickerMode(
        enabled: enabled,
        child: scroll(numberOfReps: reps),
      );
      await mount(tester, page(enabled: true));
      await sample(tester, second);
      await mount(tester, page(enabled: false));
      await mount(tester, page(enabled: false, reps: 0));
      await mount(tester, page(enabled: true, reps: 0));
      await sample(tester, second);

      expect(offset(tester), 0);
      expect(shown(tester), text);
    });
  });

  testWidgets('text at rest because its round is empty can be selected', (
    tester,
  ) async {
    const lines = 'ABC\nABCDEFGHIJKLMNOPQRST\nABC';
    SelectedContent? selected;
    await mount(
      tester,
      SelectionArea(
        onSelectionChanged: (content) => selected = content,
        child: scroll(content: lines),
      ),
    );
    await sample(tester, second);
    tester
        .state<SelectableRegionState>(find.byType(SelectableRegion))
        .selectAll();
    await tester.pump();

    expect(selected?.plainText, lines);
  });

  group('dispose', () {
    testWidgets('unmounting mid-scroll leaves no timer running', (
      tester,
    ) async {
      await mount(tester, scroll());
      await sample(tester, second);
      await tester.pumpWidget(const SizedBox());
    });

    for (final (name, widget) in [
      ('delayBefore', scroll(delayBefore: const Duration(seconds: 10))),
      ('pauseBetween', scroll(pauseBetween: const Duration(seconds: 10))),
      (
        'pauseOnBounce',
        scroll(
          mode: TextScrollMode.bouncing,
          pauseOnBounce: const Duration(seconds: 10),
        ),
      ),
    ]) {
      testWidgets('unmounting during $name leaves no timer running', (
        tester,
      ) async {
        await mount(tester, widget);
        await sample(tester, const Duration(milliseconds: 2500));
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
