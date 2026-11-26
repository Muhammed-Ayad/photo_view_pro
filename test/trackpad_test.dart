import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets('trackpad pinch zooms the viewer (#571)', (tester) async {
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
            childSize: const Size(200, 200),
            child: const SizedBox(width: 200, height: 200),
          ),
        ),
      ),
    ));
    await tester.pump();
    final s0 = c.scale!;
    final tp = TestPointer(2, PointerDeviceKind.trackpad);
    await tester.sendEventToBinding(tp.panZoomStart(const Offset(200, 200)));
    for (var i = 1; i <= 5; i++) {
      await tester.sendEventToBinding(
          tp.panZoomUpdate(const Offset(200, 200), scale: 1 + i * 0.2));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.sendEventToBinding(tp.panZoomEnd());
    await tester.pumpAndSettle();
    expect(c.scale!, greaterThan(s0));
  });
}
