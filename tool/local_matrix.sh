#!/bin/bash
# usage: matrix.sh VERSION  (3.10.6 | 3.19.6 | 3.27.4 | current)
v=$1
if [ "$v" = current ]; then SDK=$HOME/sdk/flutter; else SDK=$HOME/sdks/$v/flutter; fi
d=/tmp/mv_$v; rm -rf $d/lib $d/test; mkdir -p $d; cp -r /tmp/photo_view/lib /tmp/photo_view/test /tmp/photo_view/pubspec.yaml /tmp/photo_view/analysis_options.yaml $d/
cd $d; export CI=true PATH=$SDK/bin:$PATH
flutter pub get >/dev/null 2>&1
echo "== Flutter $v: $(flutter --version --no-version-check 2>&1 | head -1)"
echo "analyze: $(flutter analyze lib 2>&1 | tail -1)"
echo "tests: $(flutter test -r expanded 2>&1 | tail -1)"
