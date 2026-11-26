/// A way to represent the step of the "doubletap gesture cycle" in which PhotoView is.
enum PhotoViewScaleState {
  /// The first scale, as set by the initial scale option.
  initial,

  /// The content covers the viewer.
  covering,

  /// The content is shown at its original size.
  originalSize,

  /// The user zoomed in past the initial scale.
  zoomedIn,

  /// The user zoomed out below the initial scale.
  zoomedOut,
}

/// Helpers for [PhotoViewScaleState].
extension PhotoViewScaleStateIZoomingExtension on PhotoViewScaleState {
  /// True when the state comes from a pinch zoom rather than a preset.
  bool get isScaleStateZooming =>
      this == PhotoViewScaleState.zoomedIn ||
      this == PhotoViewScaleState.zoomedOut;
}
