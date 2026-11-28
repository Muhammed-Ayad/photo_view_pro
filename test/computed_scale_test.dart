import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_pro/photo_view.dart';

Widget _app(PhotoViewController c, {dynamic initial, dynamic max}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          height: 400,
          child: PhotoView.customChild(
            controller: c,
            childSize: const Size(100, 400),
            initialScale: initial,
            maxScale: max,
            child: const SizedBox(width: 100, height: 400),
          ),
        ),
      ),
    );

void main() {
  const viewport = Size(400, 400);
  const tall = Size(100, 400);

  test('contained / covered / fitWidth / fitHeight / original resolve', () {
    expect(PhotoViewComputedScale.contained.resolve(viewport, tall), 1.0);
    expect(PhotoViewComputedScale.covered.resolve(viewport, tall), 4.0);
    expect(PhotoViewComputedScale.fitWidth.resolve(viewport, tall), 4.0);
    expect(PhotoViewComputedScale.fitHeight.resolve(viewport, tall), 1.0);
    expect(PhotoViewComputedScale.original.resolve(viewport, tall), 1.0);
    expect(
        (PhotoViewComputedScale.fitWidth * 0.5).resolve(viewport, tall), 2.0);
  });

  test('multiplier is part of equality (contained * 2 != contained)', () {
    expect(PhotoViewComputedScale.contained * 2,
        isNot(PhotoViewComputedScale.contained));
    expect(PhotoViewComputedScale.contained * 2,
        PhotoViewComputedScale.contained * 2);
  });

  test('chained operators preserve cumulative multiplier', () {
    final s1 = PhotoViewComputedScale.contained * 2 * 3;
    expect(s1.multiplier, 6.0);
    expect(s1.resolve(viewport, tall), 6.0);

    final s2 = (PhotoViewComputedScale.contained * 6) / 2;
    expect(s2.multiplier, 3.0);
    expect(s2.resolve(viewport, tall), 3.0);

    final s3 = (PhotoViewComputedScale.contained / 2) / 2;
    expect(s3.multiplier, 0.25);
    expect(s3.resolve(viewport, tall), 0.25);

    final s4 = (PhotoViewComputedScale.contained / 2) * 4;
    expect(s4.multiplier, 2.0);
    expect(s4.resolve(viewport, tall), 2.0);

    expect(s4, PhotoViewComputedScale.contained * 2);
    expect(s4.hashCode, (PhotoViewComputedScale.contained * 2).hashCode);
  });

  testWidgets('default initial scale is contained', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c));
    await tester.pump();
    expect(c.scale, 1.0);
  });

  testWidgets('initialScale: covered', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c, initial: PhotoViewComputedScale.covered));
    await tester.pump();
    expect(c.scale, 4.0);
  });

  testWidgets('initialScale: fitWidth', (tester) async {
    final c = PhotoViewController();
    await tester.pumpWidget(_app(c,
        initial: PhotoViewComputedScale.fitWidth,
        max: PhotoViewComputedScale.fitWidth * 3));
    await tester.pump();
    expect(c.scale, 4.0);
  });
}
