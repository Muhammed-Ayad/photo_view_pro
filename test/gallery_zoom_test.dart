import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets('a customChild page in a gallery can be pinch zoomed (#509)',
      (tester) async {
    final pc = PhotoViewController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoViewGallery.builder(
            itemCount: 2,
            builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
              controller: i == 0 ? pc : null,
              childSize: const Size(100, 100),
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    final s0 = pc.scale!;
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
    expect(pc.scale!, greaterThan(s0 * 1.5));
  });
}
