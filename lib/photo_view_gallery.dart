library photo_view_pro_gallery;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:photo_view_pro/photo_view.dart'
    show
        LoadingBuilder,
        PhotoView,
        PhotoViewImageTapDownCallback,
        PhotoViewImageTapUpCallback,
        PhotoViewImageScaleEndCallback,
        PhotoViewImageScaleStartCallback,
        PhotoViewImageScaleUpdateCallback,
        PhotoViewImageLongPressCallback,
        ScaleStateCycle;

import 'package:photo_view_pro/src/controller/photo_view_controller.dart';
import 'package:photo_view_pro/src/controller/photo_view_scalestate_controller.dart';
import 'package:photo_view_pro/src/core/photo_view_gesture_detector.dart';
import 'package:photo_view_pro/src/photo_view_scale_state.dart';
import 'package:photo_view_pro/src/photo_view_wheel_action.dart';
import 'package:photo_view_pro/src/utils/photo_view_hero_attributes.dart';

/// A type definition for a [Function] that receives a index after a page change in [PhotoViewGallery]
typedef PhotoViewGalleryPageChangedCallback = void Function(int index);

/// A type definition for a [Function] that defines a page in [PhotoViewGallery.builder]
typedef PhotoViewGalleryBuilder = PhotoViewGalleryPageOptions Function(
    BuildContext context, int index);

/// A [StatefulWidget] that shows multiple [PhotoView] widgets in a [PageView]
///
/// Some of [PhotoView] constructor options are passed direct to [PhotoViewGallery] constructor. Those options will affect the gallery in a whole.
///
/// Some of the options may be defined to each image individually, such as `initialScale` or `PhotoViewHeroAttributes`. Those must be passed via each [PhotoViewGalleryPageOptions].
///
/// Example of usage as a list of options:
/// ```
/// PhotoViewGallery(
///   pageOptions: <PhotoViewGalleryPageOptions>[
///     PhotoViewGalleryPageOptions(
///       imageProvider: AssetImage("assets/gallery1.jpg"),
///       heroAttributes: const PhotoViewHeroAttributes(tag: "tag1"),
///     ),
///     PhotoViewGalleryPageOptions(
///       imageProvider: AssetImage("assets/gallery2.jpg"),
///       heroAttributes: const PhotoViewHeroAttributes(tag: "tag2"),
///       maxScale: PhotoViewComputedScale.contained * 0.3
///     ),
///     PhotoViewGalleryPageOptions(
///       imageProvider: AssetImage("assets/gallery3.jpg"),
///       minScale: PhotoViewComputedScale.contained * 0.8,
///       maxScale: PhotoViewComputedScale.covered * 1.1,
///       heroAttributes: const HeroAttributes(tag: "tag3"),
///     ),
///   ],
///   loadingBuilder: (context, progress) => Center(
///            child: Container(
///              width: 20.0,
///              height: 20.0,
///              child: CircularProgressIndicator(
///                value: _progress == null
///                    ? null
///                    : _progress.cumulativeBytesLoaded /
///                        _progress.expectedTotalBytes,
///              ),
///            ),
///          ),
///   backgroundDecoration: widget.backgroundDecoration,
///   pageController: widget.pageController,
///   onPageChanged: onPageChanged,
/// )
/// ```
///
/// Example of usage with builder pattern:
/// ```
/// PhotoViewGallery.builder(
///   scrollPhysics: const BouncingScrollPhysics(),
///   builder: (BuildContext context, int index) {
///     return PhotoViewGalleryPageOptions(
///       imageProvider: AssetImage(widget.galleryItems[index].image),
///       initialScale: PhotoViewComputedScale.contained * 0.8,
///       minScale: PhotoViewComputedScale.contained * 0.8,
///       maxScale: PhotoViewComputedScale.covered * 1.1,
///       heroAttributes: HeroAttributes(tag: galleryItems[index].id),
///     );
///   },
///   itemCount: galleryItems.length,
///   loadingBuilder: (context, progress) => Center(
///            child: Container(
///              width: 20.0,
///              height: 20.0,
///              child: CircularProgressIndicator(
///                value: _progress == null
///                    ? null
///                    : _progress.cumulativeBytesLoaded /
///                        _progress.expectedTotalBytes,
///              ),
///            ),
///          ),
///   backgroundDecoration: widget.backgroundDecoration,
///   pageController: widget.pageController,
///   onPageChanged: onPageChanged,
/// )
/// ```
class PhotoViewGallery extends StatefulWidget {
  /// Construct a gallery with static items through a list of [PhotoViewGalleryPageOptions].
  const PhotoViewGallery({
    Key? key,
    required this.pageOptions,
    this.loadingBuilder,
    this.backgroundDecoration,
    this.wantKeepAlive = false,
    this.gaplessPlayback = false,
    this.pageGap = 0.0,
    this.reverse = false,
    this.pageController,
    this.onPageChanged,
    this.scaleStateChangedCallback,
    this.enableRotation = false,
    this.scrollPhysics,
    this.scrollDirection = Axis.horizontal,
    this.customSize,
    this.allowImplicitScrolling = false,
    this.pageSnapping = true,
    this.loop = false,
    this.enableKeyboard = true,
    this.enableDoubleTap = true,
    this.wheelAction = PhotoViewWheelAction.zoom,
    this.resetOnRelease,
    this.strictScale,
  })  : itemCount = null,
        builder = null,
        super(key: key);

