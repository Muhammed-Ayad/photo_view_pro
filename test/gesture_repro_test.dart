import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view/photo_view.dart';

/// 400x400 viewport placed at (50, 60) on a larger screen, child 200x100.
Widget _app({
  PhotoViewController? controller,
  PhotoViewImageTapUpCallback? onTapUp,
  bool enablePanAlways = false,
  bool enableDoubleTap = true,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        Positioned(
          left: 50,
          top: 60,
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: controller,
            childSize: const Size(200, 100),
            onTapUp: onTapUp,
            enablePanAlways: enablePanAlways,
            enableDoubleTap: enableDoubleTap,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets(
      'REPRO #82/#394/#538: double tap zooms toward the tapped point, '
      'not the center', (tester) async {
    final controller = PhotoViewController();
    await tester.pumpWidget(_app(controller: controller));
    await tester.pump();
    expect(controller.scale, 2.0); // contained: 200px child -> 400px

    // Tap 100px right of the viewport center (viewport origin is 50,60).
    final tap = const Offset(50 + 300, 60 + 200);
    await tester.tapAt(tap);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tap);
    await tester.pumpAndSettle();

    expect(controller.scale, 4.0); // covering
    // zoom 2x -> keep the point under the finger: position = rel * (1 - 2)
    expect(controller.position.dx, closeTo(-100, 0.5));
  });

  testWidgets(
      'REPRO pinch zoom keeps the focal point fixed when PhotoView is not '
      'at the screen origin', (tester) async {
    final controller = PhotoViewController();
    await tester
        .pumpWidget(_app(controller: controller, enablePanAlways: true));
    await tester.pump();

    const focalGlobal = Offset(50 + 300, 60 + 150);
    const focalLocal = Offset(300, 150);
    const center = Offset(200, 200);

    final g1 = await tester.startGesture(focalGlobal - const Offset(20, 0));
    final g2 = await tester.startGesture(focalGlobal + const Offset(20, 0));
    await tester.pump();
    Future<void> spread(int i) async {
      await g1.moveTo(focalGlobal - Offset(20.0 + 12 * i, 0));
      await g2.moveTo(focalGlobal + Offset(20.0 + 12 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }

    // The first spread steps start the gesture (touch slop); take the
    // reference once both fingers are symmetric around the focal point.
    await spread(1);
    await spread(2);
    final s0 = controller.scale!;
    final imgPoint0 = (focalLocal - center - controller.position) / s0;
    for (var i = 3; i <= 10; i++) {
      await spread(i);
    }
    // Measure while both fingers are still down (lifting one finger moves
    // the focal point by design).
    final s1 = controller.scale!;
    expect(s1, greaterThan(s0 * 1.2));
    final imgPoint1 = (focalLocal - center - controller.position) / s1;
    expect((imgPoint1 - imgPoint0).distance, lessThan(1.0),
        reason: 'point under the fingers moved by '
            '${(imgPoint1 - imgPoint0).distance}');
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
  });

  testWidgets('default: onTapUp is delayed by the double-tap window',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(onTapUp: (_, __, ___) => taps++));
    await tester.pump();
    await tester.tapAt(const Offset(250, 260));
    await tester.pump();
    expect(taps, 0, reason: 'baseline behaviour: waits for a possible 2nd tap');
    await tester.pump(const Duration(milliseconds: 400));
    expect(taps, 1);
  });

  testWidgets(
      'enableDoubleTap: false delivers onTapUp immediately and does not zoom',
      (tester) async {
    var taps = 0;
    final controller = PhotoViewController();
    await tester.pumpWidget(_app(
      controller: controller,
      onTapUp: (_, __, ___) => taps++,
      enableDoubleTap: false,
    ));
    await tester.pump();
    await tester.tapAt(const Offset(250, 260));
    await tester.pump();
    expect(taps, 1);
    await tester.tapAt(const Offset(250, 260));
    await tester.pumpAndSettle();
    expect(controller.scale, 2.0);
  });
}
