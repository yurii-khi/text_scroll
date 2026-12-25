// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';

void main() => runApp(const PlaygroundApp());

/// The options of the [TextScroll] on the stage.
class Options {
  String text = 'Now playing: Clair de Lune, from the Suite bergamasque. ';
  TextScrollMode mode = TextScrollMode.endless;
  double speed = 80;
  double delayBefore = 0;
  double pauseBetween = 0;
  double pauseOnBounce = 0;
  double numberOfReps = 0;
  double intervalSpaces = 1;
  double fontSize = 24;
  TextAlign textAlign = TextAlign.start;
  TextDirection textDirection = TextDirection.ltr;
  bool selectable = false;
  bool fadedBorder = false;
  double fadedBorderWidth = 0.2;
  FadeBorderSide fadeBorderSide = FadeBorderSide.both;
  FadeBorderVisibility fadeBorderVisibility = FadeBorderVisibility.auto;

  bool get bouncing => mode == TextScrollMode.bouncing;

  Duration? _seconds(double value) =>
      value == 0 ? null : Duration(milliseconds: (value * 1000).round());

  TextScroll build() => TextScroll(
    text,
    mode: mode,
    velocity: Velocity(pixelsPerSecond: Offset(speed, 0)),
    delayBefore: _seconds(delayBefore),
    pauseBetween: _seconds(pauseBetween),
    pauseOnBounce: _seconds(pauseOnBounce),
    numberOfReps: numberOfReps == 0 ? null : numberOfReps.round(),
    intervalSpaces: bouncing ? null : intervalSpaces.round(),
    style: TextStyle(fontSize: fontSize),
    textAlign: textAlign,
    textDirection: textDirection,
    selectable: selectable,
    fadedBorder: fadedBorder,
    fadedBorderWidth: fadedBorderWidth,
    fadeBorderSide: fadeBorderSide,
    fadeBorderVisibility: fadeBorderVisibility,
  );

  /// The same widget as source, without the options left at their defaults.
  String get code {
    String ms(double value) =>
        'Duration(milliseconds: ${(value * 1000).round()})';
    final String quoted = text.replaceAllMapped(
      RegExp(r"[\\'$]"),
      (match) => '\\${match[0]}',
    );
    return [
      'TextScroll(',
      "  '$quoted',",
      if (bouncing) '  mode: $mode,',
      if (speed != 80)
        '  velocity: Velocity(pixelsPerSecond: Offset(${speed.round()}, 0)),',
      if (delayBefore > 0) '  delayBefore: ${ms(delayBefore)},',
      if (pauseBetween > 0) '  pauseBetween: ${ms(pauseBetween)},',
      if (bouncing && pauseOnBounce > 0)
        '  pauseOnBounce: ${ms(pauseOnBounce)},',
      if (numberOfReps > 0) '  numberOfReps: ${numberOfReps.round()},',
      if (!bouncing && intervalSpaces > 1)
        '  intervalSpaces: ${intervalSpaces.round()},',
      '  style: TextStyle(fontSize: ${fontSize.round()}),',
      if (textAlign != TextAlign.start) '  textAlign: $textAlign,',
      if (textDirection != TextDirection.ltr)
        '  textDirection: $textDirection,',
      if (selectable) '  selectable: true,',
      if (fadedBorder) ...[
        '  fadedBorder: true,',
        if (fadedBorderWidth != 0.2)
          '  fadedBorderWidth: ${fadedBorderWidth.toStringAsFixed(2)},',
        if (fadeBorderSide != FadeBorderSide.both)
          '  fadeBorderSide: $fadeBorderSide,',
        if (fadeBorderVisibility != FadeBorderVisibility.auto)
          '  fadeBorderVisibility: $fadeBorderVisibility,',
      ],
      ')',
    ].join('\n');
  }
}

class PlaygroundApp extends StatelessWidget {
  const PlaygroundApp({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFB3541E),
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    ),
    sliderTheme: const SliderThemeData(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'text_scroll playground',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const Playground(),
    );
  }
}

class Playground extends StatefulWidget {
  const Playground({super.key});

  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  Options _options = Options();
  double _boxWidth = 0.6;
  bool? _moving;

  @override
  Widget build(BuildContext context) {
    final bool moving = _moving ?? !MediaQuery.disableAnimationsOf(context);
    final Widget stage = _Stage(
      options: _options,
      boxWidth: _boxWidth,
      moving: moving,
      onBoxWidth: (value) => setState(() => _boxWidth = value),
      onMoving: () => setState(() => _moving = !moving),
      onReset: () => setState(() {
        _options = Options();
        _boxWidth = 0.6;
      }),
    );
    final Widget controls = _Controls(
      key: ObjectKey(_options),
      options: _options,
      onChanged: () => setState(() {}),
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 840
              ? Column(
                  children: [
                    Padding(padding: const EdgeInsets.all(16), child: stage),
                    const Divider(height: 1),
                    Expanded(child: controls),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(32),
                        child: stage,
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    SizedBox(width: 380, child: controls),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.options,
    required this.boxWidth,
    required this.moving,
    required this.onBoxWidth,
    required this.onMoving,
    required this.onReset,
  });

  final Options options;
  final double boxWidth;
  final bool moving;
  final ValueChanged<double> onBoxWidth;
  final VoidCallback onMoving;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool narrow = MediaQuery.sizeOf(context).width < 840;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: narrow ? 72 : 160,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: boxWidth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: TickerMode(enabled: moving, child: options.build()),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: moving ? 'Pause' : 'Play',
              onPressed: onMoving,
              icon: Icon(moving ? Icons.pause : Icons.play_arrow),
            ),
            IconButton(
              tooltip: 'Reset all options',
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt),
            ),
            const SizedBox(width: 8),
            const Text('Box'),
            Expanded(
              child: Slider(
                value: boxWidth,
                min: 0.15,
                semanticFormatterCallback: (v) => '${(v * 100).round()}% wide',
                onChanged: onBoxWidth,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Code(options.code, maxHeight: narrow ? 120 : null),
      ],
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.code, {this.maxHeight});

