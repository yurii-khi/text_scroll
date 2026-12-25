import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_scroll/text_scroll.dart';

/// What the test page shows. [child] is kept until one of its own parameters
/// changes, so that a change around it reaches it by inheritance only.
class Scene {
  double width = 100;
  double? height;
  double fontSize = 10;
  double scale = 1;
  bool enabled = true;
  bool intrinsicHeight = false;

  String text = letters;
  TextScrollMode mode = TextScrollMode.endless;
  int? numberOfReps;
  double velocity = 100;
  bool selectable = false;
  bool fadedBorder = false;
  bool ownStyle = false;
  Duration? delayBefore;
  Duration? pause;
  Duration? ramp;
  bool rich = false;
  bool singleLine = false;
  bool keepsPosition = false;
  bool paused = false;
  bool drags = false;
  bool quiet = false;
  bool clearsEdges = false;
  bool respectsMotion = false;
  bool lessMotion = false;
  TextAlign? textAlign;

  late TextScroll child = build();

  TextScroll build() {
    final fadeBorderVisibility = clearsEdges
        ? FadeBorderVisibility.whereHidden
        : FadeBorderVisibility.auto;
    final speed = Velocity(pixelsPerSecond: Offset(velocity, 0));
    final style = ownStyle ? const TextStyle(fontSize: 12) : null;
    return rich
        ? TextScroll.rich(
            TextSpan(text: text),
            mode: mode,
            numberOfReps: numberOfReps,
            velocity: speed,
            selectable: selectable,
            fadedBorder: fadedBorder,
            fadeBorderVisibility: fadeBorderVisibility,
            style: style,
            delayBefore: delayBefore,
            pauseBetween: pause,
            pauseOnBounce: pause,
            textAlign: textAlign,
            rampDuration: ramp,
            keepPositionOnTextChange: keepsPosition,
            paused: paused,
            draggableWhenDone: drags,
            absorbScrollNotifications: quiet,
            respectReducedMotion: respectsMotion,
          )
        : TextScroll(
            text,
            mode: mode,
            numberOfReps: numberOfReps,
            velocity: speed,
            selectable: selectable,
            fadedBorder: fadedBorder,
            fadeBorderVisibility: fadeBorderVisibility,
            style: style,
            delayBefore: delayBefore,
            pauseBetween: pause,
            pauseOnBounce: pause,
            textAlign: textAlign,
            rampDuration: ramp,
            singleLine: singleLine,
            keepPositionOnTextChange: keepsPosition,
            paused: paused,
            draggableWhenDone: drags,
            absorbScrollNotifications: quiet,
            respectReducedMotion: respectsMotion,
          );
  }

  String get line => singleLine && !rich ? text.replaceAll('\n', ' ') : text;

  bool get still => respectsMotion && lessMotion;

  double widthOf(String text) =>
      text.split('\n').map((line) => line.length).reduce(max) *
      (ownStyle ? 12 : fontSize) *
      scale;

  double get hidden => widthOf(line) - width;

  double get trip => mode == TextScrollMode.bouncing
      ? hidden
      : widthOf('$line\u00A0$line') - widthOf(line);

  Duration get round {
    final legs = mode == TextScrollMode.bouncing ? 2 : 1;
    return (Duration(milliseconds: trip * 1000 ~/ velocity) +
            (pause ?? Duration.zero) +
            (ramp ?? Duration.zero)) *
        legs;
  }

  bool get moves =>
      !still &&
      width > 0 &&
      hidden > 0.5 &&
      trip > 0.5 &&
      velocity > 0 &&
      numberOfReps != 0;

  bool get scrolls => moves && numberOfReps == null;

  /// Whether single steps can be told apart at 20 frames a second.
  bool get isMeasurable =>
      moves && trip * 20 > velocity * 4 * (ramp == null ? 1 : 5);

  /// What the box shows while the text scrolls, or rests.
  String shown({required bool scrolling}) =>
      scrolling && mode == TextScrollMode.endless ? '$line\u00A0$line' : line;

