import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets(
      'wide image with basePosition centerLeft pans before paging (#279)',
      (tester) async {
    final controller = PageController();
    final pc = PhotoViewController();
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
              basePosition: Alignment.centerLeft,
              initialScale: PhotoViewComputedScale.covered,
              childSize: const Size(1200, 400),
              child: const ColoredBox(
                  color: Color(0xFF00FF00),
                  child: SizedBox(width: 1200, height: 400)),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    final p0 = pc.position;
    final g = await tester.startGesture(const Offset(300, 200));
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset(300 - 20.0 * i, 200));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(controller.page, 0.0, reason: 'should pan the image, not page');
    expect(pc.position.dx, lessThan(p0.dx - 100));

    // At the far edge, the same drag moves on to the next page.
    pc.position = const Offset(-800, 0);
    await tester.pump();
    final g2 = await tester.startGesture(const Offset(300, 200));
    for (var i = 1; i <= 10; i++) {
      await g2.moveTo(Offset(300 - 25.0 * i, 200));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g2.up();
    await tester.pumpAndSettle();
    expect(controller.page, 1.0);
  });
}
