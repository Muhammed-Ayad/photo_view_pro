import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _wrap(Widget child, {double? w, double? h}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: w, height: h, child: child),
      ),
    );

PhotoView _view({PhotoViewController? c}) => PhotoView.customChild(
      controller: c,
      childSize: const Size(100, 50),
      child: const SizedBox(width: 100, height: 50),
    );

void main() {
  for (final size in [
    const Size(0, 0),
    const Size(0, 300),
    const Size(300, 0),
    const Size(1, 1),
  ]) {
    testWidgets('does not throw when the viewer is $size', (tester) async {
      await tester.pumpWidget(_wrap(_view(), w: size.width, h: size.height));
      await tester.pump();
      await tester.pumpWidget(_wrap(_view(), w: 300, h: 300));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('resizing the viewer keeps a valid scale', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_wrap(_view(c: c), w: 400, h: 400));
    await tester.pump();
    expect(c.scale, 4.0);
    await tester.pumpWidget(_wrap(_view(c: c), w: 200, h: 200));
    await tester.pump();
    expect(c.scale, 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the viewer mid-gesture does not throw', (tester) async {
    await tester.pumpWidget(_wrap(_view(), w: 300, h: 300));
    final g1 = await tester.startGesture(const Offset(100, 100));
    final g2 = await tester.startGesture(const Offset(200, 100));
    await g1.moveBy(const Offset(-20, 0));
    await g2.moveBy(const Offset(20, 0));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await g1.up();
    await g2.up();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('swapping the controller works and keeps scaleState in sync',
      (tester) async {
    final a = PhotoViewController();
    final b = PhotoViewController();
    final sc = PhotoViewScaleStateController();
    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        controller: a,
        scaleStateController: sc,
        childSize: const Size(100, 50),
        child: const SizedBox(width: 100, height: 50),
      ),
      w: 300,
      h: 300,
    ));
    await tester.pump();
    expect(sc.scaleState, PhotoViewScaleState.initial);

    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        controller: b,
        scaleStateController: sc,
        childSize: const Size(100, 50),
        child: const SizedBox(width: 100, height: 50),
      ),
      w: 300,
      h: 300,
    ));
    await tester.pump();
    expect(b.scale, 3.0);
    b.scale = 6.0;
    await tester.pump();
    expect(b.scale, 6.0);
    expect(sc.scaleState, PhotoViewScaleState.zoomedIn);

    a.scale = 1.0;
    await tester.pump();
    expect(sc.scaleState, PhotoViewScaleState.zoomedIn);
    expect(tester.takeException(), isNull);
  });
}
