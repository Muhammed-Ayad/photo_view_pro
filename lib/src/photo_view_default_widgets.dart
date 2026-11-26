import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Default error placeholder: a grey "broken image" glyph on [decoration].
///
/// Drawn with a [CustomPainter] so the package needs neither Material icons
/// nor the Material library.
class PhotoViewDefaultError extends StatelessWidget {
  const PhotoViewDefaultError({Key? key, required this.decoration})
      : super(key: key);

  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: decoration,
      child: const Center(
        child: SizedBox(
          width: 40.0,
          height: 40.0,
          child: CustomPaint(painter: _BrokenImagePainter()),
        ),
      ),
    );
  }
}

class _BrokenImagePainter extends CustomPainter {
  const _BrokenImagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBDBDBD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 14
      ..strokeJoin = StrokeJoin.round;
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.15, size.width * 0.84,
          size.height * 0.7),
      Radius.circular(size.width * 0.08),
    );
    canvas.drawRRect(frame, paint);
    final mountain = Path()
      ..moveTo(size.width * 0.14, size.height * 0.78)
      ..lineTo(size.width * 0.4, size.height * 0.45)
      ..lineTo(size.width * 0.58, size.height * 0.65)
      ..lineTo(size.width * 0.7, size.height * 0.52)
      ..lineTo(size.width * 0.86, size.height * 0.78);
    canvas.drawPath(mountain, paint);
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.32),
      size.width * 0.06,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Default loading indicator: a small circular spinner, determinate when the
/// image reports its total size.
class PhotoViewDefaultLoading extends StatefulWidget {
  const PhotoViewDefaultLoading({Key? key, this.event}) : super(key: key);

  final ImageChunkEvent? event;

  @override
  State<PhotoViewDefaultLoading> createState() =>
      _PhotoViewDefaultLoadingState();
}

class _PhotoViewDefaultLoadingState extends State<PhotoViewDefaultLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? get _value {
    final expectedBytes = widget.event?.expectedTotalBytes;
    final loadedBytes = widget.event?.cumulativeBytesLoaded;
    if (loadedBytes == null || expectedBytes == null || expectedBytes == 0) {
      return null;
    }
    return (loadedBytes / expectedBytes).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 20.0,
        height: 20.0,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _SpinnerPainter(value: _value, turn: _controller.value),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.value, required this.turn});

  final double? value;
  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    final rect = Offset.zero & size;
    if (value != null) {
      canvas.drawArc(
          rect.deflate(2), -math.pi / 2, 2 * math.pi * value!, false, paint);
    } else {
      canvas.drawArc(
          rect.deflate(2), 2 * math.pi * turn, math.pi * 1.2, false, paint);
    }
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.value != value || old.turn != turn;
}
