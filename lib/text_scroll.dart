import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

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
    this.draggableWhenDone = false,
    this.rampDuration,
    this.fadedBorderPixels,
    this.paused = false,
    this.respectReducedMotion = false,
    this.absorbScrollNotifications = false,
    this.keepPositionOnTextChange = false,
    this.singleLine = false,
  }) : textSpan = null;

  /// Scrolls a span tree, e.g. words in different styles or an inline icon.
  ///
  /// ### Example:
  ///
  /// ```dart
  /// TextScroll.rich(
  ///   TextSpan(
  ///     text: 'Now playing: ',
  ///     children: [
  ///       TextSpan(
  ///         text: 'Clair de Lune',
  ///         style: TextStyle(fontWeight: FontWeight.bold),
  ///       ),
  ///     ],
  ///   ),
  /// )
  /// ```
  ///
  /// A [WidgetSpan] is built more than once, so its child can't have a
  /// [GlobalKey], and it is asked for its intrinsic size, which a
  /// [LayoutBuilder] doesn't have.
  const TextScroll.rich(
    InlineSpan this.textSpan, {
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
    this.draggableWhenDone = false,
    this.rampDuration,
    this.fadedBorderPixels,
    this.paused = false,
    this.respectReducedMotion = false,
    this.absorbScrollNotifications = false,
    this.keepPositionOnTextChange = false,
  }) : text = '',
       singleLine = false;

  /// The span tree to scroll in place of [text], see [TextScroll.rich].
  final InlineSpan? textSpan;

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
  ///     color: Color(0xFFFF0000),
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

  /// Allows users to select provided [text] with a mouse or a long press, and
  /// copy it with the keyboard. For the platform's own handles and copy menu on
  /// touch screens, leave this off and put a `SelectionArea` around the widget.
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

  /// Lets the user drag the text once [numberOfReps] rounds are done. A drag on
  /// [selectable] text may select instead.
  /// The text is then shown once, and stays where the user leaves it. Under
  /// [respectReducedMotion] it can be dragged at once.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   numberOfReps: 2,
  ///   draggableWhenDone: true,
  /// )
  /// ```
  final bool draggableWhenDone;

  /// Time to reach full [velocity] from a standstill, and to slow down to one.
  ///
  /// In [TextScrollMode.endless] the text stands still before the first round,
  /// after the last one, and at every [pauseBetween]. In
  /// [TextScrollMode.bouncing] it also does at both ends.
  ///
  /// Default is `null`, full speed at once.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   rampDuration: Duration(milliseconds: 800),
  /// )
  /// ```
  final Duration? rampDuration;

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
  ///   fadedBorderPixels: 24,
  /// )
  /// ```
  final double? fadedBorderPixels;

  /// Lets the text go on from where it is when only [text] changes, instead of
  /// restarting from the start. For text with a changing value, like a countdown.
  /// A text whose width changes in every frame stands still meanwhile.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'The stream starts in $secondsLeft seconds, stay with us. ',
  ///   keepPositionOnTextChange: true,
  /// )
  /// ```
  final bool keepPositionOnTextChange;

  /// Shows every line break in [text] as a space, so the text scrolls as one line.
  /// The spans of [TextScroll.rich] are left alone.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'First line\nSecond line',
  ///   singleLine: true,
  /// )
  /// ```
  final bool singleLine;

  /// Keeps the scroll notifications of the moving text from the widgets around it,
  /// e.g. from a list that loads more items when it hears one near its end.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   absorbScrollNotifications: true,
  /// )
  /// ```
  final bool absorbScrollNotifications;

  /// Holds the text where it is. Set back to `false`, it goes on from there.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   paused: _paused,
  /// )
  /// ```
  final bool paused;

  /// Doesn't scroll while the system asks for less motion. The text is then shown
  /// once, at its start.
  ///
  /// Default is `false`.
  ///
  /// Example:
  ///
  /// ```dart
  /// TextScroll(
  ///   'This is the sample text for Flutter TextScroll widget. ',
  ///   respectReducedMotion: true,
  /// )
  /// ```
  final bool respectReducedMotion;

  @override
  State<TextScroll> createState() => _TextScrollState();
}

