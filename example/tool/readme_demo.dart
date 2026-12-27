import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:text_scroll/text_scroll.dart';

const _bg = Color(0xFFFFFFFF);
const _cardBg = Color(0xFFF8FAFC);
const _border = Color(0xFFE2E8F0);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _accent = Color(0xFFC2410C);

class _PreviewFrame extends StatelessWidget {
  const _PreviewFrame({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 15,
          height: 1.35,
          color: _ink,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: _cardBg,
            border: Border.all(color: _border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.label,
    required this.child,
    this.labelWidth = 128,
  });

  final String label;
  final Widget child;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _muted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: child,
          ),
        ),
      ],
    );
  }
}

class HeroDemoApp extends StatelessWidget {
  const HeroDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PreviewFrame(
      rows: [
        _PreviewRow(
          label: 'endless',
          child: TextScroll(
            'The quick brown fox jumps over the lazy dog near the river. ',
            intervalSpaces: 10,
            velocity: Velocity(pixelsPerSecond: Offset(58, 0)),
          ),
        ),
        _PreviewRow(
          label: 'bouncing + ramp',
          child: TextScroll(
            'Scrolls to the end, pauses cleanly, and eases back to the start.',
            mode: TextScrollMode.bouncing,
            velocity: Velocity(pixelsPerSecond: Offset(82, 0)),
            pauseBetween: Duration(milliseconds: 550),
            pauseOnBounce: Duration(milliseconds: 550),
            rampDuration: Duration(milliseconds: 450),
          ),
        ),
        _PreviewRow(
          label: 'rich + smart fade',
          child: TextScroll.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Now playing  ',
                  style: TextStyle(color: _accent, fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: 'Clair de Lune',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: ' — Suite bergamasque by Claude Debussy'),
              ],
            ),
            mode: TextScrollMode.bouncing,
            velocity: Velocity(pixelsPerSecond: Offset(72, 0)),
            pauseBetween: Duration(milliseconds: 550),
            pauseOnBounce: Duration(milliseconds: 550),
            rampDuration: Duration(milliseconds: 450),
            fadedBorder: true,
            fadedBorderPixels: 28,
            fadeBorderVisibility: FadeBorderVisibility.whereHidden,
          ),
        ),
        _PreviewRow(
          label: 'fits its space',
          child: TextScroll('Short text stays still'),
        ),
      ],
    );
  }
}

class OptionsDemoApp extends StatelessWidget {
  const OptionsDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const compareText =
        'Faded edges at 32 px — compare left edge at rest and during motion.';
    return const _PreviewFrame(
      rows: [
        _PreviewRow(
          label: 'fade: auto',
          labelWidth: 162,
          child: TextScroll(
            compareText,
            mode: TextScrollMode.bouncing,
            velocity: Velocity(pixelsPerSecond: Offset(75, 0)),
            delayBefore: Duration(milliseconds: 700),
            pauseBetween: Duration(milliseconds: 700),
            pauseOnBounce: Duration(milliseconds: 700),
            fadedBorder: true,
            fadedBorderPixels: 32,
            fadeBorderVisibility: FadeBorderVisibility.auto,
          ),
        ),
        _PreviewRow(
          label: 'fade: whereHidden',
          labelWidth: 162,
          child: TextScroll(
            compareText,
            mode: TextScrollMode.bouncing,
            velocity: Velocity(pixelsPerSecond: Offset(75, 0)),
            delayBefore: Duration(milliseconds: 700),
            pauseBetween: Duration(milliseconds: 700),
            pauseOnBounce: Duration(milliseconds: 700),
            fadedBorder: true,
            fadedBorderPixels: 32,
            fadeBorderVisibility: FadeBorderVisibility.whereHidden,
          ),
        ),
        _PreviewRow(
          label: 'keepPositionOnTextChange',
          labelWidth: 162,
          child: _CountdownRow(),
        ),
      ],
    );
  }
}

class _CountdownRow extends StatefulWidget {
  const _CountdownRow();

  @override
  State<_CountdownRow> createState() => _CountdownRowState();
}

class _CountdownRowState extends State<_CountdownRow> {
  int _seconds = 9;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds = _seconds > 1 ? _seconds - 1 : 9);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextScroll(
      'Live session keeps scrolling — starts in 0:0$_seconds without resetting. ',
      intervalSpaces: 10,
      velocity: const Velocity(pixelsPerSecond: Offset(58, 0)),
      keepPositionOnTextChange: true,
    );
  }
}
