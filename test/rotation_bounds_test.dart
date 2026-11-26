import 'dart:math' as math;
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
          childSize: const Size(100, 200),
          enableRotation: true,
          child: const SizedBox(width: 100, height: 200),
        ),
      ),
    ),
  ));
  await tester.pump();
  return c;
}

void main() {
  testWidgets('rotated portrait child can be panned to its corners (#519)',
      (tester) async {
    final c = await _pump(tester);
    c.updateMultiple(scale: 3.0, rotation: math.pi / 2);
    await tester.pump();
    // Rotated 90deg the child is 600 wide on screen, so +-100 is reachable.
    c.position = const Offset(100, 0);
    await tester.pump();
    expect(c.position.dx, closeTo(100, 0.01));
    c.position = const Offset(500, 0);
    await tester.pump();
    expect(c.position.dx, closeTo(100, 0.01));
  });

  testWidgets('unrotated bounds are unchanged', (tester) async {
    final c = await _pump(tester);
    c.updateMultiple(scale: 3.0, rotation: 0);
    await tester.pump();
    c.position = const Offset(500, 0);
    await tester.pump();
    expect(c.position.dx, 0); // 300 wide < 400 viewport
  });
}
