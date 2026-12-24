import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';

/// TextScroll widget automatically scrolls provided [text] according
/// to custom settings, in order to achieve 'marquee' text effect.
///
/// ### Example:
///
/// ```dart
/// TextScroll(
///     'This is the sample text for Flutter TextScroll widget. ',
///     mode: TextScrollMode.bouncing,
///     velocity: Velocity(pixelsPerSecond: Offset(150, 0)),
///     delayBefore: Duration(milliseconds: 500),
///     numberOfReps: 5,
///     pauseBetween: Duration(milliseconds: 50),
///     style: TextStyle(color: Colors.green),
///     textAlign: TextAlign.right,
///     selectable: true,
/// )
/// ```
class TextScroll extends StatefulWidget {
  const TextScroll(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection = TextDirection.ltr,
    this.numberOfReps,
    this.delayBefore,
    this.pauseBetween,
    this.pauseOnBounce,
    this.mode = TextScrollMode.endless,
    this.velocity = const Velocity(pixelsPerSecond: Offset(80, 0)),
    this.selectable = false,
    this.intervalSpaces,
    this.fadedBorder = false,
    this.fadedBorderWidth = 0.2,
    this.fadeBorderSide = FadeBorderSide.both,
    this.fadeBorderVisibility = FadeBorderVisibility.auto,
  });

  /// The text string, that would be scrolled.
  /// In case text does fit into allocated space, it wouldn't be scrolled
  /// and would be shown as is.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll('This is the sample text for Flutter TextScroll widget.')
  /// ```
  final String text;

  /// Provides [TextAlign] alignment if text string is not long enough to be scrolled.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Short string',
  ///   textAlign: TextAlign.right,
  /// )
  /// ```
  final TextAlign? textAlign;

  /// Provides [TextDirection] - a direction in which text flows.
  /// Default is [TextDirection.ltr].
  /// Default scrolling direction would be opposite to [textDirection],
  /// e.g. for [TextDirection.rtl] scrolling would be from left to right
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Hey! I\'m a RTL text, check me out. Hey! I\'m a RTL text, check me out. Hey! I\'m a RTL text, check me out. ',
  ///   textDirection: TextDirection.rtl,
  /// )
  /// ```
  final TextDirection textDirection;

  /// Allows to apply custom [TextStyle] to [text].
  ///
  /// `null` by default.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Styled text',
  ///   style: TextStyle(
  ///     color: Colors.red,
  ///   ),
  /// )
  /// ```
  final TextStyle? style;

  /// Limits number of scroll animation rounds.
  ///
  /// Default is `null`, no limit.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Limit scroll rounds to 10',
  ///   numberOfReps: 10,
  /// )
  /// ```
  final int? numberOfReps;

  /// Delay before first animation round.
  ///
  /// Default is [Duration.zero].
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Start animation after 1 sec delay',
  ///   delayBefore: Duration(seconds: 1),
  /// )
  /// ```
  final Duration? delayBefore;

  /// Determines pause interval between animation rounds.
  ///
  /// Default is [Duration.zero].
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Pause animation between rounds',
  ///   mode: TextScrollMode.bouncing,
  ///   pauseBetween: Duration(milliseconds: 300),
  /// )
  /// ```
  final Duration? pauseBetween;

  /// Determines pause interval before changing direction on a bounce.
  ///
  /// Default is [Duration.zero].
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Pause animation when text reaches the end',
  ///   mode: TextScrollMode.bouncing,
  ///   pauseOnBounce: Duration(milliseconds: 300),
  /// )
  /// ```
  final Duration? pauseOnBounce;

  /// Sets one of two different types of scrolling behavior.
  ///
  /// [TextScrollMode.endless] - default, scrolls text in one direction endlessly.
  ///
  /// [TextScrollMode.bouncing] - when [text] string is scrolled to its end,
  /// starts animation to opposite direction.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Animate text string back and forth',
  ///   mode: TextScrollMode.bouncing,
  /// )
  /// ```
  final TextScrollMode mode;

  /// Allows to customize animation speed.
  ///
  /// Default is `Velocity(pixelsPerSecond: Offset(80, 0))`
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Animate text at 200px per second',
  ///   velocity: Velocity(pixelsPerSecond: Offset(200, 0)),
  /// )
  /// ```
  final Velocity velocity;

  /// Allows users to select provided [text], copy it to clipboard etc.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'Selectable text',
  ///   selectable: true,
  /// )
  /// ```
  final bool selectable;

  /// Adds blank spaces between two nearby text sentences
  /// in case of [TextScrollMode.endless]
  ///
  /// Default is `1`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   intervalSpaces: 10,
  /// )
  /// ```
  final int? intervalSpaces;

  /// Fades the text out to the left and right edges of the widget.
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   fadedBorder: true,
  /// )
  /// ```
  final bool fadedBorder;

  /// Sets width of the faded border, as a fraction of the widget's width.
  /// At most half of it when both sides fade.
  /// Default is `0.2`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   fadedBorder: true,
  ///   fadedBorderWidth: 0.25,
  /// )
  /// ```
  final double? fadedBorderWidth;

  /// Sets which side of the widget should be faded.
  /// Default is [FadeBorderSide.both].
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///  'This is the sample text for Flutter TextScroll widget. ',
  ///  fadedBorder: true,
  ///  fadeBorderSide: FadeBorderSide.left,
  ///  )
  ///  ```
  final FadeBorderSide fadeBorderSide;

  /// Sets when the fadeBorder should be shown.
  /// Default is [FadeBorderVisibility.auto].
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///  'This is the sample text for Flutter TextScroll widget. ',
  ///  fadedBorder: true,
  ///  fadeBorderVisibility: FadeBorderVisibility.always,
  ///  )
  ///  ```
  final FadeBorderVisibility fadeBorderVisibility;

  @override
  State<TextScroll> createState() => _TextScrollState();
}

