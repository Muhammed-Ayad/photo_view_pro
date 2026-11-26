import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _gallery({double gap = 0, LoadingBuilder? loading}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 300,
          child: PhotoViewGallery.builder(
            itemCount: 3,
            pageGap: gap,
            builder: (context, i) => PhotoViewGalleryPageOptions.customChild(
              childSize: const Size(100, 100),
              child: Text('page$i'),
            ),
          ),
        ),
      ),
    );

Future<double> _leftOfPage0DuringDrag(WidgetTester tester, double gap) async {
  await tester.pumpWidget(_gallery(gap: gap));
  await tester.pump();
  final gesture = await tester.startGesture(const Offset(150, 150));
  for (var i = 0; i < 5; i++) {
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  final left = tester.getTopLeft(find.text('page0')).dx;
  await gesture.up();
  await tester.pumpAndSettle();
  return left;
}

void main() {
  testWidgets('pageGap (PR #574) shifts pages apart while swiping',
      (tester) async {
    final noGap = await _leftOfPage0DuringDrag(tester, 0);
    final withGap = await _leftOfPage0DuringDrag(tester, 60);
    expect((withGap - noGap).abs(), greaterThan(10),
        reason: 'noGap=$noGap withGap=$withGap');
  });

  testWidgets('pageGap does not move the settled page', (tester) async {
    await tester.pumpWidget(_gallery(gap: 60));
    await tester.pump();
    final left = tester.getTopLeft(find.text('page0')).dx;
    await tester.pumpWidget(_gallery(gap: 0));
    await tester.pump();
    expect(tester.getTopLeft(find.text('page0')).dx, left);
  });
}
