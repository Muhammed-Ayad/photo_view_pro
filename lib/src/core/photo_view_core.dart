import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:photo_view_pro/photo_view.dart'
    show
        PhotoViewScaleState,
        PhotoViewHeroAttributes,
        PhotoViewImageTapDownCallback,
        PhotoViewImageTapUpCallback,
        PhotoViewImageScaleEndCallback,
        PhotoViewImageScaleStartCallback,
        PhotoViewImageScaleUpdateCallback,
        PhotoViewImageLongPressCallback,
        ScaleStateCycle;
import 'package:photo_view_pro/src/controller/photo_view_controller_base.dart';
import 'package:photo_view_pro/src/controller/photo_view_controller_delegate.dart';
import 'package:photo_view_pro/src/controller/photo_view_scalestate_controller.dart';
import 'package:photo_view_pro/src/core/photo_view_animation_engine.dart';
import 'package:photo_view_pro/src/core/photo_view_double_tap_drag.dart';
import 'package:photo_view_pro/src/core/photo_view_gesture_detector.dart';
import 'package:photo_view_pro/src/core/photo_view_hit_corners.dart';
import 'package:photo_view_pro/src/core/photo_view_mouse_region.dart';
import 'package:photo_view_pro/src/core/photo_view_scroll_handler.dart';
import 'package:photo_view_pro/src/photo_view_wheel_action.dart';
import 'package:photo_view_pro/src/utils/photo_view_utils.dart';

const _defaultDecoration = const BoxDecoration(
  color: const Color.fromRGBO(0, 0, 0, 1.0),
);

/// Internal widget in which controls all animations lifecycle, core responses
/// to user gestures, updates to  the controller state and mounts the entire PhotoView Layout
class PhotoViewCore extends StatefulWidget {
  const PhotoViewCore({
    Key? key,
    required this.imageProvider,
    required this.backgroundDecoration,
    required this.semanticLabel,
    required this.gaplessPlayback,
    required this.heroAttributes,
    required this.enableRotation,
    required this.onTapUp,
    required this.onTapDown,
    required this.onScaleEnd,
    required this.onScaleStart,
    required this.onScaleUpdate,
    required this.onLongPress,
    required this.gestureDetectorBehavior,
    required this.controller,
    required this.scaleBoundaries,
    required this.scaleStateCycle,
    required this.scaleStateController,
    required this.basePosition,
    required this.tightMode,
    required this.filterQuality,
    required this.disableGestures,
    required this.enablePanAlways,
    required this.enableDoubleTap,
    required this.resetOnRelease,
    required this.wheelAction,
    required this.enableKeyboard,
    required this.strictScale,
  })  : customChild = null,
        super(key: key);

  const PhotoViewCore.customChild({
    Key? key,
    required this.customChild,
    required this.backgroundDecoration,
    this.heroAttributes,
    required this.enableRotation,
    this.onTapUp,
    this.onTapDown,
    this.onScaleEnd,
    this.onScaleStart,
    this.onScaleUpdate,
    this.onLongPress,
    this.gestureDetectorBehavior,
    required this.controller,
    required this.scaleBoundaries,
    required this.scaleStateCycle,
    required this.scaleStateController,
    required this.basePosition,
    required this.tightMode,
    required this.filterQuality,
    required this.disableGestures,
    required this.enablePanAlways,
    required this.enableDoubleTap,
    required this.resetOnRelease,
    required this.wheelAction,
    required this.enableKeyboard,
    required this.strictScale,
  })  : imageProvider = null,
        semanticLabel = null,
        gaplessPlayback = false,
        super(key: key);

  final Decoration? backgroundDecoration;
  final ImageProvider? imageProvider;
  final String? semanticLabel;
  final bool? gaplessPlayback;
  final PhotoViewHeroAttributes? heroAttributes;
  final bool enableRotation;
  final Widget? customChild;

  final PhotoViewControllerBase controller;
  final PhotoViewScaleStateController scaleStateController;
  final ScaleBoundaries scaleBoundaries;
  final ScaleStateCycle scaleStateCycle;
  final Alignment basePosition;

  final PhotoViewImageTapUpCallback? onTapUp;
  final PhotoViewImageTapDownCallback? onTapDown;
  final PhotoViewImageScaleEndCallback? onScaleEnd;
  final PhotoViewImageScaleStartCallback? onScaleStart;
  final PhotoViewImageScaleUpdateCallback? onScaleUpdate;
  final PhotoViewImageLongPressCallback? onLongPress;