class _TextScrollState extends State<TextScroll> with WidgetsBindingObserver {
  static const _black = Color(0xFF000000);
  static const _clear = Color(0x00000000);

  final _contentKey = GlobalKey();
  final _boxKey = GlobalKey();
  final _available = ValueNotifier(const BoxConstraints());
  final _scrollController = ScrollController(keepScrollOffset: false);
  late Duration _rest = widget.delayBefore ?? Duration.zero;
  Duration _restedFrom = Duration.zero;
  Timer? _pause;
  Duration _ticked = Duration.zero;
  Duration _painted = Duration.zero;
  double? _textWidth;
  double _roundExtent = 0;
  bool? _overflowed;
  bool _started = false;
  bool _held = false;
  bool _still = false;
  bool _running = false;
  bool _returning = false;
  bool _rewind = false;
  int _counter = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateHold();
  }

  @override
  void didChangeAccessibilityFeatures() {
    _updateHold();
    WidgetsBinding.instance.scheduleFrame();
  }

  void _updateHold() {
    final bool held = !TickerMode.valuesOf(context).enabled || widget.paused;
    final bool still =
        widget.respectReducedMotion &&
        (MediaQuery.disableAnimationsOf(context) ||
            View.of(
              context,
            ).platformDispatcher.accessibilityFeatures.reduceMotion);
    if (held == _held && still == _still) return;
    if (still != _still) _reset();
    _held = held;
    _still = still;
    _resumeAfterLayout();
  }

  @override
  void didUpdateWidget(covariant TextScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateHold();
    final Paint paint = Paint();
    TextStyle layoutOf(TextStyle? style) => (style ?? const TextStyle())
        .copyWith(foreground: paint, background: paint);
    final bool textChanged =
        widget.text != oldWidget.text ||
        widget.textSpan?.toPlainText() != oldWidget.textSpan?.toPlainText();
    if (textChanged && !widget.keepPositionOnTextChange ||
        widget.singleLine != oldWidget.singleLine ||
        widget.mode != oldWidget.mode ||
        widget.velocity != oldWidget.velocity ||
        widget.intervalSpaces != oldWidget.intervalSpaces ||
        layoutOf(widget.style).compareTo(layoutOf(oldWidget.style)) ==
            RenderComparison.layout) {
      _reset();
      _resumeAfterLayout();
      return;
    }
    if (textChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _goOnWithNewText());
    }
    if (widget.draggableWhenDone &&
        !_running &&
        _hasRoundsLeft &&
        oldWidget.numberOfReps != null &&
        _counter >= oldWidget.numberOfReps!) {
      _rewind = true;
      _resumeAfterLayout();
    } else if (widget.numberOfReps != oldWidget.numberOfReps) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _isResting && !_returning ? _resume() : _run();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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

    final bool loops =
        !_still &&
        widget.mode == TextScrollMode.endless &&
        widget.velocity.pixelsPerSecond.dx > 0 &&
        (_hasRoundsLeft || _running);
    final Widget content = NotificationListener<Notification>(
      onNotification: (notification) =>
          widget.absorbScrollNotifications &&
          (notification is ScrollNotification ||
              notification is ScrollMetricsNotification),
      child: Directionality(
        key: _contentKey,
        textDirection: widget.textDirection,
        child: _AvailableSpace(
          available: _available,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onMetricsChanged,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
                dragDevices: widget.selectable
                    ? null
                    : PointerDeviceKind.values.toSet(),
              ),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: _done && widget.draggableWhenDone
                    ? null
                    : const _TextScrollPhysics(),
                scrollDirection: Axis.horizontal,
                child: _TextBox(
                  key: _boxKey,
                  available: _available,
                  loops: loops,
                  onPaint: _onPaint,
                  text: _buildText(_span),
                  loop: SelectionContainer.disabled(
                    child: LayoutBuilder(
                      builder: (_, constraints) => constraints.maxWidth > 0
                          ? _buildText(
                              TextSpan(
                                children: [
                                  _span,
                                  TextSpan(
                                    text:
                                        '\u{00A0}' *
                                        (widget.intervalSpaces ?? 1),
                                  ),
                                  _span,
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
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
    return ListenableBuilder(
      listenable: _scrollController,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.dstOut,
        shaderCallback: (rect) => _fade(rect.width).createShader(rect),
        child: child,
      ),
      child: content,
    );
  }

  InlineSpan get _span => widget.textSpan ?? TextSpan(text: _text);

  Widget _buildText(InlineSpan content) {
    final Widget text = Text.rich(
      content,
      style: widget.style,
      textAlign: widget.textAlign,
    );
    if (!widget.selectable) return text;
    return SelectableRegion(
      selectionControls: emptyTextSelectionControls,
      child: text,
    );
  }

  LinearGradient _fade(double boxWidth) {
    final bool left = widget.fadeBorderSide != FadeBorderSide.right;
    final bool right = widget.fadeBorderSide != FadeBorderSide.left;
    final double? extent = widget.fadedBorderPixels;
    final double width = min(
      extent == null ? widget.fadedBorderWidth! : extent / boxWidth,
      left && right ? 0.5 : 1,
    );
    final (double start, double end) = _fadeStrengths(width * boxWidth);
    final bool ltr = widget.textDirection == TextDirection.ltr;
    Color shade(double strength) => _black.withValues(alpha: strength);
    return LinearGradient(
      colors: [
        left ? shade(ltr ? start : end) : _clear,
        _clear,
        _clear,
        right ? shade(ltr ? end : start) : _clear,
      ],
      stops: [0, left ? width : 0, right ? 1 - width : 1, 1],
    );
  }

  /// How strongly the edges at the start and at the end of the text fade, 0 to 1.
  (double, double) _fadeStrengths(double extent) {
    if (widget.fadeBorderVisibility == FadeBorderVisibility.always) {
      return (1, 1);
    }
    if (!_box.overflows) return (0, 0);
    if (widget.fadeBorderVisibility == FadeBorderVisibility.auto) return (1, 1);

    double strength(double hidden) => (hidden / extent).clamp(0, 1);
    final double untilHome = _box.roundExtent > 0
        ? _box.roundExtent - _position.pixels
        : double.infinity;
    return (
      strength(min(_position.extentBefore, untilHome)),
      strength(_position.extentAfter),
    );
  }

  /// Keeps the place in the round. A jump stops the scroll under way, which then
  /// goes on to the new end.
  void _goOnWithNewText() {
    if (!mounted ||
        _overflowed != true ||
        !_box.overflows ||
        !_differ(_box.textWidth, _textWidth!)) {
      return;
    }
    _textWidth = _box.textWidth;
    final double round = _roundExtent = _box.roundExtent;
    final double pixels = _position.pixels;
    if (!_running && pixels <= _position.maxScrollExtent) return;
    _scrollController.jumpTo(
      round > 0 && pixels > round ? pixels % round : pixels,
    );
  }

  Future<void> _run() async {
    if (!mounted || _held || _running || !_isSeen || !_canScroll) return;
    _running = true;
    bool atRest = true;
    _roundExtent = _box.roundExtent;
    final int generation = _generation;
    do {
      await _waitOut();
      if (_isStale(generation)) return;
      _started = true;
      final bool stops =
          widget.mode == TextScrollMode.bouncing || widget.pauseBetween != null;
      await _scrollTo(
        _target,
        generation,
        speedUp: stops || atRest,
        slowDown: stops || _counter + 1 == widget.numberOfReps,
      );
      if (_isStale(generation)) return;
      if (widget.mode == TextScrollMode.bouncing && !_returning) {
        _returning = true;
        _rest = widget.pauseOnBounce ?? Duration.zero;
        continue;
      }
      _scrollController.jumpTo(_position.minScrollExtent);
      _returning = false;
      _counter++;
      atRest = false;
      if (_hasRoundsLeft) _rest = widget.pauseBetween ?? Duration.zero;
    } while (_returning || _canScroll);
    setState(() => _running = false);
  }

  double _target() {
    if (widget.mode == TextScrollMode.endless) return _box.roundExtent;
    return _returning ? _position.minScrollExtent : _position.maxScrollExtent;
  }

  /// Scrolls until [target] is reached, also when it moves or when something
  /// else stops the scroll on the way. Takes a frame at least, so that no loop
  /// around it can freeze the app.
  Future<void> _scrollTo(
    double Function() target,
    int generation, {
    bool speedUp = true,
    bool slowDown = true,
  }) async {
    do {
      final Duration frame = _now;
      final double distance = (target() - _position.pixels).abs();
      if (distance > _tolerance) {
        final Duration cruise = Duration(
          milliseconds: (distance * 1000 / widget.velocity.pixelsPerSecond.dx)
              .clamp(1, const Duration(days: 365).inMilliseconds)
              .round(),
        );
        final Duration ramp = widget.rampDuration ?? Duration.zero;
        final int ramps = (speedUp ? 1 : 0) + (slowDown ? 1 : 0);
        final Duration ramping = ramp * ramps;
        final Duration duration = ramping > cruise * 2
            ? cruise * 2
            : cruise + ramping * 0.5;
        final double share = ramps == 0
            ? 0
            : min(ramp.inMicroseconds / duration.inMicroseconds, 1 / ramps);
        await _scrollController.animateTo(
          target(),
          duration: duration,
          curve: _RampCurve(speedUp ? share : 0, slowDown ? share : 0),
        );
        speedUp = false;
      }
      if (_isStale(generation)) return;
      if (frame == _now) {
        await _nextFrame();
      }
    } while (!_isStale(generation) && _differ(target(), _position.pixels));
  }

  Future<void> _waitOut() {
    if (!_isResting) return Future.value();
    final completer = Completer<void>();
    _restedFrom = _now;
    // The app's first frame has no time yet.
    if (_restedFrom == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restedFrom = _now);
    }
    _pause = Timer(_rest, () {
      _rest = Duration.zero;
      completer.complete();
    });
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
      return false;
    }
    if (_isResting &&
        _returning &&
        _differ(_position.maxScrollExtent, _position.pixels)) {
      _returning = false;
      _rest = Duration.zero;
      _resume();
      return false;
    }
    _run();
    return false;
  }

  /// Holds the scroll while the text is not painted, e.g. in a list row that is
  /// kept alive off screen.
  void _onScroll() {
    if (!_running || _ticked == _now) return;
    if (!_isSeen) _resumeAfterLayout();
    _ticked = _now;
  }

  void _onPaint() {
    if (!_isSeen && !_running) _resumeAfterLayout();
    _painted = _now;
  }

  void _reset() {
    if (_started) _rest = Duration.zero;
    _counter = 0;
    _returning = false;
    _rewind = true;
  }

  void _resumeAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resume();
      });

  void _resume() {
    final bool stays = _done && widget.draggableWhenDone;
    _generation++;
    if (_pause?.isActive ?? false) {
      _pause!.cancel();
      if (_restedFrom > Duration.zero) _rest -= _now - _restedFrom;
    }
    _running = false;
    if (!_scrollController.hasClients || !_position.hasContentDimensions) {
      return;
    }
    _scrollController.jumpTo(
      _rewind || !_canScroll && !stays
          ? _position.minScrollExtent
          : _position.pixels,
    );
    _rewind = false;
    _textWidth = _box.textWidth;
    setState(() => _overflowed = _box.overflows);
    _run();
  }

  bool get _done => _still || !_hasRoundsLeft && !_running;

  String get _text => widget.singleLine
      ? widget.text.trim().replaceAll(RegExp(r'\s*[\r\n\u2028\u2029]\s*'), ' ')
      : widget.text;

  bool get _hasRoundsLeft {
    final int? maxReps = widget.numberOfReps;
    return maxReps == null || _counter < maxReps;
  }

  bool get _canScroll =>
      !_still &&
      _hasRoundsLeft &&
      _box.overflows &&
      widget.velocity.pixelsPerSecond.dx > 0 &&
      (widget.mode == TextScrollMode.bouncing || _box.roundExtent > 0);

  bool get _isResting => _rest > Duration.zero;

  /// Whether the text was painted since the scroll last moved it.
  bool get _isSeen => _painted >= _ticked;

  Duration get _now => WidgetsBinding.instance.currentSystemFrameTimeStamp;

  bool _isStale(int generation) => generation != _generation || !mounted;

  bool _differ(double a, double b) => (a - b).abs() > _tolerance;

  ScrollPosition get _position => _scrollController.position;

  _RenderTextBox get _box =>
      _boxKey.currentContext!.findRenderObject()! as _RenderTextBox;
}

/// Gains speed evenly over the first [up] of the time, keeps it, and loses it
/// evenly over the last [down] of the time.
class _RampCurve extends Curve {
  const _RampCurve(this.up, this.down);

  final double up;
  final double down;

  @override
  double transformInternal(double t) {
    final double speed = 1 / (1 - up / 2 - down / 2);
    if (t < up) return speed * t * t / (2 * up);
    if (t > 1 - down) return 1 - speed * (1 - t) * (1 - t) / (2 * down);
    return speed * (t - up / 2);
  }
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
    // The callback drops the record that a parent measured the text, and a change
    // in it would then stop here. Asking again restores it.
    getMaxIntrinsicHeight(double.infinity);
  }
}