  double heightOf(String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: ownStyle ? 12 : fontSize),
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.linear(scale),
    )..layout();
    addTearDown(painter.dispose);
    return painter.height;
  }

  @override
  String toString() =>
      '${text.replaceAll('\n', r'\n')} in $width x $height, font $fontSize '
      'x $scale, own $ownStyle, $mode, reps $numberOfReps, velocity $velocity, '
      'selectable $selectable, fade $fadedBorder, delay $delayBefore, '
      'pause $pause, ramp $ramp, rich $rich, single $singleLine, '
      'keeps $keepsPosition, drags $drags, quiet $quiet, still $still, '
      'align $textAlign, intrinsic height $intrinsicHeight';
}

const second = Duration(seconds: 1);
const letters = 'ABCDEFGHIJKLMNOPQRST';
const texts = [
  'ABC',
  'ABCDEFGH',
  letters,
  '${letters}UVWXYZ',
  'ABCDEFGHI\n$letters\nABCDEFGHIJK',
  'ABC\n$letters\nABC',
];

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

Widget selectable({
  required bool on,
  required ValueChanged<SelectedContent?> onChanged,
  required Widget child,
}) => on ? SelectionArea(onSelectionChanged: onChanged, child: child) : child;

Widget stretched({required bool on, required Widget child}) => on
    ? IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: child)],
        ),
      )
    : child;

class Page {
  Page(this.tester);

  final WidgetTester tester;
  final scene = Scene();
  final changes = ValueNotifier(0);
  final list = ScrollController();
  final timers = <Timer>[];
  String? selected;

