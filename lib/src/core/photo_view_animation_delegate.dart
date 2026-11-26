import 'package:flutter/widgets.dart';

/// Lets a controller ask the viewer to run animated scale and position changes.
abstract class PhotoViewAnimationDelegate {
  /// Animates the scale by [factor], around [focalPoint] when given.
  void animateScaleBy({required double factor, Offset? focalPoint});
}
