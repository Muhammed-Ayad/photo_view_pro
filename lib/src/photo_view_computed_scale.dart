import 'dart:math' as math;
import 'dart:ui' show Size;

/// A class that work as a enum. It overloads the operator `*` saving the double as a multiplier.
///
/// ```
/// PhotoViewComputedScale.contained * 2
/// ```
///
class PhotoViewComputedScale {
  const PhotoViewComputedScale._internal(this._value, [this.multiplier = 1.0]);

  final String _value;

  /// Factor applied to the computed scale.
  final double multiplier;

  @override
  String toString() => 'Enum.$_value';

  /// Fits the whole content inside the viewer.
  static const contained = const PhotoViewComputedScale._internal('contained');

  /// Fills the viewer, cropping the content when needed.
  static const covered = const PhotoViewComputedScale._internal('covered');

  /// The scale at which the child's width exactly fills the viewport width
  /// (the height may overflow or leave bars). Useful for long vertical
  /// images, which should fill the screen width and scroll vertically.
  static const fitWidth = const PhotoViewComputedScale._internal('fitWidth');

  /// The scale at which the child's height exactly fills the viewport height.
  static const fitHeight = const PhotoViewComputedScale._internal('fitHeight');

  /// Like [contained], but never enlarges: a child smaller than the viewport
  /// stays at its natural size (scale 1.0), a larger one shrinks to fit.
  static const containedNoScaleUp =
      const PhotoViewComputedScale._internal('containedNoScaleUp');

  /// The child at its natural size (scale 1.0).
  static const original = const PhotoViewComputedScale._internal('original');

  /// The pixel scale for the given viewport and child sizes, including the
  /// multiplier. Handy for sliders or UI that needs the concrete number
  /// (see issues #550 and #533).
  double resolve(Size viewport, Size child) {
    final double base;
    switch (_value) {
      case 'contained':
        base = math.min(
            viewport.width / child.width, viewport.height / child.height);
        break;
      case 'containedNoScaleUp':
        base = math.min(
            1.0,
            math.min(
                viewport.width / child.width, viewport.height / child.height));
        break;
      case 'covered':
        base = math.max(
            viewport.width / child.width, viewport.height / child.height);
        break;
      case 'fitWidth':
        base = viewport.width / child.width;
        break;
      case 'fitHeight':
        base = viewport.height / child.height;
        break;
      default:
        base = 1.0;
    }
    return base * multiplier;
  }

  /// Returns this scale with its multiplier multiplied by [multiplier].
  PhotoViewComputedScale operator *(double multiplier) {
    return PhotoViewComputedScale._internal(
        _value, this.multiplier * multiplier);
  }

  /// Returns this scale with its multiplier divided by [divider].
  PhotoViewComputedScale operator /(double divider) {
    return PhotoViewComputedScale._internal(_value, multiplier / divider);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhotoViewComputedScale &&
          runtimeType == other.runtimeType &&
          _value == other._value &&
          multiplier == other.multiplier;

  @override
  int get hashCode => _value.hashCode ^ multiplier.hashCode;
}