class _TextScrollState extends State<TextScroll> {
  final _contentKey = GlobalKey();
  final _scrollController = ScrollController(keepScrollOffset: false);
  final _boxMinWidth = ValueNotifier<double>(0);
  final Set<Timer> _waits = {};
  String? _endlessText;
  double? _originalTextWidth;
  ScrollMetrics? _measured;
  bool _started = false;
  bool _running = false;
  int _counter = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant TextScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    final Paint paint = Paint();
    TextStyle layoutOf(TextStyle? style) => (style ?? const TextStyle())
        .copyWith(foreground: paint, background: paint);
    if (widget.text != oldWidget.text ||
        widget.mode != oldWidget.mode ||
        widget.velocity != oldWidget.velocity ||
        widget.intervalSpaces != oldWidget.intervalSpaces ||
        layoutOf(widget.style).compareTo(layoutOf(oldWidget.style)) ==
            RenderComparison.layout) {
      _restart();
    } else if (widget.numberOfReps != oldWidget.numberOfReps) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  @override
  void dispose() {
    for (final wait in _waits) {
      wait.cancel();
    }
    _scrollController.dispose();
    _boxMinWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.intervalSpaces == null || widget.mode == TextScrollMode.endless,
      'intervalSpaces is only available in TextScrollMode.endless mode',
    );
    assert(
      !widget.fadedBorder ||
          (widget.fadedBorder &&
              widget.fadedBorderWidth != null &&
              widget.fadedBorderWidth! > 0 &&
              widget.fadedBorderWidth! <= 1),
      'fadedBorderWidth must be above 0 and at most 1 when fadedBorder is true',
    );

    final String? semanticsLabel = _endlessText == null ? null : widget.text;

