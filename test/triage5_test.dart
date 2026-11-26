import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Future<PhotoViewController> _pump(WidgetTester tester) async {
  final c = PhotoViewController();
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 400,
        height: 400,
        child: PhotoView.customChild(
          controller: c,
          childSize: const Size(100, 100),
          child: const ColoredBox(
              color: Color(0xFF00FF00),
              child: SizedBox(width: 100, height: 100)),
        ),
      ),
    ),
  ));
  await tester.pump();
  return c;
}

void main() {
  testWidgets(
      'image never moves faster than the fingers when panning while zoomed (#116)',
      (tester) async {
    final c = await _pump(tester);
    c.updateMultiple(scale: 20.0);
    await tester.pump();
    const f = Offset(200, 200);
    final g1 = await tester.startGesture(f - const Offset(30, 0));
    final g2 = await tester.startGesture(f + const Offset(30, 0));
    await g1.moveBy(const Offset(1, 0));
    await g2.moveBy(const Offset(1, 0));
    await tester.pump();
    final p0 = c.position;
    for (var i = 1; i <= 10; i++) {
      await g1.moveBy(const Offset(-5, 0));
      await g2.moveBy(const Offset(-5, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final moved = c.position.dx - p0.dx;
    // Never faster than the fingers (50px). The first ~16px are the touch
    // slop, before the scale gesture is accepted.
    expect(moved, lessThan(0));
    expect(moved, greaterThanOrEqualTo(-50.5));
    expect(moved, lessThan(-30));
    await g1.up();
    await g2.up();
    await tester.pump(const Duration(seconds: 1));
  });
}
