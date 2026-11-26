import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets('gallery keeps its page when the size changes (#313)',
      (tester) async {
    final controller = PageController(initialPage: 2);
    Widget app(Size size) => Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: PhotoViewGallery.builder(
                pageController: controller,
                itemCount: 5,
                builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
                  childSize: const Size(100, 100),
                  child: const SizedBox(width: 100, height: 100),
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(app(const Size(300, 500)));
    await tester.pump();
    expect(controller.page, 2.0);
    await tester.pumpWidget(app(const Size(500, 300)));
    await tester.pumpAndSettle();
    expect(controller.page, 2.0);
    expect(controller.position.pixels, 1000.0);
  });
}
