import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Future<PhotoViewController> _pump(WidgetTester tester,
    {bool enableDoubleTap = true}) async {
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
          enableDoubleTap: enableDoubleTap,
          childSize: const Size(100, 100),
          maxScale: PhotoViewComputedScale.covered * 10.0,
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

Future<void> _tapThenDrag(WidgetTester tester, Offset at, Offset dragBy) async {
  final g1 = await tester.startGesture(at);
  await tester.pump(const Duration(milliseconds: 50));
  await g1.up();
  await tester.pump(const Duration(milliseconds: 80));
  final g2 = await tester.startGesture(at);
  for (var i = 1; i <= 10; i++) {
    await g2.moveTo(at + dragBy * (i / 10));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await g2.up();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('double tap then drag down zooms in (#425, #434)',
      (tester) async {
    final c = await _pump(tester);
    final s0 = c.scale!;
    await _tapThenDrag(tester, const Offset(200, 200), const Offset(0, 100));
    expect(c.scale!, greaterThan(s0 * 1.5));
  });

  testWidgets('double tap then drag up zooms out, clamped at minScale',
      (tester) async {
    final c = await _pump(tester);
    final s0 = c.scale!;
    await _tapThenDrag(tester, const Offset(200, 200), const Offset(0, -100));
    expect(c.scale!, lessThanOrEqualTo(s0));
  });

  testWidgets('a single drag still pans, not zooms', (tester) async {
    final c = await _pump(tester);
    c.updateMultiple(scale: 8.0);
    await tester.pump();
    final s0 = c.scale!;
    final g = await tester.startGesture(const Offset(200, 200));
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset(200, 200.0 + 10 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pump(const Duration(seconds: 1));
    expect(c.scale, s0);
    expect(c.position.dy, isNot(0));
  });

  testWidgets('disabled with enableDoubleTap: false', (tester) async {
    final c = await _pump(tester, enableDoubleTap: false);
    final s0 = c.scale!;
    await _tapThenDrag(tester, const Offset(200, 200), const Offset(0, 100));
    expect(c.scale, s0);
  });

  testWidgets('the point under the finger stays fixed while zooming',
      (tester) async {
    final c = await _pump(tester);
    c.updateMultiple(scale: 6.0, position: const Offset(60, 40));
    await tester.pump();
    const at = Offset(150, 250);
    final before = c.localToChild(at)!;
    await _tapThenDrag(tester, at, const Offset(0, 60));
    final after = c.localToChild(at)!;
    expect(c.scale!, greaterThan(6.0));
    expect((after - before).distance, lessThan(0.5));
  });
}
