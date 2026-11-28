import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _wrap(Widget child, {double w = 300, double h = 300}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: w, height: h, child: child),
    ),
  );
}

void main() {
  testWidgets(
      'swapping scaleStateController re-subscribes scaleStateChangedCallback',
      (tester) async {
    final sc1 = PhotoViewScaleStateController();
    final sc2 = PhotoViewScaleStateController();
    final events = <PhotoViewScaleState>[];

    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        scaleStateController: sc1,
        scaleStateChangedCallback: events.add,
        childSize: const Size(100, 50),
        child: const SizedBox(width: 100, height: 50),
      ),
    ));
    await tester.pump();

    sc1.scaleState = PhotoViewScaleState.covering;
    await tester.pumpAndSettle();
    expect(events, [PhotoViewScaleState.covering]);

    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        scaleStateController: sc2,
        scaleStateChangedCallback: events.add,
        childSize: const Size(100, 50),
        child: const SizedBox(width: 100, height: 50),
      ),
    ));
    await tester.pump();

    events.clear();
    // Old controller should no longer notify this PhotoView's callback.
    sc1.scaleState = PhotoViewScaleState.initial;
    await tester.pump();
    expect(events, isEmpty);

    // New controller must trigger scaleStateChangedCallback.
    sc2.scaleState = PhotoViewScaleState.originalSize;
    await tester.pumpAndSettle();
    expect(events, [PhotoViewScaleState.originalSize]);

    sc1.dispose();
    sc2.dispose();
  });

  testWidgets('swapping null controllers to external ones does not throw',
      (tester) async {
    final c = PhotoViewController();
    final sc = PhotoViewScaleStateController();

    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        childSize: const Size(100, 100),
        child: const SizedBox(width: 100, height: 100),
      ),
    ));
    await tester.pump();

    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        controller: c,
        scaleStateController: sc,
        childSize: const Size(100, 100),
        child: const SizedBox(width: 100, height: 100),
      ),
    ));
    await tester.pump();
    expect(c.scale, 3.0);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
    sc.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'PhotoViewGallery with loop: true and itemCount: 0 does not throw',
      (tester) async {
    await tester.pumpWidget(_wrap(
      PhotoViewGallery.builder(
        loop: true,
        itemCount: 0,
        builder: (context, index) => PhotoViewGalleryPageOptions.customChild(
          childSize: const Size(100, 100),
          child: const SizedBox(width: 100, height: 100),
        ),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('PhotoViewGallery pageController swap and disposal works cleanly',
      (tester) async {
    final p1 = PageController(initialPage: 0);
    final p2 = PageController(initialPage: 1);
    final pages = <int>[];

    await tester.pumpWidget(_wrap(
      PhotoViewGallery.builder(
        pageController: p1,
        itemCount: 2,
        onPageChanged: pages.add,
        builder: (context, index) => PhotoViewGalleryPageOptions.customChild(
          childSize: const Size(100, 100),
          child: SizedBox(width: 100, height: 100, child: Text('P$index')),
        ),
      ),
    ));
    await tester.pump();

    await tester.pumpWidget(_wrap(
      PhotoViewGallery.builder(
        pageController: p2,
        itemCount: 2,
        onPageChanged: pages.add,
        builder: (context, index) => PhotoViewGalleryPageOptions.customChild(
          childSize: const Size(100, 100),
          child: SizedBox(width: 100, height: 100, child: Text('P$index')),
        ),
      ),
    ));
    await tester.pump();
    expect(p2.hasClients, isTrue);
    p2.jumpToPage(1);
    await tester.pumpAndSettle();
    expect(find.text('P1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    p1.dispose();
    p2.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'animatePositionBy respects non-centered basePosition when clamping',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        controller: c,
        basePosition: Alignment.centerLeft,
        initialScale: 2.0,
        childSize: const Size(200, 100),
        child: const SizedBox(width: 200, height: 100),
      ),
      w: 300,
      h: 300,
    ));
    await tester.pump();

    // At scale 2.0 with width 200 (computed 400 vs screen 300) and centerLeft,
    // valid x range is [-100, 0]. Moving right (+50) must clamp to 0, not +50.
    c.animatePositionBy(delta: const Offset(50, 0));
    await tester.pumpAndSettle();
    expect(c.position.dx, lessThanOrEqualTo(0.0));

    // Moving left (-150) should clamp at -100, not -50.
    c.animatePositionBy(delta: const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(c.position.dx, lessThan(-60.0));
    expect(c.position.dx, greaterThanOrEqualTo(-100.0));
  });

  testWidgets('repeated wheel zoom and pan events do not leak Tickers',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_wrap(
      PhotoView.customChild(
        controller: c,
        childSize: const Size(200, 200),
        child: const SizedBox(width: 200, height: 200),
      ),
    ));
    await tester.pump();

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(150, 150)));
    for (int i = 0; i < 3; i++) {
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Also trigger pan animations and then dispose widget.
    c.animatePositionBy(delta: const Offset(30, 0));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(const SizedBox());
    c.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'rotated portrait child in gallery pans horizontally before paging',
      (tester) async {
    final c = PhotoViewController(initialRotation: math.pi / 2);
    final pages = <int>[];

    await tester.pumpWidget(_wrap(
      PhotoViewGallery.builder(
        itemCount: 2,
        onPageChanged: pages.add,
        builder: (context, index) => PhotoViewGalleryPageOptions.customChild(
          controller: index == 0 ? c : null,
          initialScale: 1.0,
          childSize: const Size(100, 400),
          child: const SizedBox(width: 100, height: 400),
        ),
      ),
      w: 300,
      h: 300,
    ));
    await tester.pump();

    // Rotated 90 deg: width becomes 400 (> 300 viewport). Dragging horizontally
    // should pan the image rather than immediately flipping to page 1.
    await tester.drag(find.byType(PhotoViewGallery), const Offset(-60, 0));
    await tester.pumpAndSettle();
    expect(pages, isEmpty);
    expect(c.position.dx, lessThan(0));
  });

  group('PhotoViewAnimationEngine Controller Replacement Lifecycle', () {
    testWidgets(
        'Controller & scaleStateController replacement (internal <-> external) without errors',
        (tester) async {
      final extController1 = PhotoViewController();
      final extScaleState1 = PhotoViewScaleStateController();

      // 1. Mount with internal controllers (null)
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // 2. Replace with external controller and scaleStateController
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: extController1,
          scaleStateController: extScaleState1,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Trigger animations on newly attached external controller
      extController1.animateScaleBy(factor: 1.5);
      await tester.pumpAndSettle();
      expect(extController1.scale, greaterThan(1.0));

      extScaleState1.scaleState = PhotoViewScaleState.originalSize;
      await tester.pumpAndSettle();

      // 3. Replace back to internal controllers (null)
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Old external controller is now detached and can be safely disposed
      extController1.dispose();
      extScaleState1.dispose();

      // Internal controller should continue working without throwing disposed errors
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '1. Internal controller -> external controller replacement does not access disposed internal controller',
        (tester) async {
      final extController = PhotoViewController();

      // Mount with internal controller
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Replace with external controller; internal controller will be disposed in post-frame callback
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: extController,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Animate on external controller; should not touch the disposed internal controller
      extController.animatePositionBy(delta: const Offset(20, 20));
      await tester.pumpAndSettle();
      extController.animateScaleBy(factor: 1.2);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      extController.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '2. External controller -> another external controller replacement updates animation engine cleanly',
        (tester) async {
      final c1 = PhotoViewController();
      final c2 = PhotoViewController();

      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c1,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      c1.animateScaleBy(factor: 1.5);
      await tester.pumpAndSettle();

      // Swap to c2
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c2,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Dispose old controller c1
      c1.dispose();

      // New controller c2 should receive animations cleanly
      c2.animateScaleBy(factor: 2.0);
      await tester.pumpAndSettle();
      expect(c2.scale, greaterThan(1.0));

      c2.animatePositionBy(delta: const Offset(-30, 0));
      await tester.pumpAndSettle();
      expect(c2.position.dx, lessThan(0));

      await tester.pumpWidget(const SizedBox());
      c2.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '3. External controller -> internal controller replacement stops using external controller',
        (tester) async {
      final c1 = PhotoViewController();

      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c1,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Swap back to internal (controller: null)
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Caller disposes c1
      c1.dispose();

      // Subsequent gestures on the PhotoView should animate internal controller, not c1
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(150, 150)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '4. Controller replacement while animation is actively running stops in-flight animation safely',
        (tester) async {
      final c1 = PhotoViewController();
      final c2 = PhotoViewController();

      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c1,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Start an animation on c1
      c1.animateScaleBy(factor: 2.0);
      // Advance by 1 frame (16ms) so the ticker is active and in mid-flight
      await tester.pump(const Duration(milliseconds: 16));

      // Replace controller mid-animation
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c2,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      // Pump to trigger didUpdateWidget and postFrameCallback
      await tester.pump();

      // Dispose c1 immediately while the original animation would have still been running
      c1.dispose();

      // Let animations settle; ticking must not touch disposed c1
      await tester.pumpAndSettle();

      // Start animation on c2 to confirm c2 is healthy
      c2.animatePositionBy(delta: const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      c2.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '5. Triggering scale-state animations after replacement updates new controller',
        (tester) async {
      final c = PhotoViewController();
      final sc = PhotoViewScaleStateController();

      // Mount internal
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Replace with external
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c,
          scaleStateController: sc,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Trigger scale state change (which fires animateStateChange)
      sc.scaleState = PhotoViewScaleState.covering;
      await tester.pumpAndSettle();

      expect(c.scale, isNotNull);

      await tester.pumpWidget(const SizedBox());
      c.dispose();
      sc.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '6. Triggering position and scale animations (via animateScaleBy / animatePositionBy / wheel / fling) after replacement',
        (tester) async {
      final c = PhotoViewController();

      // Mount internal
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Replace with external
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // animateScaleBy
      c.animateScaleBy(factor: 1.5);
      await tester.pumpAndSettle();
      expect(c.scale, greaterThan(1.0));

      // animatePositionBy
      c.animatePositionBy(delta: const Offset(20, 20));
      await tester.pumpAndSettle();

      // Wheel zoom
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(150, 150)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -50)));
      await tester.pumpAndSettle();

      // Fling / drag
      await tester.fling(find.byType(PhotoView), const Offset(-50, -50), 800.0);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      c.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets('7. Disposing the widget after replacement leaves no leaks',
        (tester) async {
      final c = PhotoViewController();

      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // Unmount
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();

      c.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '8. Repeated controller replacements (internal -> c1 -> c2 -> internal -> c3) without error',
        (tester) async {
      final c1 = PhotoViewController();
      final c2 = PhotoViewController();
      final c3 = PhotoViewController();

      // 1. Internal
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();

      // 2. c1
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c1,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();
      c1.animateScaleBy(factor: 1.2);
      await tester.pumpAndSettle();

      // 3. c2
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c2,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();
      c1.dispose();
      c2.animatePositionBy(delta: const Offset(15, 0));
      await tester.pumpAndSettle();

      // 4. Internal
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();
      c2.dispose();

      // 5. c3
      await tester.pumpWidget(_wrap(
        PhotoView.customChild(
          controller: c3,
          childSize: const Size(200, 200),
          child: const SizedBox(width: 200, height: 200),
        ),
      ));
      await tester.pumpAndSettle();
      c3.animateScaleBy(factor: 1.3);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      c3.dispose();
      expect(tester.takeException(), isNull);
    });
  });
}
