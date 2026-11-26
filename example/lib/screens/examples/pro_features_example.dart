import 'package:flutter/material.dart';
import 'package:photo_view_example/screens/common/app_bar.dart';
import 'package:photo_view_pro/photo_view_pro.dart';

/// Shows what photo_view_pro adds: looping gallery, wheel/keyboard input,
/// double tap to the tapped point, fit-width long images and tap-to-pixel.
class ProFeaturesExample extends StatefulWidget {
  const ProFeaturesExample({Key? key}) : super(key: key);

  @override
  State<ProFeaturesExample> createState() => _ProFeaturesExampleState();
}

class _ProFeaturesExampleState extends State<ProFeaturesExample> {
  static const _images = [
    'assets/gallery1.jpg',
    'assets/gallery2.jpg',
    'assets/gallery3.jpg',
  ];

  final PhotoViewController _controller = PhotoViewController();
  PhotoViewWheelAction _wheel = PhotoViewWheelAction.zoom;
  bool _doubleTap = true;
  int _page = 0;
  String _lastTap = 'Tap the image to see the pixel you hit';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const ExampleAppBar(title: 'photo_view_pro features'),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Looping gallery: swipe past the last image, or use the arrow '
              'keys. Wheel zoom, + / - / 0 keys, double tap zooms to the tap.\n'
              'Page ${_page + 1}/${_images.length}. $_lastTap',
            ),
          ),
          Wrap(
            spacing: 12,
            children: [
              FilterChip(
                label: const Text('Wheel zooms'),
                selected: _wheel == PhotoViewWheelAction.zoom,
                onSelected: (v) => setState(() => _wheel =
                    v ? PhotoViewWheelAction.zoom : PhotoViewWheelAction.pan),
              ),
              FilterChip(
                label: const Text('Double tap'),
                selected: _doubleTap,
                onSelected: (v) => setState(() => _doubleTap = v),
              ),
            ],
          ),
          Expanded(
            child: PhotoViewGallery.builder(
              loop: true,
              itemCount: _images.length,
              onPageChanged: (i) => setState(() => _page = i),
              builder: (context, index) => PhotoViewGalleryPageOptions(
                imageProvider: AssetImage(_images[index]),
                controller: index == _page ? _controller : null,
                initialScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 4,
                onTapUp: (context, details, value) {
                  final p = _controller.localToChild(details.localPosition);
                  setState(() => _lastTap = p == null
                      ? ''
                      : 'Last tap: image pixel '
                          '(${p.dx.toStringAsFixed(0)}, '
                          '${p.dy.toStringAsFixed(0)}) '
                          'at ${(value.scale ?? 1).toStringAsFixed(2)}x');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
