// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:text_scroll/text_scroll.dart';

const _long = 'The quick brown fox jumps over the lazy dog near the river. ';
const _slow = Velocity(pixelsPerSecond: Offset(50, 0));
const _second = Duration(seconds: 1);

final Map<String, List<(String options, Widget sample)>> _catalog = {
  'All together': [
    (
      'two rounds, eased, then drag it',
      const TextScroll.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Now playing  ',
              style: TextStyle(color: Color(0xFFC2410C)),
            ),
            TextSpan(
              text: 'Clair de Lune',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: ', from the Suite bergamasque by Claude Debussy'),
          ],
        ),
        mode: TextScrollMode.bouncing,
        velocity: _slow,
        numberOfReps: 2,
        delayBefore: _second,
        pauseBetween: _second,
        pauseOnBounce: _second,
        rampDuration: Duration(milliseconds: 600),
        fadedBorder: true,
        fadedBorderPixels: 32,
        fadeBorderVisibility: FadeBorderVisibility.whereHidden,
        draggableWhenDone: true,
        respectReducedMotion: true,
      ),
    ),
  ],
  'Mode': [
    ('mode: endless', const TextScroll(_long)),
    ('mode: bouncing', const TextScroll(_long, mode: TextScrollMode.bouncing)),
    ('text that fits stays still', const TextScroll('Short text')),
  ],
  'Speed and pauses': [
    (
      'velocity: 150 px/s',
      const TextScroll(
        _long,
        velocity: Velocity(pixelsPerSecond: Offset(150, 0)),
      ),
    ),
    (
      'delayBefore: 3 s',
      const TextScroll(_long, delayBefore: Duration(seconds: 3)),
    ),
    ('pauseBetween: 1 s', const TextScroll(_long, pauseBetween: _second)),
    (
      'pauseOnBounce: 1 s',
      const TextScroll(
        _long,
        mode: TextScrollMode.bouncing,
        pauseOnBounce: _second,
      ),
    ),
    ('numberOfReps: 2', const TextScroll(_long, numberOfReps: 2)),
    (
      'draggableWhenDone: true',
      const TextScroll(_long, numberOfReps: 1, draggableWhenDone: true),
    ),
    (
      'rampDuration: 600 ms',
      const TextScroll(
        _long,
        mode: TextScrollMode.bouncing,
        pauseBetween: _second,
        pauseOnBounce: _second,
        rampDuration: Duration(milliseconds: 600),
      ),
    ),
    (
      'respectReducedMotion: true',
      const TextScroll(_long, respectReducedMotion: true),
    ),
  ],
  'Text': [
    (
      'TextScroll.rich',
      const TextScroll.rich(
        TextSpan(
          text: 'The quick ',
          children: [
            TextSpan(
              text: 'brown fox',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: ' jumps over the lazy dog near the river. '),
          ],
        ),
      ),
    ),
    (
      'singleLine: true',
      const TextScroll(
        'The quick brown fox\njumps over the lazy dog\nnear the river. ',
        singleLine: true,
      ),
    ),
    ('intervalSpaces: 20', const TextScroll(_long, intervalSpaces: 20)),
    (
      'style: bold, 22',
      const TextScroll(
        _long,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    ),
    (
      'textAlign: end',
      const TextScroll('Aligned when it fits', textAlign: TextAlign.end),
    ),
    (
      'textDirection: rtl',
      const TextScroll(
        'טקסט ארוך שנגלל מימין לשמאל, מהמילה הראשונה ועד האחרונה בשורה. ',
        textDirection: TextDirection.rtl,
      ),
    ),
    ('selectable: true', const TextScroll(_long, selectable: true)),
  ],
  'Faded edges': [
    (
      'fadedBorder: true',
      const TextScroll(_long, velocity: _slow, fadedBorder: true),
    ),
    (
      'fadedBorderWidth: 0.4',
      const TextScroll(
        _long,
        velocity: _slow,
        fadedBorder: true,
        fadedBorderWidth: 0.4,
      ),
    ),
    (
      'fadeBorderSide: right',
      const TextScroll(
        _long,
        velocity: _slow,
        fadedBorder: true,
        fadeBorderSide: FadeBorderSide.right,
      ),
    ),
    (
      'fadedBorderPixels: 32',
      const TextScroll(
        _long,
        velocity: _slow,
        fadedBorder: true,
        fadedBorderPixels: 32,
      ),
    ),
    (
      'fadeBorderVisibility: whereHidden',
      const TextScroll(
        _long,
        mode: TextScrollMode.bouncing,
        velocity: _slow,
        pauseBetween: _second,
        pauseOnBounce: _second,
        fadedBorder: true,
        fadeBorderVisibility: FadeBorderVisibility.whereHidden,
      ),
    ),
    (
      'fadeBorderVisibility: always',
      const TextScroll(
        'Short text',
        fadedBorder: true,
        fadeBorderVisibility: FadeBorderVisibility.always,
      ),
    ),
  ],
  'Changes at run time': [
    ('drag to resize', const _Resizable()),
    ('tap for a new text', const _NextText()),
    ('paused: tap to hold', const _Pausable()),
    ('keepPositionOnTextChange: true', const _Countdown()),
  ],
};

