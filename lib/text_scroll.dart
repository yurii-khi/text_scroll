import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
    this.fadedBorderExtent,
    this.fadedBorderInset = false,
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

  /// Width of the faded border in logical pixels. Replaces [fadedBorderWidth].
  ///
  /// Default is `null`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   fadedBorder: true,
  ///   fadedBorderExtent: 24,
  /// )
  /// ```
  final double? fadedBorderExtent;

  /// Insets text that doesn't fit by [fadedBorderExtent] on the faded sides, so
  /// its first and last letters stand clear of the fade when it rests.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   fadedBorder: true,
  ///   fadedBorderExtent: 24,
  ///   fadedBorderInset: true,
  /// )
  /// ```
  final bool fadedBorderInset;

  @override
  State<TextScroll> createState() => _TextScrollState();
}

class _TextScrollState extends State<TextScroll> {
  final _contentKey = GlobalKey();
  final _boxKey = GlobalKey();
  final _available = ValueNotifier(const BoxConstraints());
  final _scrollController = ScrollController(keepScrollOffset: false);
  Timer? _delay;
  Timer? _pause;
  double? _textWidth;
  double _roundExtent = 0;
  bool? _overflowed;
  bool _held = false;
  bool _running = false;
  bool _returning = false;
  bool _rewind = false;
  int _counter = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    final Duration? delay = widget.delayBefore;
    if (delay != null) _delay = Timer(delay, _run);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool held = !TickerMode.valuesOf(context).enabled;
    if (held == _held) return;
    _held = held;
    _resumeAfterLayout();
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
      _reset();
      _resumeAfterLayout();
    } else if (widget.numberOfReps != oldWidget.numberOfReps) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _pause?.cancel();
    _scrollController.dispose();
    _available.dispose();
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

    assert(
      !widget.fadedBorderInset || widget.fadedBorderExtent != null,
      'fadedBorderInset needs fadedBorderExtent',
    );

    final bool loops =
        widget.mode == TextScrollMode.endless &&
        widget.velocity.pixelsPerSecond.dx > 0 &&
        (_hasRoundsLeft || _running);
    final Widget text = _buildText(widget.text);
    final Widget content = Directionality(
      key: _contentKey,
      textDirection: widget.textDirection,
      child: _AvailableSpace(
        available: _available,
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetricsChanged,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const _TextScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: _TextBox(
              key: _boxKey,
              available: _available,
              inset: _inset,
              textDirection: widget.textDirection,
              loops: loops,
              text: loops && _overflowed == true
                  ? SelectionContainer.disabled(child: text)
                  : text,
              loop: LayoutBuilder(
                builder: (_, constraints) => constraints.maxWidth > 0
                    ? _buildText(
                        widget.text +
                            '\u{00A0}' * (widget.intervalSpaces ?? 1) +
                            widget.text,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );

    final bool fades =
        widget.fadedBorder &&
        (widget.fadeBorderVisibility == FadeBorderVisibility.always ||
            _overflowed != false);
    if (!fades) return content;
    return ShaderMask(
      blendMode: BlendMode.dstOut,
      shaderCallback: (rect) => _fade(rect.width).createShader(rect),
      child: content,
    );
  }

  Widget _buildText(String text) => widget.selectable
      ? SelectableText(text, style: widget.style, textAlign: widget.textAlign)
      : Text(text, style: widget.style, textAlign: widget.textAlign);

  EdgeInsets get _inset {
    if (!widget.fadedBorder || !widget.fadedBorderInset) return EdgeInsets.zero;
    final double extent = widget.fadedBorderExtent!;
    return EdgeInsets.only(
      left: widget.fadeBorderSide == FadeBorderSide.right ? 0 : extent,
      right: widget.fadeBorderSide == FadeBorderSide.left ? 0 : extent,
    );
  }

  LinearGradient _fade(double boxWidth) {
    final bool visible =
        widget.fadeBorderVisibility == FadeBorderVisibility.always ||
        _box.overflows;
    final bool left = visible && widget.fadeBorderSide != FadeBorderSide.right;
    final bool right = visible && widget.fadeBorderSide != FadeBorderSide.left;
    final double? extent = widget.fadedBorderExtent;
    final double width = min(
      extent == null ? widget.fadedBorderWidth! : extent / boxWidth,
      left && right ? 0.5 : 1,
    );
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

  Future<void> _run() async {
    if (!mounted || _held || _running || !_canScroll) return;
    if (_delay?.isActive ?? false) return;
    _running = true;
    _roundExtent = _box.roundExtent;
    final int generation = _generation;
    do {
      await (widget.mode == TextScrollMode.bouncing
          ? _animateBouncing(generation)
          : _animateEndless(generation));
      if (_isStale(generation)) return;
      _counter++;
      if (!_hasRoundsLeft) break;
      await _wait(widget.pauseBetween);
      if (_isStale(generation)) return;
    } while (_canScroll);
    setState(() => _running = false);
  }

  Future<void> _animateEndless(int generation) async {
    await _scrollTo(() => _box.roundExtent, generation);
    if (_isStale(generation)) return;
    _scrollController.jumpTo(_position.minScrollExtent);
  }

  Future<void> _animateBouncing(int generation) async {
    if (!_returning) {
      do {
        await _scrollTo(() => _position.maxScrollExtent, generation);
        if (_isStale(generation)) return;
        await _wait(widget.pauseOnBounce);
        if (_isStale(generation)) return;
      } while (_position.maxScrollExtent - _position.pixels > _tolerance);
      _returning = true;
    }
    await _scrollTo(() => _position.minScrollExtent, generation);
    if (_isStale(generation)) return;
    _returning = false;
  }

  /// Scrolls until [target] is reached, also when it moves or when something
  /// else stops the scroll on the way. Takes a frame at least, so that no loop
  /// around it can freeze the app.
  Future<void> _scrollTo(double Function() target, int generation) async {
    do {
      final Duration frame =
          WidgetsBinding.instance.currentSystemFrameTimeStamp;
      final double distance = (target() - _position.pixels).abs();
      if (distance > _tolerance) {
        await _scrollController.animateTo(
          target(),
          duration: Duration(
            milliseconds: (distance * 1000 / widget.velocity.pixelsPerSecond.dx)
                .clamp(1, const Duration(days: 365).inMilliseconds)
                .round(),
          ),
          curve: Curves.linear,
        );
      }
      if (_isStale(generation)) return;
      if (frame == WidgetsBinding.instance.currentSystemFrameTimeStamp) {
        await _nextFrame();
      }
    } while (!_isStale(generation) && _differ(target(), _position.pixels));
  }

  Future<void> _wait(Duration? duration) {
    if (duration == null) return Future.value();
    final completer = Completer<void>();
    _pause = Timer(duration, completer.complete);
    return completer.future;
  }

  Future<void> _nextFrame() {
    final completer = Completer<void>();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => completer.complete())
      ..scheduleFrame();
    return completer.future;
  }

  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    if (_box.overflows != _overflowed ||
        _box.overflows && _differ(_box.textWidth, _textWidth!) ||
        _running && _differ(_box.roundExtent, _roundExtent)) {
      _reset();
      _resume();
    } else {
      _run();
    }
    return false;
  }

  void _reset() {
    _counter = 0;
    _returning = false;
    _rewind = true;
  }

  void _resumeAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resume();
      });

  void _resume() {
    _generation++;
    _pause?.cancel();
    _running = false;
    if (!_scrollController.hasClients || !_position.hasContentDimensions) {
      return;
    }
    _scrollController.jumpTo(
      _rewind || !_canScroll ? _position.minScrollExtent : _position.pixels,
    );
    _rewind = false;
    _textWidth = _box.textWidth;
    setState(() => _overflowed = _box.overflows);
    _run();
  }

  bool get _hasRoundsLeft {
    final int? maxReps = widget.numberOfReps;
    return maxReps == null || _counter < maxReps;
  }

  bool get _canScroll =>
      _hasRoundsLeft &&
      _box.overflows &&
      widget.velocity.pixelsPerSecond.dx > 0 &&
      (widget.mode == TextScrollMode.bouncing || _box.roundExtent > 0);

  bool _isStale(int generation) => generation != _generation || !mounted;

  bool _differ(double a, double b) => (a - b).abs() > _tolerance;

  ScrollPosition get _position => _scrollController.position;

  _RenderTextBox get _box =>
      _boxKey.currentContext!.findRenderObject()! as _RenderTextBox;
}