  /// Construct a gallery with dynamic items.
  ///
  /// The builder must return a [PhotoViewGalleryPageOptions].
  const PhotoViewGallery.builder({
    Key? key,
    required this.itemCount,
    required this.builder,
    this.loadingBuilder,
    this.backgroundDecoration,
    this.wantKeepAlive = false,
    this.gaplessPlayback = false,
    this.pageGap = 0.0,
    this.reverse = false,
    this.pageController,
    this.onPageChanged,
    this.scaleStateChangedCallback,
    this.enableRotation = false,
    this.scrollPhysics,
    this.scrollDirection = Axis.horizontal,
    this.customSize,
    this.allowImplicitScrolling = false,
    this.pageSnapping = true,
    this.loop = false,
    this.enableKeyboard = true,
    this.enableDoubleTap = true,
    this.wheelAction = PhotoViewWheelAction.zoom,
    this.resetOnRelease,
    this.strictScale,
  })  : pageOptions = null,
        assert(itemCount != null),
        assert(builder != null),
        super(key: key);

  /// Whether the gallery wraps around: swiping past the last item shows the
  /// first one and the other way round. Defaults to `false`.
  ///
  /// The gallery uses a large virtual page range, so a supplied
  /// [pageController] reports virtual pages. [onPageChanged] always receives
  /// the real index (`0 <= index < itemCount`). When no [pageController] is
  /// given, the gallery starts on the first real item.
  final bool loop;

  /// Whether the left and right arrow keys change page (up and down for a
  /// vertical gallery) while the gallery has focus. When the current image is
  /// zoomed in, the arrows pan it instead. Defaults to `true`.
  final bool enableKeyboard;

  /// Mirror to [PhotoView.enableDoubleTap], applied to every page.
  final bool enableDoubleTap;

  /// Mirror to [PhotoView.wheelAction], applied to every page.
  final PhotoViewWheelAction wheelAction;

  /// Mirror to [PhotoView.resetOnRelease], applied to every page unless overridden
  /// by [PhotoViewGalleryPageOptions.resetOnRelease].
  final bool? resetOnRelease;

  /// Mirror to [PhotoView.strictScale], applied to every page unless overridden
  /// by [PhotoViewGalleryPageOptions.strictScale].
  final bool? strictScale;

  /// A list of options to describe the items in the gallery
  final List<PhotoViewGalleryPageOptions>? pageOptions;

  /// The count of items in the gallery, only used when constructed via [PhotoViewGallery.builder]
  final int? itemCount;

  /// Called to build items for the gallery when using [PhotoViewGallery.builder]
  final PhotoViewGalleryBuilder? builder;

  /// [ScrollPhysics] for the internal [PageView]
  final ScrollPhysics? scrollPhysics;

  /// Mirror to [PhotoView.loadingBuilder]
  /// Builds the widget shown while the image of this page loads.
  final LoadingBuilder? loadingBuilder;

  /// Mirror to [PhotoView.backgroundDecoration]
  final BoxDecoration? backgroundDecoration;

  /// Mirror to [PhotoView.wantKeepAlive]
  final bool wantKeepAlive;

  /// Mirror to [PhotoView.gaplessPlayback]
  final bool gaplessPlayback;

  /// Horizontal gap between gallery pages.
  final double pageGap;

  /// Mirror to [PageView.reverse]
  final bool reverse;

  /// An object that controls the [PageView] inside [PhotoViewGallery]
  final PageController? pageController;

  /// An callback to be called on a page change
  final PhotoViewGalleryPageChangedCallback? onPageChanged;

  /// Mirror to [PhotoView.scaleStateChangedCallback]
  final ValueChanged<PhotoViewScaleState>? scaleStateChangedCallback;

