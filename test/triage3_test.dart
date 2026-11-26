import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _wrap(Widget w) => Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 400, child: w)));

void main() {
  testWidgets('pumpAndSettle completes with a gallery in the tree (#569)',
      (tester) async {
    await tester.pumpWidget(_wrap(PhotoViewGallery.builder(
      itemCount: 2,
      builder: (c, i) => PhotoViewGalleryPageOptions.customChild(
        childSize: const Size(100, 100),
        child: const SizedBox(width: 100, height: 100),
      ),
    )));
    await tester.pumpAndSettle(const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));
  });

  testWidgets('customChild updates when the child changes (#410)',
      (tester) async {
    Widget build(Color c) => _wrap(PhotoView.customChild(
        childSize: const Size(100, 100),
        child: ColoredBox(key: ValueKey(c), color: c)));
    await tester.pumpWidget(build(const Color(0xFFFF0000)));
    expect(tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        const Color(0xFFFF0000));
    await tester.pumpWidget(build(const Color(0xFF00FF00)));
    await tester.pump();
    expect(tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        const Color(0xFF00FF00));
  });

  testWidgets('onScaleStateChanged fires after pinch (#477 smoke)',
      (tester) async {
    final states = <PhotoViewScaleState>[];
    await tester.pumpWidget(_wrap(PhotoView.customChild(
        childSize: const Size(100, 100),
        scaleStateChangedCallback: states.add,
        child: const SizedBox(width: 100, height: 100))));
    await tester.pump();
    const f = Offset(200, 200);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    for (var i = 1; i <= 6; i++) {
      await g1.moveTo(f - Offset(20.0 + 10 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 10 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
    expect(states, contains(PhotoViewScaleState.zoomedIn));
  });
}
