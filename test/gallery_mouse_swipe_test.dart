import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets('gallery pages can be swiped with a mouse (#346)',
      (tester) async {
    final controller = PageController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoViewGallery.builder(
            pageController: controller,
            itemCount: 3,
            builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
              childSize: const Size(100, 100),
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    final g = await tester.startGesture(const Offset(300, 200),
        kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset(300 - 25.0 * i, 200));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(controller.page, 1.0);
  });

  testWidgets('gallery pages can be swiped with touch (#541, #383)',
      (tester) async {
    final controller = PageController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoViewGallery.builder(
            pageController: controller,
            itemCount: 3,
            builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
              childSize: const Size(100, 100),
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    for (var n = 0; n < 2; n++) {
      final g = await tester.startGesture(const Offset(300, 200));
      for (var i = 1; i <= 10; i++) {
        await g.moveTo(Offset(300 - 25.0 * i, 200));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
    }
    expect(controller.page, 2.0);
  });

  testWidgets('mouse drag still pans a zoomed gallery page', (tester) async {
    final pc = PhotoViewController();
    final controller = PageController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoViewGallery.builder(
            pageController: controller,
            itemCount: 2,
            builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
              controller: i == 0 ? pc : null,
              childSize: const Size(100, 100),
              child: const ColoredBox(
                  color: Color(0xFF00FF00),
                  child: SizedBox(width: 100, height: 100)),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    pc.updateMultiple(scale: 8.0);
    await tester.pump();
    final g = await tester.startGesture(const Offset(300, 200),
        kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset(300 - 10.0 * i, 200));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(controller.page, 0.0);
    expect(pc.position.dx, lessThan(-50));
  });
}