  /// Mirror to [PhotoView.enableRotation]
  final bool enableRotation;

  /// Mirror to [PhotoView.customSize]
  final Size? customSize;

  /// The axis along which the [PageView] scrolls. Mirror to [PageView.scrollDirection]
  final Axis scrollDirection;

  /// When user attempts to move it to the next element, focus will traverse to the next page in the page view.
  final bool allowImplicitScrolling;

  /// Whether the pages snap to a full page after a swipe. See [PageView.pageSnapping].
  final bool pageSnapping;

  bool get _isBuilder => builder != null;

  @override
  State<StatefulWidget> createState() {
    return _PhotoViewGalleryState();
  }
}

class _PhotoViewGalleryState extends State<PhotoViewGallery> {
  static const int _loopRepeats = 10000;

  late bool _ownsPageController;
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _initPageController();
  }

  void _initPageController() {
    if (widget.pageController == null) {
      _ownsPageController = true;
      _controller = PageController(
        initialPage:
            widget.loop && itemCount > 0 ? itemCount * (_loopRepeats ~/ 2) : 0,
      );
    } else {
      _ownsPageController = false;
      _controller = widget.pageController!;
    }
  }

  @override
  void didUpdateWidget(PhotoViewGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pageController != oldWidget.pageController) {
      if (_ownsPageController) {
        final oldController = _controller;
        WidgetsBinding.instance
            .addPostFrameCallback((_) => oldController.dispose());
      }
      _initPageController();
    }
  }

  @override
  void dispose() {
    if (_ownsPageController) {
      _controller.dispose();
    }
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_controller.hasClients) {
      return KeyEventResult.ignored;
    }
    final bool horizontal = widget.scrollDirection == Axis.horizontal;
    final key = event.logicalKey;
    final bool next = horizontal
        ? key == LogicalKeyboardKey.arrowRight
        : key == LogicalKeyboardKey.arrowDown;
    final bool previous = horizontal
        ? key == LogicalKeyboardKey.arrowLeft
        : key == LogicalKeyboardKey.arrowUp;
    if (!next && !previous) {
      return KeyEventResult.ignored;
    }
    final bool forward = widget.reverse ? previous : next;
    const duration = Duration(milliseconds: 250);
    if (forward) {
      _controller.nextPage(duration: duration, curve: Curves.easeOut);
    } else {
      _controller.previousPage(duration: duration, curve: Curves.easeOut);
    }
    return KeyEventResult.handled;
  }

  int _realIndex(int index) {
    if (itemCount == 0) {
      return 0;
    }
    return widget.loop ? index % itemCount : index;
  }

  void _onPageChanged(int index) =>
      widget.onPageChanged?.call(_realIndex(index));

  void scaleStateChangedCallback(PhotoViewScaleState scaleState) {
    if (widget.scaleStateChangedCallback != null) {
      widget.scaleStateChangedCallback!(scaleState);
    }
  }

  /// The fractional page, or null before the PageView has been laid out
  /// (reading [PageController.page] earlier throws or returns null depending
  /// on the Flutter version).
  double? get _currentPage {
    if (!_controller.hasClients || !_controller.position.hasContentDimensions) {
      return null;
    }
    return _controller.page;
  }

  int get actualPage {
    if (!_controller.hasClients) {
      return 0;
    }
    return _currentPage?.floor() ?? _controller.initialPage;
  }

  int get itemCount {
    if (widget._isBuilder) {
      return widget.itemCount!;
    }
    return widget.pageOptions!.length;
  }

  @override
  Widget build(BuildContext context) {
    // Enable corner hit test
    final gallery = PhotoViewGestureDetectorScope(
      axis: widget.scrollDirection,
      child: ScrollConfiguration(
        // Flutter 2.5+ leaves mouse and trackpad out of drag scrolling. A
        // gallery should be swipeable with them too (#346).
        behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
          PointerDeviceKind.trackpad,
        }),
        child: PageView.builder(
          reverse: widget.reverse,
          controller: _controller,
          onPageChanged: widget.onPageChanged == null ? null : _onPageChanged,
          itemCount: widget.loop ? itemCount * _loopRepeats : itemCount,
          itemBuilder: _buildItem,
          scrollDirection: widget.scrollDirection,
          physics: widget.scrollPhysics,
          allowImplicitScrolling: widget.allowImplicitScrolling,
          pageSnapping: widget.pageSnapping,
        ),
      ),
    );
    if (!widget.enableKeyboard) {
      return gallery;
    }
    return Focus(
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: gallery,
    );
  }

  Widget _buildItem(BuildContext context, int virtualIndex) {
    final index = _realIndex(virtualIndex);
    final pageOption = _buildPageOption(context, index);
    final isCustomChild = pageOption.child != null;

    final PhotoView photoView = isCustomChild
        ? PhotoView.customChild(
            key: ObjectKey(virtualIndex),
            child: pageOption.child,
            childSize: pageOption.childSize,
            backgroundDecoration: widget.backgroundDecoration,
            wantKeepAlive: widget.wantKeepAlive,
            controller: pageOption.controller,
            scaleStateController: pageOption.scaleStateController,
            customSize: widget.customSize,
            heroAttributes: pageOption.heroAttributes,
            scaleStateChangedCallback: scaleStateChangedCallback,
            enableRotation: widget.enableRotation,
            initialScale: pageOption.initialScale,
            minScale: pageOption.minScale,
            maxScale: pageOption.maxScale,
            scaleStateCycle: pageOption.scaleStateCycle,
            onTapUp: pageOption.onTapUp,
            onTapDown: pageOption.onTapDown,
            onScaleEnd: pageOption.onScaleEnd,
            onScaleStart: pageOption.onScaleStart,
            onScaleUpdate: pageOption.onScaleUpdate,
            onLongPress: pageOption.onLongPress,
            gestureDetectorBehavior: pageOption.gestureDetectorBehavior,
            tightMode: pageOption.tightMode,
            filterQuality: pageOption.filterQuality,
            basePosition: pageOption.basePosition,
            disableGestures: pageOption.disableGestures,
            enableDoubleTap: widget.enableDoubleTap,
            wheelAction: widget.wheelAction,
            enableKeyboard: widget.enableKeyboard,
            resetOnRelease: pageOption.resetOnRelease ?? widget.resetOnRelease,
            strictScale: pageOption.strictScale ?? widget.strictScale,
          )
        : PhotoView(
            key: ObjectKey(virtualIndex),
            imageProvider: pageOption.imageProvider,
            loadingBuilder: pageOption.loadingBuilder ?? widget.loadingBuilder,
            backgroundDecoration: widget.backgroundDecoration,
            wantKeepAlive: widget.wantKeepAlive,
            controller: pageOption.controller,
            scaleStateController: pageOption.scaleStateController,
            customSize: widget.customSize,
            semanticLabel: pageOption.semanticLabel,
            gaplessPlayback: widget.gaplessPlayback,
            heroAttributes: pageOption.heroAttributes,
            scaleStateChangedCallback: scaleStateChangedCallback,
            enableRotation: widget.enableRotation,
            initialScale: pageOption.initialScale,
            minScale: pageOption.minScale,
            maxScale: pageOption.maxScale,
            scaleStateCycle: pageOption.scaleStateCycle,
            onTapUp: pageOption.onTapUp,
            onTapDown: pageOption.onTapDown,
            onScaleEnd: pageOption.onScaleEnd,
            onScaleStart: pageOption.onScaleStart,
            onScaleUpdate: pageOption.onScaleUpdate,
            onLongPress: pageOption.onLongPress,
            gestureDetectorBehavior: pageOption.gestureDetectorBehavior,
            tightMode: pageOption.tightMode,
            filterQuality: pageOption.filterQuality,
            basePosition: pageOption.basePosition,
            disableGestures: pageOption.disableGestures,
            enableDoubleTap: widget.enableDoubleTap,
            wheelAction: widget.wheelAction,
            enableKeyboard: widget.enableKeyboard,
            resetOnRelease: pageOption.resetOnRelease ?? widget.resetOnRelease,
            strictScale: pageOption.strictScale ?? widget.strictScale,
            errorBuilder: pageOption.errorBuilder,
          );

    return AnimatedBuilder(
      animation: _controller,
      child: ClipRect(child: photoView),
      builder: (context, child) {
        if (widget.pageGap == 0.0 || _currentPage == null) {
          return child!;
        }

        final page = _currentPage ?? actualPage.toDouble();
        final pageDelta = page - page.roundToDouble();
        if (pageDelta.abs() < 0.001) {
          return child!;
        }

        final delta = (page - virtualIndex).clamp(-1.0, 1.0);
        final shift = -delta * widget.pageGap;

        return Transform.translate(
          offset: widget.scrollDirection == Axis.horizontal
              ? Offset(shift, 0)
              : Offset(0, shift),
          child: child,
        );
      },
    );
  }

  PhotoViewGalleryPageOptions _buildPageOption(
      BuildContext context, int index) {
    if (widget._isBuilder) {
      return widget.builder!(context, index);
    }
    return widget.pageOptions![index];
  }
}