void main() => runApp(const CatalogApp());

class CatalogApp extends StatefulWidget {
  const CatalogApp({super.key});

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  bool? _moving;

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00696D),
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'text_scroll catalog',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: Builder(
        builder: (context) {
          final bool moving =
              _moving ?? !MediaQuery.disableAnimationsOf(context);
          return Scaffold(
            appBar: AppBar(
              title: const Text('text_scroll'),
              actions: [
                TextButton.icon(
                  onPressed: () => setState(() => _moving = !moving),
                  icon: Icon(moving ? Icons.pause : Icons.play_arrow),
                  label: Text(moving ? 'Pause all' : 'Play all'),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: TickerMode(
              enabled: moving,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  for (final MapEntry(key: title, value: samples)
                      in _catalog.entries)
                    _Section(title: title, samples: samples),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.samples});

  final String title;
  final List<(String, Widget)> samples;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            for (final (options, sample) in samples)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.dividerColor)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _Row(options: options, sample: sample),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.options, required this.sample});

  final String options;
  final Widget sample;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Widget label = Text(
      options,
      style: text.labelLarge!.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
    final Widget box = DefaultTextStyle.merge(
      style: text.bodyLarge,
      child: sample,
    );
    return MediaQuery.sizeOf(context).width < 632
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [label, box],
          )
        : Row(
            children: [
              SizedBox(width: 240, child: label),
              SizedBox(width: 320, child: box),
            ],
          );
  }
}

class _Resizable extends StatefulWidget {
  const _Resizable();

  @override
  State<_Resizable> createState() => _ResizableState();
}

class _ResizableState extends State<_Resizable> {
  double _share = 0.6;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: _share,
          child: const TextScroll('Scrolls only while it does not fit.'),
        ),
        Slider(
          value: _share,
          min: 0.2,
          semanticFormatterCallback: (v) => '${(v * 100).round()}% wide',
          onChanged: (v) => setState(() => _share = v),
        ),
      ],
    );
  }
}

class _NextText extends StatefulWidget {
  const _NextText();

  @override
  State<_NextText> createState() => _NextTextState();
}

class _NextTextState extends State<_NextText> {
  int _track = 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: TextScroll('Track $_track: $_long')),
        IconButton(
          tooltip: 'Next track',
          onPressed: () => setState(() => _track++),
          icon: const Icon(Icons.skip_next),
        ),
      ],
    );
  }
}

class _Pausable extends StatefulWidget {
  const _Pausable();

  @override
  State<_Pausable> createState() => _PausableState();
}

class _PausableState extends State<_Pausable> {
  bool _paused = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: TextScroll(_long, paused: _paused)),
        IconButton(
          tooltip: _paused ? 'Go on' : 'Hold',
          onPressed: () => setState(() => _paused = !_paused),
          icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
        ),
      ],
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown();

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  final _seconds = Stream.periodic(_second, (tick) => 89 - tick % 80);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _seconds,
      initialData: 90,
      builder: (_, seconds) => TextScroll(
        'The stream starts in ${seconds.data} seconds, stay with us. ',
        keepPositionOnTextChange: true,
      ),
    );
  }
}