  final HitTestBehavior? gestureDetectorBehavior;
  final bool tightMode;
  final bool disableGestures;
  final bool enablePanAlways;
  final bool enableDoubleTap;
  final bool resetOnRelease;
  final PhotoViewWheelAction wheelAction;
  final bool enableKeyboard;
  final bool strictScale;

  final FilterQuality filterQuality;

  @override
  State<StatefulWidget> createState() {
    return PhotoViewCoreState();
  }

  bool get hasCustomChild => customChild != null;
}

class PhotoViewCoreState extends State<PhotoViewCore>
    with
        TickerProviderStateMixin,
        PhotoViewControllerDelegate,
        HitCornersDetector
    implements PhotoViewAnimationDelegate {
  late final PhotoViewAnimationEngine _animationEngine;
  PhotoViewControllerBase? _attachedController;

  // -- Scaling Calculation Helper State --
  Offset? _normalizedPosition;
  double? _scaleBefore;
  double? _rotationBefore;

  PhotoViewHeroAttributes? get heroAttributes => widget.heroAttributes;

  late ScaleBoundaries cachedScaleBoundaries = widget.scaleBoundaries;

  @override
  void animateScaleBy({required double factor, Offset? focalPoint}) {
    _animationEngine.animateScaleBy(factor: factor, focalPoint: focalPoint);
  }

  @override
  Offset localToChild(Offset localPosition) {
    final Size viewport = widget.scaleBoundaries.outerSize;
    final Size child = widget.scaleBoundaries.childSize;
    final Offset origin = widget.basePosition.alongSize(viewport);
    final Offset childOrigin = widget.basePosition.alongSize(child);
    return (localPosition - origin - controller.position) / scale + childOrigin;
  }

  @override
  void animatePositionBy({required Offset delta}) {
    _animationEngine.animatePositionBy(delta: delta);
  }

  late final PhotoViewDoubleTapDragTracker _dtdTracker =
      PhotoViewDoubleTapDragTracker(
    isEnabled: () => widget.enableDoubleTap,
    readScale: () => scale,
    readPosition: () => controller.position,
    readBoundaries: () => widget.scaleBoundaries,
    readBasePosition: () => widget.basePosition,
    onDragActivated: () => _animationEngine.stop(),
    onScaleUpdate: (newScale, newPosition) {
      updateScaleStateFromNewScale(newScale);
      updateMultiple(
        scale: newScale,
        position: widget.enablePanAlways
            ? newPosition
            : clampPosition(position: newPosition, scale: newScale),
      );
    },
  );

  void onScaleStart(ScaleStartDetails details) {
    widget.onScaleStart?.call(context, details, controller.value);
    _animationEngine.stop(); // Stop any running animations when user touches

    _rotationBefore = controller.rotation;
    _scaleBefore = scale;

    // Determine the pivot point (transform origin) based on the widget's base position.
    final Offset transformOrigin =
        widget.basePosition.alongSize(widget.scaleBoundaries.outerSize);

    // Store the vector from the image's current position to the focal point.
    // This allows us to maintain the focal point relative to the image content during scaling.
    _normalizedPosition =
        details.localFocalPoint - transformOrigin - controller.position;
  }

  void onScaleUpdate(ScaleUpdateDetails details) {
    if (_dtdTracker.isActive) {
      return;
    }
    final double newScale = _scaleBefore! * details.scale;

    final Offset transformOrigin =
        widget.basePosition.alongSize(widget.scaleBoundaries.outerSize);

    // Apply the current scale delta to the relative focal vector.
    final Offset delta = _normalizedPosition! * details.scale;

    // Calculate the new position so that the focal point remains fixed relative to the image.
    final Offset newPosition =
        details.localFocalPoint - transformOrigin - delta;

    if (widget.strictScale &&
        (newScale > widget.scaleBoundaries.maxScale ||
            newScale < widget.scaleBoundaries.minScale)) {
      return;
    }

    updateScaleStateFromNewScale(newScale);

    updateMultiple(
      scale: newScale,
      position: widget.enablePanAlways
          ? newPosition
          : clampPosition(position: newPosition),
      rotation:
          widget.enableRotation ? _rotationBefore! + details.rotation : null,
      rotationFocusPoint:
          widget.enableRotation ? details.localFocalPoint : null,
    );

    widget.onScaleUpdate?.call(context, details, controller.value);
  }

  void onScaleEnd(ScaleEndDetails details) {
    final double _scale = scale;
    final Offset _position = controller.position;
    final double maxScale = scaleBoundaries.maxScale;
    final double minScale = scaleBoundaries.minScale;

    widget.onScaleEnd?.call(context, details, controller.value);

    //animate back to maxScale if gesture exceeded the maxScale specified
    if (_scale > maxScale) {
      final double scaleComebackRatio = maxScale / _scale;
      final Offset clampedPosition = clampPosition(
        position: _position * scaleComebackRatio,
        scale: maxScale,
      );
      _animationEngine.animateStateChange(
        scaleFrom: _scale,
        scaleTo: maxScale,
        positionFrom: _position,
        positionTo: clampedPosition,
        rotationFrom: controller.rotation,
        rotationTo: controller.rotation,
      );
      return;
    }

    //animate back to minScale if gesture fell smaller than the minScale specified
    if (_scale < minScale) {
      final double scaleComebackRatio = minScale / _scale;
      final Offset clampedPosition = clampPosition(
        position: _position * scaleComebackRatio,
        scale: minScale,
      );
      _animationEngine.animateStateChange(
        scaleFrom: _scale,
        scaleTo: minScale,
        positionFrom: _position,
        positionTo: clampedPosition,
        rotationFrom: controller.rotation,
        rotationTo: controller.rotation,
      );
      return;
    }

    if (widget.resetOnRelease) {
      scaleStateController.scaleState = PhotoViewScaleState.initial;
      return;
    }

    if (_dtdTracker.suppressFling) {
      return;
    }

    // get magnitude from gesture velocity
    final double magnitude = details.velocity.pixelsPerSecond.distance;

    // animate velocity only if there is no scale change and a significant magnitude
    if (_scaleBefore! / _scale == 1.0 && magnitude >= 400.0) {
      final Offset direction = details.velocity.pixelsPerSecond / magnitude;
      _animationEngine.animatePosition(
        _position,
        clampPosition(position: _position + direction * 100.0),
      );
    }
  }

  final FocusNode _focusNode = FocusNode(debugLabel: 'PhotoView');

  static const double _kKeyZoomFactor = 1.25;
  static const double _kKeyPanStep = 100.0;

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.equal ||
        key == LogicalKeyboardKey.add ||
        key == LogicalKeyboardKey.numpadAdd) {
      animateScaleBy(factor: _kKeyZoomFactor);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.minus ||
        key == LogicalKeyboardKey.numpadSubtract) {
      animateScaleBy(factor: 1 / _kKeyZoomFactor);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.digit0 || key == LogicalKeyboardKey.numpad0) {
      scaleStateController.scaleState = PhotoViewScaleState.initial;
      return KeyEventResult.handled;
    }
    // Arrow keys pan only while zoomed in. Otherwise they bubble up, so that
    // a surrounding gallery can use them to change page.
    final bool zoomed = scale > scaleBoundaries.initialScale + 0.001;
    if (zoomed) {
      Offset? delta;
      if (key == LogicalKeyboardKey.arrowLeft) {
        delta = const Offset(_kKeyPanStep, 0);
      } else if (key == LogicalKeyboardKey.arrowRight) {
        delta = const Offset(-_kKeyPanStep, 0);
      } else if (key == LogicalKeyboardKey.arrowUp) {
        delta = const Offset(0, _kKeyPanStep);
      } else if (key == LogicalKeyboardKey.arrowDown) {
        delta = const Offset(0, -_kKeyPanStep);
      }
      if (delta != null) {
        animatePositionBy(delta: delta);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Offset? _doubleTapLocal;

  void onDoubleTapDown(TapDownDetails details) {
    _doubleTapLocal = details.localPosition;
  }

  void onDoubleTap() {
    nextScaleState();
  }

  void onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      onAnimationStatusCompleted();
    }
  }

  /// Check if scale is equal to initial after scale animation update
  void onAnimationStatusCompleted() {
    if (scaleStateController.scaleState != PhotoViewScaleState.initial &&
        scale == scaleBoundaries.initialScale) {
      scaleStateController.setInvisibly(PhotoViewScaleState.initial);
    }
  }

  @override
  void initState() {
    super.initState();

    //  Initialize Engine
    _animationEngine = PhotoViewAnimationEngine(
      controller: widget.controller,
      vsync: this,
      onBoundaries: () => widget.scaleBoundaries,
      onBasePosition: () => widget.basePosition,
      onClampPosition: (position, scale) =>
          clampPosition(position: position, scale: scale),
      onScaleAnimationStatus: onAnimationStatus,
    );

    // Attach Controller
    final attachedController = widget.controller;
    attachedController.attach(this);
    _attachedController = attachedController;

    // Delegate Init
    initDelegate();
    addAnimateOnScaleStateUpdate(animateOnScaleStateUpdate);

    cachedScaleBoundaries = widget.scaleBoundaries;
  }

  @override
  void didUpdateWidget(covariant PhotoViewCore oldWidget) {
    super.didUpdateWidget(oldWidget);

    updateDelegate(oldWidget);

    final newAttachedController = widget.controller;
    if (newAttachedController != _attachedController) {
      _animationEngine.updateController(newAttachedController);
      _attachedController?.detach();
      newAttachedController.attach(this);
      _attachedController = newAttachedController;
    }

    if (widget.scaleBoundaries != cachedScaleBoundaries) {
      markNeedsScaleRecalc = true;
      cachedScaleBoundaries = widget.scaleBoundaries;
    }
  }

  void animateOnScaleStateUpdate(double prevScale, double nextScale) {
    Offset positionTo = Offset.zero;
    final Offset? tap = _doubleTapLocal;
    _doubleTapLocal = null;
    if (tap != null && nextScale > prevScale && prevScale > 0) {
      // Zoom toward the tapped point: keep the content under the finger fixed.
      final Offset origin =
          widget.basePosition.alongSize(widget.scaleBoundaries.outerSize);
      final Offset rel = tap - origin;
      final double ratio = nextScale / prevScale;
      positionTo = clampPosition(
        position: rel - (rel - controller.position) * ratio,
        scale: nextScale,
      );
    }
    _animationEngine.animateStateChange(
      scaleFrom: prevScale,
      scaleTo: nextScale,
      positionFrom: controller.position,
      positionTo: positionTo,
      rotationFrom: controller.rotation,
      rotationTo: 0.0,
    );
  }

  @override
  void dispose() {
    _attachedController?.detach();
    _animationEngine.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void onTapUp(TapUpDetails details) {
    widget.onTapUp?.call(context, details, controller.value);
  }

  void onTapDown(TapDownDetails details) {
    widget.onTapDown?.call(context, details, controller.value);
  }

  @override
  Widget build(BuildContext context) {
    // Check if we need a recalc on the scale
    if (widget.scaleBoundaries != cachedScaleBoundaries) {
      markNeedsScaleRecalc = true;
      cachedScaleBoundaries = widget.scaleBoundaries;
    }

    return StreamBuilder(
        stream: controller.outputStateStream,
        initialData: controller.prevValue,
        builder: (
          BuildContext context,
          AsyncSnapshot<PhotoViewControllerValue> snapshot,
        ) {
          if (snapshot.hasData) {
            // We need to grab the latest value here, otherwise we're one frame behind.
            // This is especially important with AnimationControllers setting the scale/position/rotation.
            // (But we still have to consider if the value is available, otherwise we crash with late initialization)
            final PhotoViewControllerValue value = controller.value;

            final useImageScale = widget.filterQuality != FilterQuality.none;

            final computedScale = useImageScale ? 1.0 : scale;

            // translate(position) * scale(computedScale) * rotateZ(rotation),
            // written as a column-major matrix so that it works with every
            // vector_math version (translate/scale are deprecated in newer
            // ones and the *ByDouble variants do not exist in older ones).
            final matrix = Matrix4(
              computedScale, 0.0, 0.0, 0.0, //
              0.0, computedScale, 0.0, 0.0, //
              0.0, 0.0, computedScale, 0.0, //
              value.position.dx, value.position.dy, 0.0, 1.0,
            )..rotateZ(value.rotation);

            final Widget customChildLayout = CustomSingleChildLayout(
              delegate: _CenterWithOriginalSizeDelegate(
                scaleBoundaries.childSize,
                basePosition,
                useImageScale,
              ),
              child: _buildHero(),
            );

            Widget child = Container(
              constraints: widget.tightMode
                  ? BoxConstraints.tight(scaleBoundaries.childSize * scale)
                  : null,
              child: Center(
                child: Transform(
                  child: customChildLayout,
                  transform: matrix,
                  alignment: basePosition,
                ),
              ),
              decoration: widget.backgroundDecoration ?? _defaultDecoration,
            );

            if (widget.disableGestures) {
              return child;
            }

            child = PhotoViewGestureDetector(
              child: child,
              onDoubleTap: widget.enableDoubleTap ? onDoubleTap : null,
              onDoubleTapDown: onDoubleTapDown,
              onScaleStart: onScaleStart,
              onScaleUpdate: onScaleUpdate,
              onScaleEnd: onScaleEnd,
              onLongPressStart: widget.onLongPress == null
                  ? null
                  : (details) =>
                      widget.onLongPress!(context, details, controller.value),
              hitDetector: this,
              onTapUp: widget.onTapUp != null
                  ? (details) => widget.onTapUp!(context, details, value)
                  : null,
              onTapDown: widget.onTapDown != null
                  ? (details) => widget.onTapDown!(context, details, value)
                  : null,
            );

            child = PhotoViewScrollHandler(
              animationDelegate: this,
              wheelAction: widget.wheelAction,
              child: child,
            );

            child = PhotoViewMouseRegion(
              controllerScale: scale,
              controllerPosition: value.position,
              controllerRotation: value.rotation,
              basePosition: basePosition,
              childSize: scaleBoundaries.childSize,
              viewportSize: scaleBoundaries.outerSize,
              child: child,
            );

            if (widget.enableKeyboard) {
              child = Focus(
                focusNode: _focusNode,
                onKeyEvent: _onKeyEvent,
                child: Listener(
                  onPointerDown: (_) => _focusNode.requestFocus(),
                  child: child,
                ),
              );
            }

            return Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: _dtdTracker.handlePointerDown,
              onPointerMove: _dtdTracker.handlePointerMove,
              onPointerUp: _dtdTracker.handlePointerUp,
              onPointerCancel: _dtdTracker.handlePointerCancel,
              child: child,
            );
          } else {
            return Container();
          }
        });
  }

  Widget _buildHero() {
    return heroAttributes != null
        ? Hero(
            tag: heroAttributes!.tag,
            createRectTween: heroAttributes!.createRectTween,
            flightShuttleBuilder: heroAttributes!.flightShuttleBuilder,
            placeholderBuilder: heroAttributes!.placeholderBuilder,
            transitionOnUserGestures: heroAttributes!.transitionOnUserGestures,
            child: _buildChild(),
          )
        : _buildChild();
  }

  Widget _buildChild() {
    return widget.hasCustomChild
        ? widget.customChild!
        : Image(
            image: widget.imageProvider!,
            semanticLabel: widget.semanticLabel,
            gaplessPlayback: widget.gaplessPlayback ?? false,
            filterQuality: widget.filterQuality,
            width: scaleBoundaries.childSize.width * scale,
            fit: BoxFit.contain,
          );
  }
}