/// A helper class that wraps individual options of a page in [PhotoViewGallery]
///
/// The [maxScale], [minScale] and [initialScale] options may be [double] or a [PhotoViewComputedScale] constant
///
class PhotoViewGalleryPageOptions {
  /// Options for a page that shows an [ImageProvider].
  PhotoViewGalleryPageOptions({
    Key? key,
    required this.imageProvider,
    this.heroAttributes,
    this.semanticLabel,
    this.minScale,
    this.maxScale,
    this.initialScale,
    this.controller,
    this.scaleStateController,
    this.basePosition,
    this.scaleStateCycle,
    this.onTapUp,
    this.onTapDown,
    this.onScaleEnd,
    this.onScaleStart,
    this.onScaleUpdate,
    this.onLongPress,
    this.gestureDetectorBehavior,
    this.tightMode,
    this.filterQuality,
    this.disableGestures,
    this.loadingBuilder,
    this.errorBuilder,
    this.resetOnRelease,
    this.strictScale,
  })  : child = null,
        childSize = null,
        assert(imageProvider != null);

  /// Options for a page that shows any widget. [childSize] is required.
  PhotoViewGalleryPageOptions.customChild({
    required this.child,
    this.semanticLabel,
    this.childSize,
    this.heroAttributes,
    this.minScale,
    this.maxScale,
    this.initialScale,
    this.controller,
    this.scaleStateController,
    this.basePosition,
    this.scaleStateCycle,
    this.onTapUp,
    this.onTapDown,
    this.onScaleEnd,
    this.onScaleStart,
    this.onScaleUpdate,
    this.onLongPress,
    this.gestureDetectorBehavior,
    this.tightMode,
    this.filterQuality,
    this.disableGestures,
    this.resetOnRelease,
    this.strictScale,
  })  : loadingBuilder = null,
        errorBuilder = null,
        imageProvider = null;

