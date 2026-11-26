/// What the mouse wheel does over a [PhotoView] (desktop and web).
enum PhotoViewWheelAction {
  /// The wheel zooms around the cursor. `Shift` + wheel pans horizontally.
  /// This is what most image viewers do and is the default.
  zoom,

  /// The wheel pans the content and `Ctrl` + wheel zooms around the cursor.
  pan,
}