  final String code;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 48, 12),
            child: Text(
              code,
              style: const TextStyle(
                fontFamily: 'RobotoMono',
                fontFamilyFallback: ['Menlo', 'Consolas', 'monospace'],
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: IconButton(
            tooltip: 'Copy the code',
            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            icon: const Icon(Icons.copy, size: 18),
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({super.key, required this.options, required this.onChanged});

  final Options options;
  final VoidCallback onChanged;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  Widget _slider(
    String name,
    double value,
    double max,
    ValueChanged<double> set, {
    double min = 0,
    required int divisions,
    String Function(double)? label,
  }) => _Field(
    name: name,
    value: label?.call(value) ?? '${value.round()}',
    child: Slider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      onChanged: (value) => _set(() => set(value)),
    ),
  );

  Widget _seconds(String name, double value, ValueChanged<double> set) =>
      _slider(
        name,
        value,
        5,
        set,
        divisions: 10,
        label: (v) => v == 0 ? 'none' : '$v s',
      );

  Widget _choice<T extends Enum>(
    String name,
    List<T> values,
    T value,
    ValueChanged<T> set,
  ) => _Field(
    name: name,
    child: Wrap(
      spacing: 8,
      children: [
        for (final T option in values)
          ChoiceChip(
            label: Text(option.name),
            selected: option == value,
            showCheckmark: false,
            onSelected: (_) => _set(() => set(option)),
          ),
      ],
    ),
  );

  Widget _switch(String name, bool value, ValueChanged<bool> set) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(name, style: const TextStyle(fontSize: 14)),
        value: value,
        onChanged: (value) => _set(() => set(value)),
      );

  @override
  Widget build(BuildContext context) {
    final Options o = options;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          initialValue: o.text,
          decoration: const InputDecoration(
            labelText: 'text',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => _set(() => o.text = value),
        ),
        const SizedBox(height: 8),
        _choice('mode', TextScrollMode.values, o.mode, (v) => o.mode = v),
        _slider(
          'velocity',
          o.speed,
          400,
          (v) => o.speed = v,
          divisions: 40,
          label: (v) => '${v.round()} px/s',
        ),
        _seconds('delayBefore', o.delayBefore, (v) => o.delayBefore = v),
        _seconds('pauseBetween', o.pauseBetween, (v) => o.pauseBetween = v),
        if (o.bouncing)
          _seconds('pauseOnBounce', o.pauseOnBounce, (v) => o.pauseOnBounce = v)
        else
          _slider(
            'intervalSpaces',
            o.intervalSpaces,
            40,
            (v) => o.intervalSpaces = v,
            divisions: 40,
          ),
        _slider(
          'numberOfReps',
          o.numberOfReps,
          10,
          (v) => o.numberOfReps = v,
          divisions: 10,
          label: (v) => v == 0 ? 'unlimited' : '${v.round()}',
        ),
        const Divider(),
        _slider(
          'style: fontSize',
          o.fontSize,
          48,
          (v) => o.fontSize = v,
          min: 10,
          divisions: 38,
        ),
        _choice(
          'textAlign',
          const [TextAlign.start, TextAlign.center, TextAlign.end],
          o.textAlign,
          (v) => o.textAlign = v,
        ),
        _choice(
          'textDirection',
          TextDirection.values,
          o.textDirection,
          (v) => o.textDirection = v,
        ),
        _switch('selectable', o.selectable, (v) => o.selectable = v),
        const Divider(),
        _switch('fadedBorder', o.fadedBorder, (v) => o.fadedBorder = v),
        if (o.fadedBorder) ...[
          _slider(
            'fadedBorderWidth',
            o.fadedBorderWidth,
            1,
            (v) => o.fadedBorderWidth = v,
            min: 0.05,
            divisions: 19,
            label: (v) => v.toStringAsFixed(2),
          ),
          _choice(
            'fadeBorderSide',
            FadeBorderSide.values,
            o.fadeBorderSide,
            (v) => o.fadeBorderSide = v,
          ),
          _choice(
            'fadeBorderVisibility',
            FadeBorderVisibility.values,
            o.fadeBorderVisibility,
            (v) => o.fadeBorderVisibility = v,
          ),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.name, this.value, required this.child});

  final String name;
  final String? value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(name)),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