/// The hidden width, in logical pixels, that is not worth scrolling for.
const double _tolerance = 0.5;

/// Moves by the widget only, and stops at the ends on every platform.
class _TextScrollPhysics extends NeverScrollableScrollPhysics {
  const _TextScrollPhysics({super.parent = const ClampingScrollPhysics()});

  @override
  _TextScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      _TextScrollPhysics(parent: buildParent(ancestor));

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) =>
      const Tolerance(distance: _tolerance);
}

/// Hands the constraints from above the scroll view down to the [_TextBox] in it.
class _AvailableSpace extends SingleChildRenderObjectWidget {
  const _AvailableSpace({required this.available, required super.child});

  final ValueNotifier<BoxConstraints> available;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAvailableSpace(available);
}

class _RenderAvailableSpace extends RenderProxyBox {
  _RenderAvailableSpace(this.available);

  final ValueNotifier<BoxConstraints> available;

  @override
  void performLayout() {
    invokeLayoutCallback<BoxConstraints>((constraints) {
      available.value = constraints;
    });
    super.performLayout();
  }
}

enum _TextSlot { text, loop }

/// Lays out [text], and adds [inset] to it and shows [loop] in its place when the text doesn't fit the
/// [available] width and [loops] is set. Both are measured in one layout, so the
/// numbers always belong to what is on screen. To a parent that sizes itself by
/// its content only [text] counts, so scrolling never widens the layout around it,
/// and to a screen reader too, so it reads the text once.
class _TextBox
    extends SlottedMultiChildRenderObjectWidget<_TextSlot, RenderBox> {
  const _TextBox({
    super.key,
    required this.available,
    required this.inset,
    required this.textDirection,
    required this.loops,
    required this.text,
    required this.loop,
  });

  final ValueNotifier<BoxConstraints> available;
  final EdgeInsets inset;
  final TextDirection textDirection;
  final bool loops;
  final Widget text;
  final Widget loop;

  @override
  Iterable<_TextSlot> get slots => _TextSlot.values;

  @override
  Widget childForSlot(_TextSlot slot) => switch (slot) {
    _TextSlot.text => text,
    _TextSlot.loop => loop,
  };

  @override
  SlottedRenderObjectElement<_TextSlot, RenderBox> createElement() =>
      _TextBoxElement(this);

  @override
  _RenderTextBox createRenderObject(BuildContext context) =>
      _RenderTextBox(available, inset, textDirection, loops);

  @override
  void updateRenderObject(BuildContext context, _RenderTextBox renderObject) {
    renderObject
      ..textDirection = textDirection
      ..inset = inset
      ..loops = loops;
  }
}