  Future<void> mount({required bool selectionArea}) => tester.pumpWidget(
    MaterialApp(
      home: selectable(
        on: selectionArea,
        onChanged: (content) => selected = content?.plainText,
        child: ListView(
          controller: list,
          children: [
            KeepAliveRow(
              child: ListenableBuilder(
                listenable: changes,
                builder: (_, _) => Container(
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MediaQuery(
                    data: MediaQueryData(
                      disableAnimations: scene.lessMotion,
                      textScaler: TextScaler.linear(scene.scale),
                    ),
                    child: DefaultTextStyle(
                      style: TextStyle(fontSize: scene.fontSize),
                      child: TickerMode(
                        enabled: scene.enabled,
                        child: SizedBox(
                          width: scene.width,
                          height: scene.height,
                          child: stretched(
                            on: scene.intrinsicHeight,
                            child: scene.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (var i = 0; i < 40; i++) const SizedBox(height: 100),
          ],
        ),
      ),
    ),
  );

  void change(Random random) {
    T pick<T>(List<T> values) => values[random.nextInt(values.length)];
    const pauses = [null, Duration.zero, Duration(milliseconds: 700)];
    final parameters = [
      () => scene.text = pick(texts),
      () => scene.text = pick(texts),
      () => scene.mode = pick(TextScrollMode.values),
      () => scene.numberOfReps = pick([null, null, 0, 1, 2]),
      () => scene.velocity = pick([100, 100, 250, 0, -50, 1e7]),
      () => scene.selectable = random.nextBool(),
      () => scene.fadedBorder = random.nextBool(),
      () => scene.ownStyle = random.nextBool(),
      () => scene.pause = pick(pauses),
      () => scene.ramp = pick([null, const Duration(milliseconds: 300)]),
      () => scene.rich = random.nextBool(),
      () => scene.singleLine = random.nextBool(),
      () => scene.keepsPosition = random.nextBool(),
      () => scene.paused = random.nextBool(),
      () => scene.drags = random.nextBool(),
      () => scene.quiet = random.nextBool(),
      () => scene.clearsEdges = random.nextBool(),
      () => scene.respectsMotion = random.nextBool(),
    ];
    final surroundings = [
      () => scene.width = pick([0, 5, 60, 100, 199.8, 200, 250]),
      () => scene.height = pick([null, 20, 40]),
      () => scene.fontSize = pick([0.3, 7, 10, 20]),
      () => scene.scale = pick([0.5, 1, 2]),
      () => scene.enabled = random.nextBool(),
      () => scene.lessMotion = random.nextBool(),
      () => list.jumpTo(pick([0, 3000])),
    ];
    if (random.nextBool()) {
      pick(parameters)();
      scene.child = scene.build();
    } else {
      pick(surroundings)();
    }
    changes.value++;
  }

  void show(bool enabled) {
    scene.enabled = enabled;
    changes.value++;
  }

  double get offset => controller.offset;

  ScrollController get controller => tester
      .widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView, skipOffstage: false),
      )
      .controller!;

  String get shown => tester
      .widget<RichText>(
        find.descendant(
          of: find.byType(TextScroll),
          matching: find.byType(RichText),
        ),
      )
      .text
      .toPlainText();
}

/// The runs of equal offsets that begin and end within [offsets], in frames.
List<(double, int)> rests(List<double> offsets) {
  final runs = <(double, int)>[];
  for (final offset in offsets) {
    if (runs.isNotEmpty && runs.last.$1 == offset) {
      runs.last = (offset, runs.last.$2 + 1);
    } else {
      runs.add((offset, 1));
    }
  }
  return [
    for (var i = 1; i < runs.length - 1; i++)
      if (runs[i].$2 > 1) runs[i],
  ];
}

void checkLook(Page page, {required bool scrolling}) {
  final scene = page.scene;
  final tester = page.tester;
  final reason = '$scene';
  final shown = scene.shown(scrolling: scrolling);
  expect(page.shown, shown, reason: reason);
  expect(
    tester.getSize(find.byType(TextScroll)).height,
    closeTo(
      scene.height ??
          scene.heightOf(scene.intrinsicHeight ? scene.line : shown),
      1,
    ),
    reason: reason,
  );
  if (scene.hidden <= 0.5) {
    expect(
      tester.getSize(find.byType(RichText)).width,
      closeTo(scene.width, 0.5),
      reason: reason,
    );
  }

  if (scene.width < 60 || scene.fontSize < 5) return;
  final nodes = find.semantics.byPredicate((node) {
    final read = '${node.label}${node.value}';
    return read.contains(scene.line) && !node.flagsCollection.isHidden;
  });
  expect(nodes, findsOne, reason: reason);
  final node = nodes.evaluate().single;
  expect('${node.label}${node.value}', scene.line, reason: reason);
}

/// Checks how fast the text moves, how long it rests and how many rounds it
/// takes, from a start of its own. None of it changes when the page is hidden for
/// a while.
Future<void> checkRounds(Page page, Random random) async {
  final scene = page.scene;
  const frame = Duration(milliseconds: 50);
  final reason = '$scene';
  final rounds = scene.numberOfReps ?? 2;
  final offsets = <double>[];
  final step = scene.velocity / 20;
  final time = second * 2 + scene.round * (rounds + 1);
  final frames = time.inMilliseconds ~/ frame.inMilliseconds;
  final hiddenAt = random.nextInt(frames ~/ 2);
  for (var i = 0; i < frames; i++) {
    await page.tester.pump(frame);
    offsets.add(page.offset);
    if (i != hiddenAt) continue;

    page.show(false);
    await page.tester.pump();
    final held = page.offset;
    for (var i = 0; i < 3; i++) {
      await page.tester.pump(second);
    }
    expect(page.offset, held, reason: reason);
    expect(page.timers.where((t) => t.isActive), isEmpty, reason: reason);
    page.show(true);
    await page.tester.pump();
    await page.tester.pump(frame);
    if (held > step * 2 && held < scene.trip - step * 2) {
      expect(page.offset, closeTo(held, step * 1.5), reason: reason);
    }
  }

  final steps = [
    for (var i = 1; i < offsets.length; i++)
      (offsets[i] - offsets[i - 1]).abs(),
  ].where((s) => s > 0 && s < step * 1.5).toList()..sort();
  expect(steps.last, closeTo(step, step / 50), reason: reason);

  final pause = scene.pause ?? Duration.zero;
  final paused = rests(offsets).where((rest) => rest.$2 > 3);
  if (pause == Duration.zero) {
    expect(paused, isEmpty, reason: reason);
  } else {
    for (final end in [
      if (rounds > 1) 0.0,
      if (scene.mode == TextScrollMode.bouncing) scene.trip,
    ]) {
      expect(
        paused.map((rest) => rest.$1),
        contains(closeTo(end, 0.6)),
        reason: reason,
      );
    }
    for (final (offset, frames) in paused) {
      expect(offset, anyOf(0, closeTo(scene.trip, 0.6)), reason: reason);
      expect(frames, closeTo(pause.inMilliseconds / 50, 2), reason: reason);
    }
  }

  final int? reps = scene.numberOfReps;
  if (reps == null) return;
  var turns = 0;
  for (var i = 1; i < offsets.length; i++) {
    if (offsets[i] == 0 && offsets[i - 1] > 0) turns++;
  }
  expect(turns, reps, reason: reason);
}

Future<void> walk(WidgetTester tester, int seed) async {
  final random = Random(seed);
  final extras = Random(~seed);
  final page = Page(tester);
  final scene = page.scene;
  addTearDown(page.list.dispose);
  addTearDown(page.changes.dispose);
  final selectionArea = extras.nextBool();
  scene
    ..intrinsicHeight = extras.nextInt(3) == 0
    ..textAlign = [null, TextAlign.center, TextAlign.right][extras.nextInt(3)]
    ..child = scene.build();
  if (random.nextBool()) {
    scene
      ..delayBefore = const Duration(milliseconds: 900)
      ..child = scene.build();
  }
  final semantics = tester.ensureSemantics();
  var wasSelectable = false;

  await runZoned(
    () async {
      await page.mount(selectionArea: selectionArea);
      for (var i = 0; i < 12; i++) {
        page.change(random);
        wasSelectable |= scene.selectable;
        for (var pumps = random.nextInt(3); pumps > 0; pumps--) {
          await tester.pump(
            Duration(milliseconds: [0, 16, 50, 700][random.nextInt(4)]),
          );
        }
      }
      page.list.jumpTo(0);
      scene
        ..paused = false
        ..child = scene.build();
      page.show(true);
      for (var i = 0; i < 2; i++) {
        await tester.pump();
        page.list.jumpTo(0);
      }
      await tester.pump();

      if (scene.scrolls) {
        const frame = Duration(milliseconds: 100);
        Future<void> sample(Duration duration) async {
          for (var i = 0; i <= duration.inMilliseconds; i += 100) {
            await tester.pump(frame);
            checkLook(page, scrolling: true);
          }
        }

        await sample(second + scene.round);
        final controller = page.controller;
        double reach = 0;
        controller.addListener(() => reach = max(reach, controller.offset));
        await sample(second + scene.round * 2);
        expect(reach, closeTo(scene.trip, 1), reason: '$scene');
      } else {
        for (var i = 0; i < 60; i++) {
          await tester.pump(second);
        }
        checkRest(page);
      }

      // A Text that replaces a SelectableText in a list is not selected by
      // Flutter's SelectionArea.
      if (selectionArea && !wasSelectable) {
        final region = tester.state<SelectableRegionState>(
          find.byType(SelectableRegion),
        );
        region.selectAll();
        await tester.pump();
        expect(page.selected, scene.line, reason: '$scene');
        region.clearSelection();
      }

      scene.keepsPosition = false;
      scene.text = texts[(texts.indexOf(scene.text) + 1) % texts.length];
      scene.child = scene.build();
      page.changes.value++;
      if (!scene.isMeasurable) return;
      await checkRounds(page, extras);
    },
    zoneSpecification: ZoneSpecification(
      createTimer: (self, parent, zone, duration, f) {
        final timer = parent.createTimer(zone, duration, f);
        page.timers.add(timer);
        return timer;
      },
      createPeriodicTimer: (self, parent, zone, period, f) {
        final timer = parent.createPeriodicTimer(zone, period, f);
        page.timers.add(timer);
        return timer;
      },
    ),
  );
  semantics.dispose();
}

void checkRest(Page page) {
  final reason = '${page.scene}';
  expect(page.offset, 0, reason: reason);
  expect(page.tester.binding.hasScheduledFrame, isFalse, reason: reason);
  expect(page.timers.where((t) => t.isActive), isEmpty, reason: reason);
  checkLook(page, scrolling: false);
}

void main() {
  for (var seed = 0; seed < 200; seed++) {
    testWidgets('random walk $seed', (tester) => walk(tester, seed));
  }
}
