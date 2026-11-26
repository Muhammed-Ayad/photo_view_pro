import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets('double tap cycle returns to the start inside a scope (#395)',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoViewGestureDetectorScope(
            axis: Axis.vertical,
            child: PhotoView.customChild(
              controller: c,
              childSize: const Size(200, 100),
              initialScale: PhotoViewComputedScale.contained,
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              child: const ColoredBox(
                  color: Color(0xFF00FF00),
                  child: SizedBox(width: 200, height: 100)),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    final s0 = c.scale!;
    final seen = <double>[];
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(const Offset(200, 200));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(200, 200));
      await tester.pumpAndSettle();
      seen.add(c.scale!);
    }
    // ignore: avoid_print
    print('scales $s0 -> $seen');
    expect(seen.any((s) => (s - s0).abs() < 0.001), isTrue);
    expect(seen.any((s) => s > s0 + 0.1), isTrue);
  });
}
