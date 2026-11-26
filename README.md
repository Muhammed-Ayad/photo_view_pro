# photo_view_pro

A zoomable, pannable and rotatable viewer for images and any widget in Flutter,
with a swipeable gallery. Works on Android, iOS, web, Windows, macOS and Linux,
with touch, mouse wheel, trackpad and keyboard input.

Maintained by [Mohamed Ayad](https://github.com/Muhammed-Ayad).
Based on [`photo_view`](https://github.com/bluefireteam/photo_view) (MIT).
See [Credits](#credits).

> Status: pre-release (`1.0.0-dev`). Work in progress.
> Every fix and feature is tracked in [docs/VERIFICATION.md](docs/VERIFICATION.md).

(The full feature list, usage guide and verification table are being written.
See `docs/` as they land.)

## Install

```yaml
dependencies:
  photo_view_pro:
    git:
      url: https://github.com/Muhammed-Ayad/photo_view_pro.git
```

```dart
import 'package:photo_view_pro/photo_view_pro.dart';
```

## Quick start

```dart
PhotoView(imageProvider: const AssetImage('assets/large-image.jpg'))
```

## Credits

photo_view_pro builds on the work of many people. Thank you.

- **photo_view** by Renan C. Araújo and the Blue Fire team
  ([bluefireteam/photo_view](https://github.com/bluefireteam/photo_view), MIT).
- Pull requests merged from the original repository, with their original
  commits and authorship kept:
  - [#575](https://github.com/bluefireteam/photo_view/pull/575) reset image state when the provider changes, by [@saimskywalker](https://github.com/saimskywalker) (with a commit by [@khhily](https://github.com/khhily))
  - [#572](https://github.com/bluefireteam/photo_view/pull/572) position calculation during simultaneous scale and pan, by [@quaaantumdev](https://github.com/quaaantumdev)
  - [#571](https://github.com/bluefireteam/photo_view/pull/571) improved mouse support, by [@quaaantumdev](https://github.com/quaaantumdev)
  - [#574](https://github.com/bluefireteam/photo_view/pull/574) page gap in the gallery, by [@hvesuk](https://github.com/hvesuk)
  - [#568](https://github.com/bluefireteam/photo_view/pull/568) loadingBuilder for gallery page options, by [@linchen00](https://github.com/linchen00)

## License

MIT. See [LICENSE](LICENSE): it keeps the original copyright notice of
Renan C. Araújo and adds Mohamed Ayad's.
