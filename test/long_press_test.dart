import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _app({
  PhotoViewImageLongPressCallback? onLongPress,
  PhotoViewController? c,
  Size child = const Size(200, 100),
  dynamic initial,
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
            childSize: child,
            onLongPress: onLongPress,
            initialScale: initial,
            child: SizedBox(width: child.width, height: child.height),
          ),
        ),
      ),
    );

void main() {
  testWidgets('onLongPress fires with the pressed position (#548, #358)',
      (tester) async {
    LongPressStartDetails? got;
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c: c, onLongPress: (_, d, __) => got = d));
    await tester.pump();
    await tester.longPressAt(const Offset(250, 210));
    await tester.pumpAndSettle();
    expect(got, isNotNull);
    expect(got!.localPosition, const Offset(250, 210));
    // The long press target maps to a point in the child.
    final p = c.localToChild(got!.localPosition)!;
    expect(p.dx, closeTo(125, 0.001));
  });

  testWidgets('a quick tap does not trigger onLongPress', (tester) async {
    var long = 0;
    await tester.pumpWidget(_app(onLongPress: (_, __, ___) => long++));
    await tester.pump();
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(seconds: 1));
    expect(long, 0);
  });

  testWidgets('long press still lets you pinch afterwards', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c: c, onLongPress: (_, __, ___) {}));
    await tester.pump();
    final s0 = c.scale!;
    const f = Offset(200, 200);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    for (var i = 1; i <= 8; i++) {
      await g1.moveTo(f - Offset(20.0 + 10 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 10 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
    expect(c.scale!, greaterThan(s0));
  });

  testWidgets('containedNoScaleUp: small child stays 1.0, large one shrinks',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(
        c: c,
        child: const Size(100, 50),
        initial: PhotoViewComputedScale.containedNoScaleUp));
    await tester.pump();
    expect(c.scale, 1.0);
    final c2 = PhotoViewController();
    await tester.pumpWidget(_app(
        c: c2,
        child: const Size(800, 400),
        initial: PhotoViewComputedScale.containedNoScaleUp));
    await tester.pump();
    expect(c2.scale, 0.5);
  });
}
