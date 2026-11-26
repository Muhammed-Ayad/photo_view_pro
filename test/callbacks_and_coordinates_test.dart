import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _app(PhotoViewController c,
        {PhotoViewImageScaleStartCallback? onStart,
        PhotoViewImageScaleUpdateCallback? onUpdate}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned(
          left: 50,
          top: 60,
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: c,
            childSize: const Size(200, 100),
            onScaleStart: onStart,
            onScaleUpdate: onUpdate,
            enablePanAlways: true,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      ]),
    );

void main() {
  testWidgets('onScaleStart and onScaleUpdate are called (issues #559, #90)',
      (tester) async {
    final c = PhotoViewController();
    var starts = 0;
    var updates = 0;
    double? lastScale;
    await tester.pumpWidget(_app(
      c,
      onStart: (_, __, ___) => starts++,
      onUpdate: (_, details, value) {
        updates++;
        lastScale = value.scale;
      },
    ));
    await tester.pump();
    const f = Offset(250, 260);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    for (var i = 1; i <= 5; i++) {
      await g1.moveTo(f - Offset(20.0 + 10 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 10 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(starts, greaterThanOrEqualTo(1));
    expect(updates, greaterThan(0));
    expect(lastScale, greaterThan(2.0));
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
  });

  testWidgets('localToChild maps a tap to child coordinates (#262, #546)',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c));
    await tester.pump();
    // Viewport origin is (50, 60); contained scale is 2 (200x100 -> 400x200).
    // Viewport centre (250, 260) is the child's centre (100, 50).
    expect(c.localToChild(const Offset(200, 200)), const Offset(100, 50));
    // 100 px right of centre on screen = 50 px right in child space.
    final p = c.localToChild(const Offset(300, 200))!;
    expect(p.dx, closeTo(150, 0.001));
    expect(p.dy, closeTo(50, 0.001));
    // The child's top-left corner on screen is at local (0, 100).
    final corner = c.localToChild(const Offset(0, 100))!;
    expect(corner.dx, closeTo(0, 0.001));
    expect(corner.dy, closeTo(0, 0.001));
  });

  test('localToChild is null while not attached', () {
    expect(PhotoViewController().localToChild(Offset.zero), isNull);
  });
}
