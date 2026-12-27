# text_scroll

`TextScroll` is a Flutter widget that scrolls text which doesn't fit its space (marquee text). Text that fits stays still.

![TextScroll demo](https://raw.githubusercontent.com/yurii-khi/text_scroll/dev/doc/demo.gif)

## Quick start

```sh
flutter pub add text_scroll
```

```dart
import 'package:text_scroll/text_scroll.dart';

TextScroll('This is the sample text for Flutter TextScroll widget. ')
```

Requires Dart 3.11 and Flutter 3.41 or newer.

## Highlights

- **Modes & timing** — `endless` loops and `bouncing` back-and-forth, custom speed, initial delay, pauses between rounds and at the bounce, limited rounds, and smooth `rampDuration` easing
- **Styled & readable** — `TextScroll.rich` for mixed spans, `style`, `textAlign`, right-to-left text, `singleLine` for text with line breaks, and `selectable` text
- **Faded edges** — percentage or pixel widths (`fadedBorderPixels`), per-side control, and `FadeBorderVisibility.whereHidden` to fade only edges that hide text
- **Interactive & accessible** — `paused`, `respectReducedMotion`, `draggableWhenDone`, `keepPositionOnTextChange` for live values, and `absorbScrollNotifications`

![Faded edges comparison and keepPositionOnTextChange](https://raw.githubusercontent.com/yurii-khi/text_scroll/dev/doc/options.gif)

## Examples

Custom settings:

```dart
TextScroll(
  'This is the sample text for Flutter TextScroll widget. ',
  mode: TextScrollMode.bouncing,
  velocity: Velocity(pixelsPerSecond: Offset(150, 0)),
  delayBefore: Duration(milliseconds: 500),
  numberOfReps: 5,
  pauseBetween: Duration(milliseconds: 50),
  pauseOnBounce: Duration(milliseconds: 300),
  rampDuration: Duration(milliseconds: 400),
  style: TextStyle(color: Colors.green),
  textAlign: TextAlign.right,
  selectable: true,
)
```

Words in different styles with smart faded edges:

```dart
TextScroll.rich(
  TextSpan(
    text: 'Now playing: ',
    children: [
      TextSpan(
        text: 'Clair de Lune',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ],
  ),
  fadedBorder: true,
  fadedBorderPixels: 28,
  fadeBorderVisibility: FadeBorderVisibility.whereHidden,
)
```

## Reference

<details>
<summary><strong>All parameters</strong></summary>

| Parameter | Default | What it does |
|---|---|---|
| `text` | — | The text to show. Scrolls only when it doesn't fit. |
| `mode` | `TextScrollMode.endless` | `endless` or `bouncing`. |
| `velocity` | 80 px/s | Scroll speed, from `pixelsPerSecond.dx`. Zero or negative stands still. |
| `delayBefore` | none | Delay before the first round. |
| `pauseBetween` | none | Pause at the start of every next round. |
| `pauseOnBounce` | none | Pause at the end before turning back (`bouncing`). |
| `numberOfReps` | unlimited | How many full rounds to scroll before stopping at the start, with the text shown once. |
| `intervalSpaces` | 1 | Spaces between the text and its copy (`endless` only). |
| `style` | none | The text's `TextStyle`. |
| `textAlign` | none | Alignment when the text fits. |
| `textDirection` | `TextDirection.ltr` | Text direction. Right-to-left text scrolls from left to right. |
| `selectable` | `false` | Lets the user select the text while it stands still, with a mouse or a long press, and copy it with the keyboard. For selection handles, or a copy menu on any platform, leave `selectable` off and put a `SelectionArea` around the widget instead. |
| `fadedBorder` | `false` | Fades the text out towards the edges. |
| `fadedBorderWidth` | `0.2` | Width of the fade, as a fraction of the widget's width; at most half when both sides fade. |
| `fadeBorderSide` | `FadeBorderSide.both` | Which edges fade: `left`, `right` or `both`. |
| `fadeBorderVisibility` | `FadeBorderVisibility.auto` | `auto` fades only text that doesn't fit; `always` fades any text; `whereHidden` fades only an edge that hides text, so the text is clear where it rests. |
| `fadedBorderPixels` | none | Width of the fade in pixels, instead of `fadedBorderWidth`. |
| `draggableWhenDone` | `false` | Lets the user drag the text after the last round of `numberOfReps`, or at once under `respectReducedMotion`. |
| `rampDuration` | none | Time to reach full speed from a standstill, and to slow down to one. |
| `keepPositionOnTextChange` | `false` | Goes on from the same place when only `text` changes, instead of restarting. |
| `singleLine` | `false` | Shows line breaks in `text` as spaces. |
| `absorbScrollNotifications` | `false` | Keeps the text's scroll notifications from the widgets around it. |
| `paused` | `false` | Holds the text where it is, until set back to `false`. |
| `respectReducedMotion` | `false` | Shows the text at its start and doesn't scroll while the system asks for less motion. |

</details>

<details>
<summary><strong>Modes, restarts &amp; lifecycle</strong></summary>

### Modes

- `TextScrollMode.endless` (default) scrolls in one direction and loops. The text is followed by a copy of itself, `intervalSpaces` apart, so the loop has no visible jump. Text with line breaks may stand still in this mode: use `bouncing` or `singleLine` for it.
- `TextScrollMode.bouncing` scrolls to the end, then back to the start.

### Changing parameters

`TextScroll` restarts from the start when `text`, `mode`, `velocity`, `intervalSpaces` or a layout-changing `style` changes, and when anything else changes the text's width, such as the text scale. With `keepPositionOnTextChange` a new `text` alone goes on from the same place. A change in color only does not restart. When its own width changes, it stops once the text fits and starts once it doesn't. While `TickerMode` is off, or its list row is kept alive off screen, it holds its place. Pauses and timers are cancelled when the widget is disposed.

</details>

## See also

- [GitHub repository](https://github.com/yurii-khi/text_scroll)
- [pub.dev package](https://pub.dev/packages/text_scroll)
- [API reference](https://pub.dev/documentation/text_scroll/latest/text_scroll/TextScroll-class.html)
