import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _wrap(Widget w) => Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 400, child: w)));

void main() {
  testWidgets('enablePanAlways lets position leave the bounds (#68)',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_wrap(PhotoView.customChild(
        controller: c,
        enablePanAlways: true,
        childSize: const Size(100, 100),
        child: const SizedBox(width: 100, height: 100))));
    await tester.pump();
    c.position = const Offset(300, 300);
    await tester.pump();
    expect(c.position, const Offset(300, 300));
  });

  testWidgets('default clamps position (#68 baseline)', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_wrap(PhotoView.customChild(
        controller: c,
        childSize: const Size(100, 100),
        child: const SizedBox(width: 100, height: 100))));
    await tester.pump();
    c.position = const Offset(300, 300);
    await tester.pump();
    expect(c.position, Offset.zero);
  });

  testWidgets('taps reach a button inside customChild (#88)', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(PhotoView.customChild(
        childSize: const Size(100, 100),
        child: GestureDetector(
            onTap: () => taps++,
            child: const ColoredBox(
                color: Color(0xFF00FF00),
                child: SizedBox(width: 100, height: 100))))));
    await tester.pump();
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1);
  });
}
