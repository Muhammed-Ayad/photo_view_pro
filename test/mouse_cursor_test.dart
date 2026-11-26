import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

void main() {
  testWidgets(
      'cursor (PR #571): basic outside the image, grab over it, grabbing while pressed',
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
            childSize: const Size(200, 100),
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      ),
    ));
    await tester.pump();
    final g =
        await tester.createGesture(pointer: 7, kind: PointerDeviceKind.mouse);
    await g.addPointer(location: const Offset(1, 1));
    MouseCursor cur() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    await tester.pump();
    expect(cur(), SystemMouseCursors.basic);
    await g.moveTo(const Offset(200, 200));
    await tester.pump();
    expect(cur(), SystemMouseCursors.grab);
    await g.down(const Offset(200, 200));
    await tester.pump();
    expect(cur(), SystemMouseCursors.grabbing);
    await g.up();
    c.scale = 4.0;
    await tester.pump();
    await g.moveTo(const Offset(210, 200));
    await tester.pump();
    expect(cur(), SystemMouseCursors.grab);
    await g.down(const Offset(210, 200));
    await g.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(cur(), SystemMouseCursors.grabbing);
    await g.up();
    await tester.pump(const Duration(seconds: 1));
  });
}
