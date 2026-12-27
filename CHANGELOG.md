## 0.4.0

Changes that may need a hand edit when upgrading from 0.3.0:
* **`selectable: true`:** `TextScroll` no longer depends on Material, so `selectable: true` no longer shows selection handles, or a copy menu on any platform (including right-click menus on macOS, Windows and Linux). Leave `selectable` off and wrap `TextScroll` in a `SelectionArea` if you need them.
* **Widget tests — `pumpAndSettle()`:** overflowing text without a pause (`endless` without `pauseBetween`, or `bouncing` without `pauseBetween` or `pauseOnBounce`) now starts each round in the same frame, so `pumpAndSettle()` times out instead of settling after one round. Use `pump(duration)` instead, or set `numberOfReps` (or a pause, `paused: true`, or `TickerMode(enabled: false, ...)`).
* **Widget tests — finders and `Text` inspection:**
  * endless text that doesn't fit is followed by its copy from the first frame on, so update `find.text(...)` checks on scrolling endless text to `find.textContaining(...)`;
  * `TextScroll` now builds `Text.rich`, so `tester.widget<Text>(...).data` is `null` for every text — read `text.textSpan!.toPlainText()` instead;
  * `SelectableText` is no longer in the widget tree, so replace `find.byType(SelectableText)` with `find.byType(SelectableRegion)` or `find.byType(TextScroll)`.
* **Exhaustive switches on `FadeBorderVisibility`:** add a case for the new `FadeBorderVisibility.whereHidden` value.

New and fixed:
* add `TextScroll.rich` for spans in different styles (#39)
* add `rampDuration` for a smooth start and stop (#42)
* add `draggableWhenDone`: drag the text after its last round (#48)
* add `fadedBorderPixels`, and `FadeBorderVisibility.whereHidden` to fade only an edge that hides text (#36)
* add `keepPositionOnTextChange` for text with a changing value (#37)
* add `singleLine` to show line breaks as spaces
* add `paused` and `respectReducedMotion`
* add `absorbScrollNotifications` to keep the text's scroll notifications from the widgets around it
* never show a scrollbar (#35)
* start or stop scrolling when the widget's width changes, on a resize or a rotation (#40)
* restart when the text scale, a `DefaultTextStyle`, a font that loads late or anything else changes the text's width
* `TextScrollMode.bouncing`: keep scrolling through a resize, and pause once, at the new end
* show a single copy of the text after the last round of `numberOfReps`
* start every round at once, without a rest of up to 50 ms
* stop counting rounds of `numberOfReps` while the text fits, and count from zero when it stops fitting
* hold while `TickerMode` is off, delays and pauses included, and go on from the same place
* hold while a list row is kept alive off screen, so it doesn't use up its rounds there
* count `delayBefore` from when the text first has to scroll, and keep it when `velocity` changes
* stand still when at most half a pixel is hidden, or when the widget has no width
* stand still in endless mode when the copy adds no width, e.g. between two short lines around a long one; bouncing mode scrolls such text
* stop throwing on a `velocity` close to zero
* stop scheduling timers and frames while nothing scrolls
* `selectable: true` no longer doubles text that fits; in endless mode its selection is lost when the scrolling starts or ends
* stop throwing in a `SelectionArea`; selecting all copies the text once, and the highlight doesn't show while the text's copy is on screen
* screen readers read the text once, at any point of a round
* no longer widen a table column or an `IntrinsicWidth` parent by the text's copy, or add height inside `IntrinsicHeight`
* stop taking over the scroll offset of a list with the same `PageStorageKey`
* fix short text keeping the width it had before a change
* `fadedBorder`: fade the exact `fadedBorderWidth` on each side, at most half of the width when both sides fade
* `fadedBorder`: work inside parents that ask for intrinsic sizes, and leave text that fits untouched after the first frame with `FadeBorderVisibility.auto`
* scroll with the same physics on every platform

## 0.3.0
* require Dart 3.11 and Flutter 3.41
* fix a null check crash when the widget is not laid out yet (#45)
* fix the `duration > Duration.zero` assertion: a negative velocity now stands still, like zero (#43)
* restart when `text` changes, in bouncing mode too (#44)
* restart when `mode`, `intervalSpaces` or a layout-changing `style` changes
* count `numberOfReps` in full rounds: in endless mode `numberOfReps: n` now scrolls n rounds, not n - 1
* restart at the new speed when `velocity` changes, in bouncing mode too and with `numberOfReps` set
* count `numberOfReps` from zero after a restart, so a change scrolls again once the rounds ran out
* resume scrolling when `numberOfReps` is raised or removed after the rounds ran out
* cancel pending `delayBefore`, `pauseBetween` and `pauseOnBounce` timers on dispose
* stop throwing `setState() or markNeedsBuild() called during build` in an ancestor scroll listener when the text changes

## 0.2.1
* bug fixes and improvements

## 0.2.0
* added support for dynamically updating widget parameters, enabling users to control scrolling behavior from parent widgets
* added border fade effect
* added bouncing mode animation pause at end of text
* bug fixes and improvements

## 0.1.2
* bug fixes

## 0.1.1
* allow `pauseBetween` in `TextScrollMode.endless` mode

## 0.1.0
* add `intervalSpaces` property for `TextScrollMode.endless`
* bug fixes

## 0.0.5
* tidy up static analysis warnings after Flutter upgrade to 3.0.2

## 0.0.4
* introduce `textDirection` property

## 0.0.3
* update docs
* add `selectable` property

## 0.0.2
* fix flex behavior
* update docs

## 0.0.1

### Initial release
* endless and bouncing auto-scrolling
* velocity
* delay
* pause
* max repetitions number
* style
* text alignment