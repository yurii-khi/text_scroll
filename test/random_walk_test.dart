import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
            rampDuration: ramp,
            singleLine: singleLine,
            keepPositionOnTextChange: keepsPosition,
            paused: paused,
            draggableWhenDone: drags,
            absorbScrollNotifications: quiet,
            respectReducedMotion: respectsMotion,
          );
  }

  String get shown => singleLine && !rich ? text.replaceAll('\n', ' ') : text;

  bool get still => respectsMotion && lessMotion;

  double widthOf(String text) =>
      text.split('\n').map((line) => line.length).reduce(max) *
      (ownStyle ? 12 : fontSize) *
      scale;

  double get hidden => widthOf(shown) - width;

  double get trip => mode == TextScrollMode.bouncing
      ? hidden
      : widthOf('$shown\u00A0$shown') - widthOf(shown);

  Duration get round {
    final legs = mode == TextScrollMode.bouncing ? 2 : 1;
    return (Duration(milliseconds: trip * 1000 ~/ velocity) +
            (pause ?? Duration.zero) +
            (ramp ?? Duration.zero)) *
        legs;
  }

  bool get scrolls =>
      !still &&
      width > 0 &&
      hidden > 0.5 &&
      trip > 0.5 &&
      velocity > 0 &&
      numberOfReps == null;

  @override
  String toString() =>
      '${text.replaceAll('\n', r'\n')} in $width x $height, font $fontSize '
      'x $scale, own $ownStyle, $mode, reps $numberOfReps, velocity $velocity, '
      'selectable $selectable, fade $fadedBorder, delay $delayBefore, '
      'pause $pause, ramp $ramp, rich $rich, single $singleLine, '
      'keeps $keepsPosition, drags $drags, quiet $quiet, still $still';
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

class Page {
  Page(this.tester);

  final WidgetTester tester;
  final scene = Scene();
  final changes = ValueNotifier(0);
  final list = ScrollController();
  final timers = <Timer>[];

  Future<void> mount() => tester.pumpWidget(
    MaterialApp(
      home: ListView(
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
                    textScaler: TextScaler.linear(scene.scale),
                    disableAnimations: scene.lessMotion,
                  ),
                  child: DefaultTextStyle(
                    style: TextStyle(fontSize: scene.fontSize),
                    child: TickerMode(
                      enabled: scene.enabled,
                      child: SizedBox(
                        width: scene.width,
                        height: scene.height,
                        child: scene.child,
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

  ScrollController get controller => tester
      .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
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

Future<void> walk(WidgetTester tester, Random random) async {
  final page = Page(tester);
  final scene = page.scene;
  addTearDown(page.list.dispose);
  addTearDown(page.changes.dispose);
  if (random.nextBool()) {
    scene
      ..delayBefore = const Duration(milliseconds: 900)
      ..child = scene.build();
  }

  await runZoned(
    () async {
      await page.mount();
      for (var i = 0; i < 12; i++) {
        page.change(random);
        for (var pumps = random.nextInt(3); pumps > 0; pumps--) {
          await tester.pump(
            Duration(milliseconds: [0, 16, 50, 700][random.nextInt(4)]),
          );
        }
      }
      page.list.jumpTo(0);
      scene
        ..enabled = true
        ..paused = false
        ..child = scene.build();
      page.changes.value++;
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
          }
        }

        await sample(second + scene.round);
        final controller = page.controller;
        double reach = 0;
        controller.addListener(() => reach = max(reach, controller.offset));
        await sample(second + scene.round * 2);
        expect(reach, closeTo(scene.trip, 1), reason: '$scene');
        return;
      }

      for (var i = 0; i < 60; i++) {
        await tester.pump(second);
      }
      expect(page.controller.offset, 0, reason: '$scene');
      expect(tester.binding.hasScheduledFrame, isFalse, reason: '$scene');
      expect(page.timers.where((t) => t.isActive), isEmpty, reason: '$scene');
      if (scene.hidden <= 0.5 || scene.numberOfReps != null || scene.still) {
        expect(page.shown, scene.shown, reason: '$scene');
      }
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
}

void main() {
  for (final seed in [for (var i = 0; i < 200; i++) i]) {
    testWidgets('random walk $seed', (tester) => walk(tester, Random(seed)));
  }
}
