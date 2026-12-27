#!/bin/sh
# Regenerates doc/demo.gif and doc/options.gif from example/tool/readme_demo.dart. Set FLUTTER="fvm flutter" to use the pinned SDK.
set -e
cd "$(dirname "$0")/../example"
${FLUTTER:-flutter} test tool/readme_gif_test.dart