class _CenterWithOriginalSizeDelegate extends SingleChildLayoutDelegate {
  const _CenterWithOriginalSizeDelegate(
    this.subjectSize,
    this.basePosition,
    this.useImageScale,
  );

  final Size subjectSize;
  final Alignment basePosition;
  final bool useImageScale;

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final childWidth = useImageScale ? childSize.width : subjectSize.width;
    final childHeight = useImageScale ? childSize.height : subjectSize.height;

    final halfWidth = (size.width - childWidth) / 2;
    final halfHeight = (size.height - childHeight) / 2;

    final double offsetX = halfWidth * (basePosition.x + 1);
    final double offsetY = halfHeight * (basePosition.y + 1);
    return Offset(offsetX, offsetY);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return useImageScale
        ? const BoxConstraints()
        : BoxConstraints.tight(subjectSize);
  }

  @override
  bool shouldRelayout(_CenterWithOriginalSizeDelegate oldDelegate) {
    return oldDelegate != this;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _CenterWithOriginalSizeDelegate &&
          runtimeType == other.runtimeType &&
          subjectSize == other.subjectSize &&
          basePosition == other.basePosition &&
          useImageScale == other.useImageScale;

  @override
  int get hashCode =>
      subjectSize.hashCode ^ basePosition.hashCode ^ useImageScale.hashCode;
}
