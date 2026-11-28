import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:photo_view_pro/src/utils/photo_view_utils.dart';

/// Tracks raw pointer events to support "double-tap and drag" zooming (#425, #434)
/// without participating in the gesture arena.
class PhotoViewDoubleTapDragTracker {
  PhotoViewDoubleTapDragTracker({
    required this.isEnabled,
    required this.readScale,
    required this.readPosition,
    required this.readBoundaries,
    required this.readBasePosition,
    required this.onDragActivated,
    required this.onScaleUpdate,
  });

  static const Duration _kWindow = Duration(milliseconds: 300);
  static const double _kTapSlop = 40.0;
  static const double _kDragSlop = 8.0;
  static const double _kPixelsPerEFold = 120.0;

  final ValueGetter<bool> isEnabled;
  final ValueGetter<double> readScale;
  final ValueGetter<Offset> readPosition;
  final ValueGetter<ScaleBoundaries> readBoundaries;
  final ValueGetter<Alignment> readBasePosition;
  final VoidCallback onDragActivated;
  final void Function(double scale, Offset position) onScaleUpdate;

  Duration? _lastTapUpTime;
  Offset? _lastTapUpPos;
  Duration? _downTime;
  Offset? _downPos;
  bool _moved = false;
  bool _candidate = false;
  bool _active = false;
  bool _suppressFling = false;
  double _scaleBefore = 1.0;
  Offset _positionBefore = Offset.zero;
  int _pointers = 0;

  /// Whether a double-tap-drag zoom gesture is currently active.
  bool get isActive => _active;

  /// Whether fling should be suppressed because a double-tap-drag just ended.
  bool get suppressFling => _suppressFling;

  void handlePointerDown(PointerDownEvent event) {
    _pointers++;
    _suppressFling = false;
    if (_pointers > 1) {
      _candidate = false;
      _active = false;
      _lastTapUpTime = null;
      return;
    }
    _downTime = event.timeStamp;
    _downPos = event.localPosition;
    _moved = false;
    final lastTime = _lastTapUpTime;
    final lastPos = _lastTapUpPos;
    _candidate = isEnabled() &&
        lastTime != null &&
        lastPos != null &&
        event.timeStamp - lastTime <= _kWindow &&
        (event.localPosition - lastPos).distance <= _kTapSlop;
    _active = false;
    if (_candidate) {
      _scaleBefore = readScale();
      _positionBefore = readPosition();
    }
  }

  void handlePointerMove(PointerMoveEvent event) {
    final down = _downPos;
    if (_pointers != 1 || down == null) {
      return;
    }
    if ((event.localPosition - down).distance > _kTapSlop / 2) {
      _moved = true;
    }
    if (!_candidate) {
      return;
    }
    final double dy = event.localPosition.dy - down.dy;
    if (!_active) {
      if (dy.abs() < _kDragSlop) {
        return;
      }
      _active = true;
      _suppressFling = true;
      onDragActivated();
    }
    final bounds = readBoundaries();
    final double newScale = (_scaleBefore * math.exp(dy / _kPixelsPerEFold))
        .clamp(bounds.minScale, bounds.maxScale);
    final double ratio = newScale / _scaleBefore;
    final Offset origin = readBasePosition().alongSize(bounds.outerSize);
    // Keep the point under the finger fixed.
    final Offset newPosition =
        down - origin - (down - origin - _positionBefore) * ratio;
    onScaleUpdate(newScale, newPosition);
  }

  void handlePointerUp(PointerUpEvent event) {
    _pointers = math.max(0, _pointers - 1);
    if (_pointers != 0) {
      return;
    }
    if (_active) {
      _active = false;
      _candidate = false;
      _lastTapUpTime = null;
      return;
    }
    final downTime = _downTime;
    if (!_moved &&
        !_candidate &&
        downTime != null &&
        event.timeStamp - downTime <= _kWindow) {
      _lastTapUpTime = event.timeStamp;
      _lastTapUpPos = event.localPosition;
    } else {
      _lastTapUpTime = null;
    }
    _candidate = false;
  }

  void handlePointerCancel(PointerCancelEvent event) {
    _pointers = math.max(0, _pointers - 1);
    _active = false;
    _candidate = false;
    _lastTapUpTime = null;
  }
}
