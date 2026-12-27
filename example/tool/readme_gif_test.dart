import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'readme_demo.dart';

const frameInterval = Duration(milliseconds: 80);

Future<void> loadRoboto() {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    loader.addFont(File('$dir/$name').readAsBytes().then(ByteData.sublistView));
  }
  return loader.load();
}

Future<img.Image> capture(WidgetTester tester, GlobalKey boundary) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final frame = await tester.runAsync(() async {
    final image = await render.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return img.Image.fromBytes(
      width: image.width,
      height: image.height,
      bytes: bytes!.buffer,
      numChannels: 4,
    );
  });
  return frame!;
}

Future<void> recordGif(
  WidgetTester tester, {
  required Widget widget,
  required Size size,
  required int frameCount,
  required int numColors,
  required String output,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final boundary = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: boundary, child: widget));

  final encoder = img.GifEncoder(
    repeat: 0,
    delay: frameInterval.inMilliseconds ~/ 10,
    numColors: numColors,
    quantizerType: img.QuantizerType.octree,
    dither: img.DitherKernel.none,
  );
  for (var i = 0; i < frameCount; i++) {
    await tester.pump(frameInterval);
    encoder.addFrame(await capture(tester, boundary));
  }
  // Dispose timers cleanly before test ends.
  await tester.pumpWidget(const SizedBox.shrink());
  File(output).writeAsBytesSync(encoder.finish()!);
}

void main() {
  testWidgets('render the README hero demo', (tester) async {
    await tester.runAsync(loadRoboto);
    await recordGif(
      tester,
      widget: const HeroDemoApp(),
      size: const Size(560, 200),
      frameCount: 70,
      numColors: 24,
      output: '../doc/demo.gif',
    );
  });

  testWidgets('render the README options preview', (tester) async {
    await tester.runAsync(loadRoboto);
    await recordGif(
      tester,
      widget: const OptionsDemoApp(),
      size: const Size(560, 154),
      frameCount: 75,
      numColors: 16,
      output: '../doc/options.gif',
    );
  });
}
