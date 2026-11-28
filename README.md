# photo_view_pro

A zoomable, pannable and rotatable viewer for images and any widget in Flutter,
with a swipeable gallery. Works on Android, iOS, web, Windows, macOS and Linux,
with touch, mouse wheel, trackpad and keyboard input.

Maintained by [Mohamed Ayad](https://github.com/Muhammed-Ayad).
Based on [`photo_view`](https://github.com/bluefireteam/photo_view) (MIT).
See [Upstream contributions incorporated into this fork](#upstream-contributions-incorporated-into-this-fork).

> Status: stable release (`1.0.0`).
> Verification details are listed in [doc/VERIFICATION.md](doc/VERIFICATION.md).

## Features

- Pinch zoom, pan, rotate, fling, double tap zoom. Double tap zooms **to the tapped point**.
- Works with any widget (`PhotoView.customChild`), not only images.
- `PhotoViewGallery` with swipe paging, hero animations, page gap and **loop mode**.
- Desktop and web: mouse wheel zoom around the cursor, Ctrl/Shift modifiers,
  trackpad pinch, grab cursor, keyboard shortcuts (`+` `-` `0`, arrows).
- Gallery arrow-key navigation.
- Controllers for scale, position, rotation and scale state, with streams.
- Computed scales: `contained`, `covered`, `fitWidth`, `fitHeight`, `original`, each with a multiplier.
- `controller.localToChild(point)` turns a tap into the pixel of the image.
- `onScaleStart`, `onScaleUpdate`, `onScaleEnd`, `onTapUp`, `onTapDown` callbacks.
- No Material dependency: works in Cupertino and plain widgets apps.
- Tested on Flutter 3.10, 3.19, 3.27 and 3.50 (see [Testing](#testing)).

## Install

Add `photo_view_pro` to your `pubspec.yaml`:

```yaml
dependencies:
  photo_view_pro: ^1.0.0
```

```dart
import 'package:photo_view_pro/photo_view_pro.dart';
```

`photo_view.dart` and `photo_view_gallery.dart` can still be imported separately.

## Usage

```dart
PhotoView(
  imageProvider: const AssetImage('assets/large-image.jpg'),
  minScale: PhotoViewComputedScale.contained,
  maxScale: PhotoViewComputedScale.covered * 3,
)
```

### Any widget

```dart
PhotoView.customChild(
  childSize: const Size(220, 250),
  child: const FlutterLogo(size: 220),
)
```

### Gallery with loop

```dart
PhotoViewGallery.builder(
  itemCount: images.length,
  loop: true,          // swipe past the last image to get the first
  pageGap: 12,         // space between pages while swiping
  onPageChanged: (index) => setState(() => current = index), // real index
  builder: (context, index) => PhotoViewGalleryPageOptions(
    imageProvider: NetworkImage(images[index]),
    initialScale: PhotoViewComputedScale.contained,
    loadingBuilder: (context, event) => const Center(child: Text('Loading')),
  ),
)
```

With `loop: true` a supplied `PageController` reports virtual pages. Use the
index from `onPageChanged` for the real one.

### Tap to image pixel

```dart
final controller = PhotoViewController();

PhotoView(
  controller: controller,
  imageProvider: provider,
  onTapUp: (context, details, value) {
    final pixel = controller.localToChild(details.localPosition);
    // pixel is in image coordinates at scale 1
  },
)
```

### Long images

```dart
PhotoView(
  imageProvider: provider,
  initialScale: PhotoViewComputedScale.fitWidth, // fill the width, scroll down
)
```

## Options added or changed compared with photo_view

| Option | Where | Default | What it does |
|---|---|---|---|
| `enableDoubleTap` | PhotoView, Gallery | `true` | `false` removes the double tap recognizer, so `onTapUp` fires at once instead of after about 300 ms |
| `wheelAction` | PhotoView, Gallery | `zoom` | `zoom`: wheel zooms at the cursor, Shift+wheel pans sideways. `pan`: wheel pans, Ctrl+wheel zooms |
| `enableKeyboard` | PhotoView, Gallery | `true` | `+` `-` zoom, `0` resets, arrows pan when zoomed. In a gallery the arrows change page |
| `loop` | Gallery | `false` | wraps around |
| `onScaleStart`, `onScaleUpdate` | PhotoView, page options | none | scale gesture callbacks |
| `PhotoViewComputedScale.fitWidth/fitHeight/original` | scales | n/a | more computed scales; `.resolve(viewport, child)` returns the number |
| double tap + drag | PhotoView, gallery | on with `enableDoubleTap` | drag down zooms in, up zooms out |
| `resetOnRelease` | PhotoView, Gallery, page options | `false` | animate back to initial scale and position after a pinch |
| `onLongPress` | PhotoView, page options | none | long press with position and controller value |
| `PhotoViewComputedScale.containedNoScaleUp` | scales | n/a | fit inside the viewport but never enlarge small content |
| `controller.localToChild(point)` | controller | n/a | viewer point to child point |

Behavior changes to know about when moving from photo_view:

- Double tap now zooms to the tapped point (it zoomed to the center).
- The mouse wheel zooms by default. Use `wheelAction: PhotoViewWheelAction.pan` for the scroll-to-pan behavior of upstream PR #571.
- The default loading and error widgets are drawn without Material.
- `PhotoViewComputedScale` equality includes the multiplier.

## Testing

```sh
flutter test
flutter analyze
```

`tool/local_matrix.sh <version>` runs analysis and tests against another Flutter
SDK. CI (`.github/workflows/ci.yml`) runs Flutter 3.10.6, 3.19.6, 3.27.4 and
stable on Linux, plus stable on Windows and macOS. Currently 112 tests pass on
Flutter stable.

Rule for fixes: reproduce with a failing test first, then fix. Every issue and its status
is in [doc/VERIFICATION.md](doc/VERIFICATION.md). Anything not proven is marked so.

## Example

`example/` is a full app (builds for web and Linux). It has a "photo_view_pro features" screen.

```sh
cd example && flutter run -d chrome
```

## Upstream contributions incorporated into this fork

photo_view_pro builds on the work of many people. Thank you.

- **photo_view** by Renan C. Araújo and the Blue Fire team
  ([bluefireteam/photo_view](https://github.com/bluefireteam/photo_view), MIT).
- The following upstream pull requests from `bluefireteam/photo_view` were
  incorporated into this fork with their original commits and authorship kept
  (note: some of these pull requests remain open or unmerged in the upstream
  repository):
  - [#575](https://github.com/bluefireteam/photo_view/pull/575) reset image state when the provider changes, by [@saimskywalker](https://github.com/saimskywalker) (with a commit by [@khhily](https://github.com/khhily))
  - [#572](https://github.com/bluefireteam/photo_view/pull/572) position calculation during simultaneous scale and pan, by [@quaaantumdev](https://github.com/quaaantumdev)
  - [#571](https://github.com/bluefireteam/photo_view/pull/571) improved mouse support, by [@quaaantumdev](https://github.com/quaaantumdev)
  - [#574](https://github.com/bluefireteam/photo_view/pull/574) page gap in the gallery, by [@hvesuk](https://github.com/hvesuk)
  - [#568](https://github.com/bluefireteam/photo_view/pull/568) loadingBuilder for gallery page options, by [@linchen00](https://github.com/linchen00)

## License

MIT. See [LICENSE](LICENSE): it keeps the original copyright notice of
Renan C. Araújo and adds Mohamed Ayad's.