    final Widget baseWidget = Directionality(
      key: _contentKey,
      textDirection: widget.textDirection,
      child: _MinWidthSource(
        minWidth: _boxMinWidth,
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetricsChanged,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const NeverScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            scrollDirection: Axis.horizontal,
            child: _MinWidthBox(
              minWidth: _boxMinWidth,
              doubled: _endlessText != null,
              child: widget.selectable
                  ? SelectableText(
                      _endlessText ?? widget.text,
                      style: widget.style,
                      textAlign: widget.textAlign,
                      semanticsLabel: semanticsLabel,
                    )
                  : Text(
                      _endlessText ?? widget.text,
                      style: widget.style,
                      textAlign: widget.textAlign,
                      semanticsLabel: semanticsLabel,
                    ),
            ),
          ),
        ),
      ),
    );

    if (!widget.fadedBorder) return baseWidget;
    return ShaderMask(
      blendMode: BlendMode.dstOut,
      shaderCallback: (rect) => _fade.createShader(rect),
      child: baseWidget,
    );
  }

  LinearGradient get _fade {
    final bool visible =
        widget.fadeBorderVisibility == FadeBorderVisibility.always ||
        _hasDimensions && _overflows(_position);
    final bool left = visible && widget.fadeBorderSide != FadeBorderSide.right;
    final bool right = visible && widget.fadeBorderSide != FadeBorderSide.left;
    final double width = left && right
        ? min(widget.fadedBorderWidth!, 0.5)
        : widget.fadedBorderWidth!;
    return LinearGradient(
      colors: [
        left ? Colors.black : Colors.transparent,
        Colors.transparent,
        Colors.transparent,
        right ? Colors.black : Colors.transparent,
      ],
      stops: [0, left ? width : 0, right ? 1 - width : 1, 1],
    );
  }

  Future<void> _start() async {
    await _wait(widget.delayBefore);
    _started = true;
    _run();
  }

  Future<void> _run() async {
    if (!mounted || !_started || _running || !_hasDimensions) return;
    _running = true;
    final int generation = _generation;
    while (_hasRoundsLeft &&
        widget.velocity.pixelsPerSecond.dx > 0 &&
        _overflows(_position)) {
      final bool completed = widget.mode == TextScrollMode.bouncing
          ? await _animateBouncing(generation)
          : await _animateEndless(generation);
      if (_isStale(generation)) return;
      if (!completed) break;
      _counter++;
    }
    _running = false;
  }

  Future<bool> _animateEndless(int generation) async {
    if (_endlessText == null) {
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      setState(() {
        _originalTextWidth = _contentWidth(_position);
        _endlessText =
            widget.text +
            '\u{00A0}' * (widget.intervalSpaces ?? 1) +
            widget.text;
      });
      await _measureAfterLayout();
      if (!mounted || generation != _generation) return false;
      if (_originalTextFits(_position) ||
          scaler != MediaQuery.textScalerOf(context)) {
        setState(_restart);
        return false;
      }
    }

    final double singleRoundExtent =
        _contentWidth(_position) - _originalTextWidth!;
    if (singleRoundExtent <= 0) {
      setState(() => _endlessText = null);
      _measured = null;
      return false;
    }

    await _scrollTo(singleRoundExtent);
    if (_isStale(generation)) return false;
    _scrollController.jumpTo(_position.minScrollExtent);
    await _wait(widget.pauseBetween);
    return true;
  }

  Future<bool> _animateBouncing(int generation) async {
    while (_position.extentAfter > 0) {
      await _scrollTo(_position.maxScrollExtent);
      if (_isStale(generation)) return false;
    }
    await _wait(widget.pauseOnBounce);
    if (_isStale(generation)) return false;
    while (_position.extentBefore > 0) {
      await _scrollTo(_position.minScrollExtent);
      if (_isStale(generation)) return false;
    }
    await _wait(widget.pauseBetween);
    return true;
  }

  Future<void> _scrollTo(double target) {
    final double distance = (target - _scrollController.offset).abs();
    final double velocity = widget.velocity.pixelsPerSecond.dx;
    return _scrollController.animateTo(
      target,
      duration: Duration(
        milliseconds: max(1, (distance * 1000 / velocity).round()),
      ),
      curve: Curves.linear,
    );
  }

  Future<void> _wait(Duration? duration) {
    if (duration == null) return Future.value();
    final completer = Completer<void>();
    late final Timer timer;
    timer = Timer(duration, () {
      _waits.remove(timer);
      completer.complete();
    });
    _waits.add(timer);
    return completer.future;
  }

  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    final ScrollMetrics? before = _measured;
    final ScrollMetrics now = _measured = notification.metrics;
    if (before == null) {
      _run();
      return false;
    }

    if (_overflows(before)
        ? _differ(_contentWidth(before), _contentWidth(now)) ||
              _originalTextFits(now)
        : _overflows(now)) {
      setState(_restart);
      _scrollController.jumpTo(now.minScrollExtent);
    }
    return false;
  }

  /// [ScrollPosition.animateTo] jumps over less than a physical pixel without a
  /// frame, so rounds that short would never end.
  bool _overflows(ScrollMetrics metrics) =>
      metrics.maxScrollExtent > 1 / metrics.devicePixelRatio;

  bool _originalTextFits(ScrollMetrics metrics) =>
      _endlessText != null && metrics.viewportDimension >= _originalTextWidth!;

  double _contentWidth(ScrollMetrics metrics) =>
      metrics.maxScrollExtent + metrics.viewportDimension;

  bool _differ(double a, double b) =>
      !nearEqual(a, b, Tolerance.defaultTolerance.distance);

  Future<void> _measureAfterLayout() {
    final completer = Completer<void>();
    _measured = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _hasDimensions) {
        _measured = _position.copyWith();
      }
      completer.complete();
    });
    return completer.future;
  }

  void _restart() {
    final int generation = ++_generation;
    _counter = 0;
    _running = true;
    _measureAfterLayout();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isStale(generation)) return;
      if (_hasDimensions) {
        _scrollController.jumpTo(_position.minScrollExtent);
      }
      _running = false;
      _run();
    });
    _endlessText = null;
  }

  bool get _hasRoundsLeft {
    final int? maxReps = widget.numberOfReps;
    return maxReps == null || _counter < maxReps;
  }

  bool _isStale(int generation) => generation != _generation || !mounted;

  bool get _hasDimensions =>
      _scrollController.hasClients && _position.haveDimensions;

  ScrollPosition get _position => _scrollController.position;
}