  /// Mirror to [PhotoView.imageProvider]
  final ImageProvider? imageProvider;

  /// Mirror to [PhotoView.heroAttributes]
  final PhotoViewHeroAttributes? heroAttributes;

  /// Mirror to [PhotoView.semanticLabel]
  final String? semanticLabel;

  /// Mirror to [PhotoView.minScale]
  final dynamic minScale;

  /// Mirror to [PhotoView.maxScale]
  final dynamic maxScale;

  /// Mirror to [PhotoView.initialScale]
  final dynamic initialScale;

  /// Mirror to [PhotoView.controller]
  final PhotoViewController? controller;

  /// Mirror to [PhotoView.scaleStateController]
  final PhotoViewScaleStateController? scaleStateController;

  /// Mirror to [PhotoView.basePosition]
  final Alignment? basePosition;

  /// Mirror to [PhotoView.child]
  final Widget? child;

  /// Mirror to [PhotoView.childSize]
  final Size? childSize;

  /// Mirror to [PhotoView.scaleStateCycle]
  final ScaleStateCycle? scaleStateCycle;

  /// Mirror to [PhotoView.onTapUp]
  final PhotoViewImageTapUpCallback? onTapUp;

  /// Mirror to [PhotoView.onTapDown]
  final PhotoViewImageTapDownCallback? onTapDown;

  /// Mirror to [PhotoView.onScaleEnd]
  /// Mirror to [PhotoView.onScaleStart]
  /// Mirror to [PhotoView.onScaleUpdate]
  /// Mirror to [PhotoView.onLongPress]
  final PhotoViewImageScaleEndCallback? onScaleEnd;

  /// Called when a pinch or pan gesture starts on this page.
  final PhotoViewImageScaleStartCallback? onScaleStart;

  /// Called on every update of a pinch or pan gesture on this page.
  final PhotoViewImageScaleUpdateCallback? onScaleUpdate;

  /// Called when the user long presses this page.
  final PhotoViewImageLongPressCallback? onLongPress;

  /// Mirror to [PhotoView.gestureDetectorBehavior]
  final HitTestBehavior? gestureDetectorBehavior;

  /// Mirror to [PhotoView.tightMode]
  final bool? tightMode;

  /// Mirror to [PhotoView.disableGestures]
  final bool? disableGestures;

  /// Quality levels for image filters.
  final FilterQuality? filterQuality;

  final LoadingBuilder? loadingBuilder;

  /// Mirror to [PhotoView.errorBuilder]
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Mirror to [PhotoView.resetOnRelease]
  final bool? resetOnRelease;

  /// Mirror to [PhotoView.strictScale]
  final bool? strictScale;
}
