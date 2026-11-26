import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Future<PhotoViewController> _pump(WidgetTester tester, bool reset) async {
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
          resetOnRelease: reset,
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

Future<void> _pinch(WidgetTester tester) async {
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
}

void main() {
  testWidgets('resetOnRelease animates back to the initial scale (#486)',
      (tester) async {
    final c = await _pump(tester, true);
    final s0 = c.scale!;
    await _pinch(tester);
    expect(c.scale!, closeTo(s0, 0.001));
    expect(c.position, Offset.zero);
  });

  testWidgets('default keeps the zoom after release', (tester) async {
    final c = await _pump(tester, false);
    final s0 = c.scale!;
    await _pinch(tester);
    expect(c.scale!, greaterThan(s0 * 1.5));
  });
}
