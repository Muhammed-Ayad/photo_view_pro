import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

Widget _gallery({required bool loop, required List<int> pages}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: SizedBox(
      width: 300,
      height: 300,
      child: PhotoViewGallery.builder(
        itemCount: 3,
        loop: loop,
        onPageChanged: pages.add,
        builder: (context, i) => PhotoViewGalleryPageOptions.customChild(
          childSize: const Size(100, 100),
          child: Text('page$i'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loop: swiping forward past the last item wraps to the first',
      (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(_gallery(loop: true, pages: pages));
    await tester.pump();
    expect(find.text('page0'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.fling(
          find.byType(PhotoViewGallery), const Offset(-250, 0), 1500);
      await tester.pumpAndSettle();
    }
    expect(pages, [1, 2, 0]);
    expect(find.text('page0'), findsOneWidget);
  });

  testWidgets('loop: swiping backwards from the first item shows the last',
      (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(_gallery(loop: true, pages: pages));
    await tester.pump();
    await tester.fling(
        find.byType(PhotoViewGallery), const Offset(250, 0), 1500);
    await tester.pumpAndSettle();
    expect(pages, [2]);
    expect(find.text('page2'), findsOneWidget);
  });

  testWidgets('no loop (default): cannot go back from the first item',
      (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(_gallery(loop: false, pages: pages));
    await tester.pump();
    await tester.fling(
        find.byType(PhotoViewGallery), const Offset(250, 0), 1500);
    await tester.pumpAndSettle();
    expect(pages, isEmpty);
    expect(find.text('page0'), findsOneWidget);
  });
}
