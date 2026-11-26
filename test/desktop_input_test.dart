import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _viewer(
  PhotoViewController c, {
  PhotoViewWheelAction? wheel,
  bool keyboard = true,
}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: c,
            childSize: const Size(200, 200),
            maxScale: 20.0,
            wheelAction: wheel,
            enableKeyboard: keyboard,
            child: const SizedBox(width: 200, height: 200),
          ),
        ),
      ),
    );

Future<void> _wheel(WidgetTester tester, Offset at, double dy) async {
  final mouse = TestPointer(1, PointerDeviceKind.mouse);
  await tester.sendEventToBinding(mouse.hover(at));
  await tester.sendEventToBinding(mouse.scroll(Offset(0, dy)));
  await tester.pumpAndSettle();
}

void main() {
  basePositionTests();
  testWidgets('wheel zooms in by default (issue #481)', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_viewer(c));
    await tester.pump();
    final s0 = c.scale!;
    await _wheel(tester, const Offset(300, 200), -100);
    expect(c.scale!, greaterThan(s0));
    await _wheel(tester, const Offset(300, 200), 100);
    await _wheel(tester, const Offset(300, 200), 100);
    expect(c.scale!, lessThan(s0 * 1.01));
  });

  testWidgets('wheel zoom keeps the point under the cursor fixed',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_viewer(c));
    await tester.pump();
    const cursor = Offset(300, 150);
    const center = Offset(200, 200);
    final s0 = c.scale!;
    final before = (cursor - center - c.position) / s0;
    for (var i = 0; i < 5; i++) {
      await _wheel(tester, cursor, -100);
    }
    final s1 = c.scale!;
    expect(s1, greaterThan(s0 * 1.2));
    final after = (cursor - center - c.position) / s1;
    expect((after - before).distance, lessThan(1.0));
  });

  testWidgets('wheelAction: pan -> plain wheel pans, ctrl+wheel zooms',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_viewer(c, wheel: PhotoViewWheelAction.pan));
    await tester.pump();
    final s0 = c.scale!;
    await _wheel(tester, const Offset(200, 200), -100);
    expect(c.scale, s0);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await _wheel(tester, const Offset(200, 200), -100);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(c.scale!, greaterThan(s0));
  });

  testWidgets('keyboard: + - 0 zoom and reset after the viewer is clicked',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_viewer(c));
    await tester.pump();
    final s0 = c.scale!;
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pumpAndSettle();
    final zoomed = c.scale!;
    expect(zoomed, greaterThan(s0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(c.position.dx, lessThan(0), reason: 'panned when zoomed');

    await tester.sendKeyEvent(LogicalKeyboardKey.minus);
    await tester.pumpAndSettle();
    expect(c.scale!, lessThan(zoomed));

    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    await tester.pumpAndSettle();
    expect(c.scale, s0);
  });

  testWidgets('keyboard disabled: keys do nothing', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_viewer(c, keyboard: false));
    await tester.pump();
    final s0 = c.scale!;
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pumpAndSettle();
    expect(c.scale, s0);
  });

  testWidgets('gallery: arrow keys change page, wrap with loop',
      (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery.builder(
          itemCount: 3,
          loop: true,
          onPageChanged: pages.add,
          builder: (context, i) => PhotoViewGalleryPageOptions.customChild(
            childSize: const Size(100, 100),
            child: Text('page$i'),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(pages, [1, 0, 2]);
  });
}

void basePositionTests() {
  for (final base in [Alignment.topLeft, Alignment.bottomRight]) {
    testWidgets('wheel zoom keeps the cursor point fixed, basePosition $base',
        (tester) async {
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
              basePosition: base,
              maxScale: 20.0,
              enablePanAlways: true,
              child: const SizedBox(width: 200, height: 200),
            ),
          ),
        ),
      ));
      await tester.pump();
      const cursor = Offset(150, 150);
      final before = c.localToChild(cursor)!;
      for (var i = 0; i < 4; i++) {
        await _wheel(tester, cursor, -100);
      }
      final after = c.localToChild(cursor)!;
      expect((after - before).distance, lessThan(1.0),
          reason: 'point moved from $before to $after');
    });
  }
}