enum _TextSlot { text, loop }

/// Lays out [text], and shows [loop] in its place when the text doesn't fit the
/// [available] width and [loops] is set. Both are measured in one layout, so the
/// numbers always belong to what is on screen. To a parent that sizes itself by
/// its content only [text] counts, so scrolling never widens the layout around it,
/// and to a screen reader too, so it reads the text once.
class _TextBox
    extends SlottedMultiChildRenderObjectWidget<_TextSlot, RenderBox> {
  const _TextBox({
    super.key,
    required this.available,
    required this.onPaint,
    required this.loops,
    required this.text,
    required this.loop,
  });

  final ValueNotifier<BoxConstraints> available;
  final VoidCallback onPaint;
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
      _RenderTextBox(available, onPaint, loops);

  @override
  void updateRenderObject(BuildContext context, _RenderTextBox renderObject) {
    renderObject.loops = loops;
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
  _RenderTextBox(this.available, this.onPaint, this._loops);

  final ValueNotifier<BoxConstraints> available;
  final VoidCallback onPaint;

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
    _text.layout(constraints, parentUsesSize: true);
    textWidth = _text.size.width;
    overflows = maxWidth > 0 && textWidth > maxWidth + _tolerance;
    _loop.layout(
      _loops && overflows ? constraints : BoxConstraints.tight(Size.zero),
      parentUsesSize: true,
    );
    final double extent = _loop.size.width - textWidth;
    roundExtent = extent > _tolerance ? extent : 0;
    final double width = max(minWidth, _loop.size.width);
    if (textWidth < width) {
      _text.layout(constraints.tighten(width: width), parentUsesSize: true);
    }
    size = _shown.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    onPaint();
    context.paintChild(_shown, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _shown.hitTest(result, position: position);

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
/// [whereHidden] - show the border only on an edge that hides text, so the first
/// and last letters are clear when the text rests there
enum FadeBorderVisibility { always, auto, whereHidden }