class _MinWidthSource extends SingleChildRenderObjectWidget {
  const _MinWidthSource({required this.minWidth, required super.child});

  final ValueNotifier<double> minWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMinWidthSource(minWidth);
}

class _RenderMinWidthSource extends RenderProxyBox {
  _RenderMinWidthSource(this.minWidth);

  final ValueNotifier<double> minWidth;

  @override
  void performLayout() {
    invokeLayoutCallback<BoxConstraints>((constraints) {
      minWidth.value = constraints.minWidth;
    });
    super.performLayout();
  }
}

/// Widens the text to [minWidth]. A parent that sizes itself by its content sees
/// neither that width nor the second copy of [doubled] text, so scrolling never
/// widens the layout around it.
class _MinWidthBox extends SingleChildRenderObjectWidget {
  const _MinWidthBox({
    required this.minWidth,
    required this.doubled,
    required super.child,
  });

  final ValueNotifier<double> minWidth;
  final bool doubled;

  @override
  _RenderMinWidthBox createRenderObject(BuildContext context) =>
      _RenderMinWidthBox(minWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMinWidthBox renderObject,
  ) {
    renderObject.doubled = doubled;
  }
}

class _RenderMinWidthBox extends RenderProxyBox {
  _RenderMinWidthBox(this.minWidth);

  final ValueNotifier<double> minWidth;
  ({double min, double max})? _single;

  set doubled(bool value) {
    if (value == (_single != null)) return;
    _single = value
        ? (
            min: child!.getMinIntrinsicWidth(double.infinity),
            max: child!.getMaxIntrinsicWidth(double.infinity),
          )
        : null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    minWidth.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    minWidth.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _single?.min ?? super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _single?.max ?? super.computeMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(double.infinity);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(double.infinity);

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    if (child!.size.width < minWidth.value) {
      child!.layout(
        constraints.tighten(width: minWidth.value),
        parentUsesSize: true,
      );
    }
    size = child!.size;
  }
}

/// Animation types for [TextScroll] widget.
///
/// [endless] - scrolls text in one direction endlessly.
///
/// [bouncing] - when text is scrolled to its end,
/// starts animation to opposite direction.
enum TextScrollMode { bouncing, endless }

/// Side of the text border to fade out.
///
/// [left] - fade out left side of the text.
/// [right] - fade out right side of the text.
/// [both] - fade out both sides of the text.
enum FadeBorderSide { left, right, both }

/// Sets when the fade border will be applied
///
/// [always] - always show the border, independent of the text length
/// [auto] - show the border only when the text is wider than the widget
enum FadeBorderVisibility { always, auto }
