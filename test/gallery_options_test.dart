import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

Widget _gallery({double gap = 0}) => Directionality(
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

Widget _verticalGallery({double gap = 0}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 300,
          child: PhotoViewGallery.builder(
            scrollDirection: Axis.vertical,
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

Future<double> _topOfPage0DuringDrag(WidgetTester tester, double gap) async {
  await tester.pumpWidget(_verticalGallery(gap: gap));
  await tester.pump();
  final gesture = await tester.startGesture(const Offset(150, 150));
  for (var i = 0; i < 5; i++) {
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump(const Duration(milliseconds: 16));
  }
  final top = tester.getTopLeft(find.text('page0')).dy;
  await gesture.up();
  await tester.pumpAndSettle();
  return top;
}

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
  loadingBuilderTests();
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

  testWidgets('vertical pageGap shifts pages apart while swiping along Y',
      (tester) async {
    final noGap = await _topOfPage0DuringDrag(tester, 0);
    final withGap = await _topOfPage0DuringDrag(tester, 60);
    expect((withGap - noGap).abs(), greaterThan(10),
        reason: 'noGap=$noGap withGap=$withGap');
  });

  testWidgets('vertical pageGap does not move the settled page',
      (tester) async {
    await tester.pumpWidget(_verticalGallery(gap: 60));
    await tester.pump();
    final top = tester.getTopLeft(find.text('page0')).dy;
    await tester.pumpWidget(_verticalGallery(gap: 0));
    await tester.pump();
    expect(tester.getTopLeft(find.text('page0')).dy, top);
  });

  testWidgets('gallery passes resetOnRelease and strictScale to pages',
      (tester) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          resetOnRelease: true,
          strictScale: true,
          pageOptions: [
            PhotoViewGalleryPageOptions.customChild(
              child: const Text('p0'),
              childSize: const Size(100, 100),
            ),
            PhotoViewGalleryPageOptions.customChild(
              child: const Text('p1'),
              childSize: const Size(100, 100),
              resetOnRelease: false,
              strictScale: false,
            ),
          ],
        ),
      ),
    ));
    await tester.pump();

    final pv0 = tester.widget<PhotoView>(find.byType(PhotoView));
    expect(pv0.resetOnRelease, isTrue);
    expect(pv0.strictScale, isTrue);
  });

  testWidgets('pageOptions override gallery resetOnRelease and strictScale',
      (tester) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          resetOnRelease: true,
          strictScale: true,
          pageOptions: [
            PhotoViewGalleryPageOptions.customChild(
              child: const Text('p0'),
              childSize: const Size(100, 100),
              resetOnRelease: false,
              strictScale: false,
            ),
          ],
        ),
      ),
    ));
    await tester.pump();

    final pv0 = tester.widget<PhotoView>(find.byType(PhotoView));
    expect(pv0.resetOnRelease, isFalse);
    expect(pv0.strictScale, isFalse);
  });

  testWidgets(
      'gallery behavioral: resetOnRelease on gallery causes pinch to animate back to initial scale',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          resetOnRelease: true,
          pageOptions: [
            PhotoViewGalleryPageOptions.customChild(
              controller: c,
              child: const Text('p0'),
              childSize: const Size(100, 100),
            ),
          ],
        ),
      ),
    ));
    await tester.pump();
    final s0 = c.scale!;

    const f = Offset(150, 150);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    for (var i = 1; i <= 8; i++) {
      await g1.moveTo(f - Offset(20.0 + 10 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 10 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();

    expect(c.scale!, closeTo(s0, 0.001));
    expect(c.position, Offset.zero);
  });

  testWidgets(
      'gallery behavioral: pageOption resetOnRelease false overrides gallery resetOnRelease true',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          resetOnRelease: true,
          pageOptions: [
            PhotoViewGalleryPageOptions.customChild(
              controller: c,
              resetOnRelease: false,
              child: const Text('p0'),
              childSize: const Size(100, 100),
            ),
          ],
        ),
      ),
    ));
    await tester.pump();
    final s0 = c.scale!;

    const f = Offset(150, 150);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    for (var i = 1; i <= 8; i++) {
      await g1.moveTo(f - Offset(20.0 + 10 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 10 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();

    expect(c.scale!, greaterThan(s0 * 1.5));
  });

  testWidgets(
      'gallery behavioral: strictScale on gallery limits pinch to maxScale',
      (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          strictScale: true,
          pageOptions: [
            PhotoViewGalleryPageOptions.customChild(
              controller: c,
              maxScale: 3.0,
              child: const Text('p0'),
              childSize: const Size(100, 100),
            ),
          ],
        ),
      ),
    ));
    await tester.pump();

    const f = Offset(150, 150);
    final g1 = await tester.startGesture(f - const Offset(20, 0));
    final g2 = await tester.startGesture(f + const Offset(20, 0));
    double maxSeen = 0;
    for (var i = 1; i <= 15; i++) {
      await g1.moveTo(f - Offset(20.0 + 12 * i, 0));
      await g2.moveTo(f + Offset(20.0 + 12 * i, 0));
      await tester.pump(const Duration(milliseconds: 16));
      if (c.scale! > maxSeen) {
        maxSeen = c.scale!;
      }
    }
    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();

    expect(maxSeen, lessThanOrEqualTo(3.0 + 1e-9));
  });
}

class _PendingCompleter extends ImageStreamCompleter {}

class _PendingProvider extends ImageProvider<Object> {
  final _PendingCompleter completer = _PendingCompleter();

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<Object>(this);

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) =>
      completer;
}

void loadingBuilderTests() {
  testWidgets(
      'gallery page option loadingBuilder overrides the gallery loadingBuilder '
      '(PR #568)', (tester) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          loadingBuilder: (_, __) => const Text('gallery loading'),
          pageOptions: [
            PhotoViewGalleryPageOptions(
              imageProvider: _PendingProvider(),
              loadingBuilder: (_, __) => const Text('page loading'),
            ),
          ],
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('page loading'), findsOneWidget);
    expect(find.text('gallery loading'), findsNothing);
  });

  testWidgets('gallery loadingBuilder is used when the page has none',
      (tester) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PhotoViewGallery(
          loadingBuilder: (_, __) => const Text('gallery loading'),
          pageOptions: [
            PhotoViewGalleryPageOptions(imageProvider: _PendingProvider()),
          ],
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('gallery loading'), findsOneWidget);
  });
}