/// Keeps the hidden child out of widget test finders.
class _TextBoxElement extends SlottedRenderObjectElement<_TextSlot, RenderBox> {
  _TextBoxElement(_TextBox super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final RenderBox shown = (renderObject as _RenderTextBox)._shown;
    visitChildren((child) {
      if (child.findRenderObject() == shown) visitor(child);
    });
  }
}

class _RenderTextBox extends RenderBox
    with SlottedContainerRenderObjectMixin<_TextSlot, RenderBox> {
  _RenderTextBox(this.available, this._inset, this._textDirection, this._loops);

  final ValueNotifier<BoxConstraints> available;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  EdgeInsets _inset;
  set inset(EdgeInsets value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsLayout();
  }

  bool _loops;
  set loops(bool value) {
    if (value == _loops) return;
    _loops = value;
    markNeedsLayout();
  }

  /// The width of the text shown once.
  double textWidth = 0;

  bool overflows = false;

  /// The distance from the text to its copy, zero while there is no copy.
  double roundExtent = 0;

  RenderBox get _text => childForSlot(_TextSlot.text)!;

  RenderBox get _loop => childForSlot(_TextSlot.loop)!;

  RenderBox get _shown => roundExtent > 0 ? _loop : _text;

  Offset get _shownOffset => (_shown.parentData! as BoxParentData).offset;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    available.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    available.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _text.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _text.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _text.getMinIntrinsicHeight(double.infinity);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _text.getMaxIntrinsicHeight(double.infinity);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _text.getDryLayout(constraints);

  @override
  void performLayout() {
    final BoxConstraints(:minWidth, :maxWidth) = available.value;
    textWidth = _text.getDryLayout(constraints).width;
    _text.layout(
      textWidth < minWidth ? constraints.tighten(width: minWidth) : constraints,
      parentUsesSize: true,
    );
    overflows = maxWidth > 0 && textWidth > maxWidth + _tolerance;
    _loop.layout(
      _loops && overflows ? constraints : BoxConstraints.tight(Size.zero),
      parentUsesSize: true,
    );
    final double extent = _loop.size.width - textWidth;
    roundExtent = extent > _tolerance ? extent : 0;
    final EdgeInsets inset = overflows ? _inset : EdgeInsets.zero;
    (_loop.parentData! as BoxParentData).offset = inset.topLeft;
    (_text.parentData! as BoxParentData).offset = Offset(
      inset.left + (_textDirection == TextDirection.rtl ? roundExtent : 0),
      0,
    );
    size = inset.inflateSize(_shown.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(_shown, offset + _shownOffset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _shownOffset,
        position: position,
        hitTest: (result, position) =>
            _shown.hitTest(result, position: position),
      );

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) => visitor(_text);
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
