import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _app(
  PhotoViewController c, {
  dynamic minScale,
  dynamic maxScale,
  ScaleStateCycle? cycle,
  bool strict = false,
  PhotoViewScaleStateController? states,
  Size childSize = const Size(200, 200),
}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: c,
            scaleStateController: states,
            childSize: childSize,
            minScale: minScale,
            maxScale: maxScale,
            scaleStateCycle: cycle,
            strictScale: strict,
            enablePanAlways: true,
            child: const SizedBox(width: 200, height: 200),
          ),
        ),
      ),
    );

Future<void> _doubleTap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      '#516 documented default: double taps cycle initial -> covering -> '
      'original size -> initial; use scaleStateCycle for a two-state toggle',
      (tester) async {
    final c = PhotoViewController();
    await tester
        .pumpWidget(_app(c, maxScale: 8.0, childSize: const Size(200, 100)));
    await tester.pump();
    expect(c.scale, 2.0);
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 4.0);
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 1.0);
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 2.0);
  });

  testWidgets('#516/#540: custom scaleStateCycle is honored from any state',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(
      c,
      maxScale: 10.0,
      cycle: (state) => state == PhotoViewScaleState.initial
          ? PhotoViewScaleState.originalSize
          : PhotoViewScaleState.initial,
    ));
    await tester.pump();
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 1.0, reason: 'originalSize is scale 1.0');
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 2.0, reason: 'back to initial (contained = 2.0)');
  });

  testWidgets('#85: strictScale never lets a pinch exceed maxScale',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c, maxScale: 3.0, strict: true));
    await tester.pump();
    const f = Offset(200, 200);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    double maxSeen = 0;
    for (var i = 1; i <= 15; i++) {
      await g1.moveTo(f - Offset(20.0 + 12 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 12 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
      if (c.scale! > maxSeen) {
        maxSeen = c.scale!;
      }
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
    expect(maxSeen, lessThanOrEqualTo(3.0 + 1e-9));
  });

  testWidgets(
      '#85: without strictScale the pinch may overshoot, then springs back',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c, maxScale: 3.0));
    await tester.pump();
    const f = Offset(200, 200);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    double maxSeen = 0;
    for (var i = 1; i <= 15; i++) {
      await g1.moveTo(f - Offset(20.0 + 12 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 12 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
      if (c.scale! > maxSeen) {
        maxSeen = c.scale!;
      }
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
    expect(maxSeen, greaterThan(3.0));
    expect(c.scale, closeTo(3.0, 1e-6));
  });

  testWidgets('#296: minScale == maxScale disables zooming by double tap',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c, minScale: 2.0, maxScale: 2.0));
    await tester.pump();
    await _doubleTap(tester, const Offset(200, 200));
    expect(c.scale, 2.0);
  });

  testWidgets('#523: controller.scale is available right after the first frame',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c));
    await tester.pump();
    expect(c.scale, isNotNull);
  });
}
