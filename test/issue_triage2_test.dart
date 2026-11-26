import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _single(PhotoViewController c, {bool rotation = false}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned(
          left: 0,
          top: 0,
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: c,
            childSize: const Size(200, 200),
            enableRotation: rotation,
            maxScale: 20.0,
            child: const SizedBox(width: 200, height: 200),
          ),
        ),
      ]),
    );

Future<void> _twistAndSpread(WidgetTester tester) async {
  const f = Offset(200, 200);
  final g1 = await tester.startGesture(f - const Offset(30, 0));
  final g2 = await tester.startGesture(f + const Offset(30, 0));
  for (var i = 1; i <= 10; i++) {
    final a = i * 0.08;
    final r = 30.0 + 6 * i;
    final d = Offset(math.cos(a), math.sin(a)) * r;
    await g1.moveTo(f - d);
    await g2.moveTo(f + d);
    await tester.pump(const Duration(milliseconds: 16));
  }
  await g1.up();
  await g2.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('#510: with enableRotation false a twisting pinch never rotates',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_single(c));
    await tester.pump();
    await _twistAndSpread(tester);
    expect(c.rotation, 0.0);
    expect(c.scale!, greaterThan(2.0));
  });

  testWidgets('enableRotation true: a twisting pinch rotates', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_single(c, rotation: true));
    await tester.pump();
    await _twistAndSpread(tester);
    print('rotation after twist: ${c.rotation}');
    expect(c.rotation, isNot(0.0));
  });

  testWidgets('#485: double tap resets rotation (documented behavior)',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_single(c, rotation: true));
    await tester.pump();
    await _twistAndSpread(tester);
    expect(c.rotation, isNot(0.0));
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(200, 200));
    await tester.pumpAndSettle();
    print('rotation after double tap: ${c.rotation}');
    expect(c.rotation, 0.0);
  });

  testWidgets(
      '#216: in a gallery a zoomed page pans its image before changing page',
      (tester) async {
    final c = PhotoViewController();
    final pages = <int>[];
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned(
          left: 0,
          top: 0,
          width: 400,
          height: 400,
          child: PhotoViewGallery.builder(
            itemCount: 2,
            onPageChanged: pages.add,
            builder: (context, i) => PhotoViewGalleryPageOptions.customChild(
              controller: i == 0 ? c : null,
              childSize: const Size(200, 200),
              initialScale: PhotoViewComputedScale.contained * 3,
              child: const SizedBox(width: 200, height: 200),
            ),
          ),
        ),
      ]),
    ));
    await tester.pump();
    final s = c.scale!;
    expect(s, 6.0);
    final g = await tester.startGesture(const Offset(200, 200));
    for (var i = 0; i < 5; i++) {
      await g.moveBy(const Offset(-20, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
    print('position after drag: ${c.position} pages: $pages');
    expect(c.position.dx, lessThan(0));
    expect(pages, isEmpty);
  });
}
