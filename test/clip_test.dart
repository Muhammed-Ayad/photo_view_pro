import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _app(Clip? clip) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 300,
          child: clip == null
              ? PhotoView.customChild(
                  childSize: const Size(100, 100),
                  child: const SizedBox(width: 100, height: 100))
              : PhotoView.customChild(
                  clipBehavior: clip,
                  childSize: const Size(100, 100),
                  child: const SizedBox(width: 100, height: 100)),
        ),
      ),
    );

Iterable<RenderClipRect> _clips(WidgetTester tester) =>
    tester.renderObjectList<RenderClipRect>(find.descendant(
        of: find.byType(PhotoView), matching: find.byType(ClipRect)));

void main() {
  testWidgets('zoomed content is clipped to the viewer by default (#403)',
      (tester) async {
    await tester.pumpWidget(_app(null));
    await tester.pump();
    expect(
        _clips(tester).where((r) => r.clipBehavior != Clip.none), isNotEmpty);
  });

  testWidgets('clipBehavior: Clip.none turns clipping off', (tester) async {
    await tester.pumpWidget(_app(Clip.none));
    await tester.pump();
    expect(_clips(tester).where((r) => r.clipBehavior != Clip.none), isEmpty);
  });
}
