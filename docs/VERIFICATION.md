# Verification table

Every open issue of the original photo_view (snapshot in `tool/issues_snapshot.json`) and what we did with it.

Rules: an item is only marked **verified** when a test failed before the change and passes after it
(or, for a new feature, a test exercises it). Anything else says so. Nothing is claimed as fixed without a test.

Summary: Added (verified): 14, Fixed (verified): 5, Merged from upstream PR: 3, Related change, not proven: 5, Not done: 70, How-to, see docs: 7

| Issue | Title | Reproduced | Status | Test | Note |
|---|---|---|---|---|---|
| [#42](https://github.com/bluefireteam/photo_view/issues/42) | Add some padding between photos in gallery | n/a | Added (verified) | gallery_options_test.dart: pageGap shifts pages apart while swiping | Upstream PR #574 (`pageGap`) plus our crash fix (see extras). |
| [#68](https://github.com/bluefireteam/photo_view/issues/68) | Flag to not clamp panning gesture | n/a | Related change, not proven | triage4_test.dart: enablePanAlways / default clamp | Existing `enablePanAlways: true` turns clamping off (tested). No separate flag added. |
| [#82](https://github.com/bluefireteam/photo_view/issues/82) | Doubletap should zoom to the region which has been tapped | yes | Fixed (verified) | gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point | Double tap now zooms to the tapped point. Failed before (position 0, expected -100). |
| [#85](https://github.com/bluefireteam/photo_view/issues/85) | Suggestion: Option to strictly restrict zooming to min/max ranges | n/a | How-to, see docs | issue_triage_test.dart: #85 strictScale (2 tests) | Already supported by `strictScale: true` (upstream #537); test proves no overshoot, and that overshoot springs back without it. |
| [#88](https://github.com/bluefireteam/photo_view/issues/88) | customChild is unable to receive touch event | no | Not done | triage4_test.dart: tap inside customChild | Not reproduced: a GestureDetector inside customChild receives taps. |
| [#90](https://github.com/bluefireteam/photo_view/issues/90) | Callbacks | n/a | Added (verified) | callbacks_and_coordinates_test.dart: onScaleStart and onScaleUpdate | Same as #559. |
| [#99](https://github.com/bluefireteam/photo_view/issues/99) | Add position physics | not yet | Not done | - | Not investigated yet. |
| [#101](https://github.com/bluefireteam/photo_view/issues/101) | Add scale physics | not yet | Not done | - | Not investigated yet. |
| [#116](https://github.com/bluefireteam/photo_view/issues/116) | [BUG] while zooming in, panning is out fo sync | not yet | Not done | - | Not investigated yet. |
| [#123](https://github.com/bluefireteam/photo_view/issues/123) | 360 Image View | not yet | Not done | - | Not investigated yet. |
| [#140](https://github.com/bluefireteam/photo_view/issues/140) | Pixelated image (bad quality) when used with flutter_advanced_networkimage package | not yet | Not done | - | Not investigated yet. |
| [#155](https://github.com/bluefireteam/photo_view/issues/155) | Tiles based images for hi res images | not yet | Not done | - | Not investigated yet. |
| [#192](https://github.com/bluefireteam/photo_view/issues/192) | [BUG] PhotoView turns in black when zooming bigger than screen size | no | Not done | none | Black screen at very high zoom is a GPU/engine rendering report. Not reproducible in a widget test. Capping maxScale is the likely workaround. Needs a device. |
| [#195](https://github.com/bluefireteam/photo_view/issues/195) | Make fling deceleration customizable | not yet | Not done | - | Not investigated yet. |
| [#216](https://github.com/bluefireteam/photo_view/issues/216) | [BUG] in gallery, tap is always panning when zoomed | no | Not done | issue_triage2_test.dart: #216 | Not reproduced: a zoomed gallery page pans its image first and does not change page (tested with a touch drag). Real devices or fling may differ. |
| [#220](https://github.com/bluefireteam/photo_view/issues/220) | [BUG] Wrapping PhotoViewGallery.builder inside GestureDetector, make GestureDetector not working on iOS | no | How-to, see docs | long_press_test.dart | Same as #358: built-in `onLongPress`. The wrapping problem itself was not tested. |
| [#253](https://github.com/bluefireteam/photo_view/issues/253) | Rotated image should be scrollable naturally | n/a | Not done | rotation_bounds_test.dart (same cause as #519) | Likely helped by the #519 fix. Not tested against the exact report. |
| [#256](https://github.com/bluefireteam/photo_view/issues/256) | Support for HEIF and HEIC formats | not yet | Not done | - | Not investigated yet. |
| [#262](https://github.com/bluefireteam/photo_view/issues/262) | Make tap positons regard the image, not the screen. | n/a | Added (verified) | callbacks_and_coordinates_test.dart: localToChild | `controller.localToChild(point)`. |
| [#263](https://github.com/bluefireteam/photo_view/issues/263) | Allow PhotoViewGestureDetector to test and resolve gestures along any axis simultaniously. | not yet | Not done | - | Not investigated yet. |
| [#276](https://github.com/bluefireteam/photo_view/issues/276) | How to handle Futures in PhotoViewGallery.builder ? | not yet | Not done | - | Not investigated yet. |
| [#279](https://github.com/bluefireteam/photo_view/issues/279) | Large landscape photo left align problem | not yet | Not done | - | Not investigated yet. |
| [#283](https://github.com/bluefireteam/photo_view/issues/283) | [BUG] Delay around 0.4s with GestureDetector in PhotoView.customChild | yes | Added (verified) | gesture_repro_test.dart: default tap delay / enableDoubleTap false | The 0.4 s tap delay is the double-tap window; `enableDoubleTap: false` removes it. |
| [#284](https://github.com/bluefireteam/photo_view/issues/284) | [BUG] Zoom out the image will generate mosaic | not yet | Not done | - | Not investigated yet. |
| [#296](https://github.com/bluefireteam/photo_view/issues/296) | How to zoom diabled? | n/a | How-to, see docs | issue_triage_test.dart: #296 minScale == maxScale | Use `minScale == maxScale`, or `disableGestures: true`. |
| [#313](https://github.com/bluefireteam/photo_view/issues/313) | [BUG] Switching from portrait to landscape orientation in gallery mode skips ahead of selected image | not yet | Not done | - | Not investigated yet. |
| [#323](https://github.com/bluefireteam/photo_view/issues/323) | Use InteractiveViewer | not yet | Not done | - | Not investigated yet. |
| [#332](https://github.com/bluefireteam/photo_view/issues/332) | Controllers are ideally unshareable. | not yet | Not done | - | Not investigated yet. |
| [#333](https://github.com/bluefireteam/photo_view/issues/333) | [BUG 0.10.2]customChild‘s child's initState func will run three times | not yet | Not done | - | Not investigated yet. |
| [#341](https://github.com/bluefireteam/photo_view/issues/341) | Exception occurs. | not yet | Not done | - | Not investigated yet. |
| [#346](https://github.com/bluefireteam/photo_view/issues/346) | Flutter Web: Can't swipe images in Gallery | not yet | Not done | - | Not investigated yet. |
| [#347](https://github.com/bluefireteam/photo_view/issues/347) | Question: How to reload failed image? | not yet | Not done | - | Not investigated yet. |
| [#358](https://github.com/bluefireteam/photo_view/issues/358) | [BUG]Wrapping PhotoViewGallery.builder inside GestureDetector, make GestureDetector onLongPress not working on iOS | no | How-to, see docs | long_press_test.dart | Use the built-in `onLongPress` instead of wrapping the gallery in a GestureDetector. The wrapping problem itself was not tested. |
| [#359](https://github.com/bluefireteam/photo_view/issues/359) | Show Assets from Multi image picker in PhotoViewGallery | not yet | Not done | - | Not investigated yet. |
| [#362](https://github.com/bluefireteam/photo_view/issues/362) | Panning problem with a text widget | not yet | Not done | - | Not investigated yet. |
| [#367](https://github.com/bluefireteam/photo_view/issues/367) | Pass all page options directly to the page. | not yet | Not done | - | Not investigated yet. |
| [#368](https://github.com/bluefireteam/photo_view/issues/368) | Improve page transition speed. | not yet | Not done | - | Not investigated yet. |
| [#378](https://github.com/bluefireteam/photo_view/issues/378) | Loop gallery infinity | n/a | Added (verified) | gallery_loop_test.dart (3 tests) | `PhotoViewGallery(loop: true)`. |
| [#381](https://github.com/bluefireteam/photo_view/issues/381) | [BUG] When the image width is below a certain size, a black background appears | no | Not done | none | Black background is a rendering report with no repro steps (2020, Flutter beta). Not reproducible in a widget test. Needs a device. |
| [#383](https://github.com/bluefireteam/photo_view/issues/383) | [BUG] Unable to view the next picture | not yet | Not done | - | Not investigated yet. |
| [#394](https://github.com/bluefireteam/photo_view/issues/394) | Double tap to zoom at mouse point or finger instead of base position. | yes | Fixed (verified) | gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point | Same fix as #82. |
| [#395](https://github.com/bluefireteam/photo_view/issues/395) | [BUG] Double tap not returning to original scale when using PhotoViewGestureDetectorScope | not yet | Not done | - | Not investigated yet. |
| [#403](https://github.com/bluefireteam/photo_view/issues/403) | [BUG] The image zoomed is "under" the other widgets | yes | Fixed (verified) | clip_test.dart: zoomed content is clipped by default | PhotoView had no clip, so zoomed content painted over other widgets. New `clipBehavior` (default Clip.hardEdge). Test showed no ClipRect before. Visual overlap itself was not checked on a device. |
| [#404](https://github.com/bluefireteam/photo_view/issues/404) | [RFC] Callbacks as Notifications | not yet | Not done | - | Not investigated yet. |
| [#406](https://github.com/bluefireteam/photo_view/issues/406) | [BUG] AssertionError_throwNew when first launch the PhotoView; | not yet | Not done | - | Not investigated yet. |
| [#407](https://github.com/bluefireteam/photo_view/issues/407) | How to add overlay on each photo when use PhotoViewGallery.builder | not yet | Not done | - | Not investigated yet. |
| [#409](https://github.com/bluefireteam/photo_view/issues/409) | Allow the user to swipe more photos rather the a single one depending on the strength of the scroll. | not yet | Not done | - | Not investigated yet. |
| [#410](https://github.com/bluefireteam/photo_view/issues/410) | [BUG] customChild doesn't update | no | Not done | triage3_test.dart: customChild updates | Not reproduced: a changed child shows up after pumpWidget. |
| [#417](https://github.com/bluefireteam/photo_view/issues/417) | If it's a photo taken and previewed, if progress is null, the screen will be black, and then the picture will be displayed[BUG] | not yet | Not done | - | Not investigated yet. |
| [#419](https://github.com/bluefireteam/photo_view/issues/419) | Rounded corners | not yet | Not done | - | Not investigated yet. |
| [#422](https://github.com/bluefireteam/photo_view/issues/422) | [FEATURE REQUEST] Let Users Over Drag At The Edges Instead of Clamping the Image Movement | n/a | Not done | none | Over-drag at the edges (bounce) not implemented. |
| [#425](https://github.com/bluefireteam/photo_view/issues/425) | [FEATURE REQUEST] Double Tap to zoom in | not yet | Not done | - | Not investigated yet. |
| [#432](https://github.com/bluefireteam/photo_view/issues/432) | Detect changes in PageController.viewportFraction | not yet | Not done | - | Not investigated yet. |
| [#434](https://github.com/bluefireteam/photo_view/issues/434) | Add double tap and drag to zoom | not yet | Not done | - | Not investigated yet. |
| [#436](https://github.com/bluefireteam/photo_view/issues/436) | Samsung mobile phone double click zoom in and out of the problem [BUG] | not yet | Not done | - | Not investigated yet. |
| [#440](https://github.com/bluefireteam/photo_view/issues/440) | [BUG]Gesture conflict | not yet | Not done | - | Not investigated yet. |
| [#443](https://github.com/bluefireteam/photo_view/issues/443) | Null check operator used on a null value | no | Related change, not proven | image_wrapper_test.dart: switching provider after an error does not crash | Null-check crash in image wrapper; PR #575 reworks the state. Not reproduced on the unmodified code yet, so not claimed fixed. |
| [#477](https://github.com/bluefireteam/photo_view/issues/477) | onScaleChanged scale state doesn't change immediately after page in gallery is changed. | no | Not done | triage3_test.dart: scale state callback (single viewer only) | Not reproduced for a single viewer. The gallery page-change case was not tested. |
| [#480](https://github.com/bluefireteam/photo_view/issues/480) | web - mouse click hold drag swipe of image | no | Merged from upstream PR | none | Mouse drag panning comes from upstream PR #571 (desktop pointer handling). No test of ours yet. |
| [#481](https://github.com/bluefireteam/photo_view/issues/481) | Zoom with mouse wheel | n/a | Added (verified) | desktop_input_test.dart: wheel zooms in by default; wheel zoom keeps the point under the cursor fixed | `wheelAction: PhotoViewWheelAction.zoom` (default). |
| [#485](https://github.com/bluefireteam/photo_view/issues/485) | [BUG] Double tap to zoom reinit rotation | yes | How-to, see docs | issue_triage2_test.dart: #485 | Double tap resets rotation to 0. That is how the scale-state animation works. Not changed; tell us if you want to keep the rotation. |
| [#486](https://github.com/bluefireteam/photo_view/issues/486) | [Feature] reset image size when fingers were released | not yet | Not done | - | Not investigated yet. |
| [#487](https://github.com/bluefireteam/photo_view/issues/487) | Strange swiping experience release build vs. debug build | not yet | Not done | - | Not investigated yet. |
| [#488](https://github.com/bluefireteam/photo_view/issues/488) | [BUG] when CupertinoPageRoute pop | not yet | Not done | - | Not investigated yet. |
| [#490](https://github.com/bluefireteam/photo_view/issues/490) | Can't use Image.file() | not yet | Not done | - | Not investigated yet. |
| [#491](https://github.com/bluefireteam/photo_view/issues/491) | Gesture detector on background | not yet | Not done | - | Not investigated yet. |
| [#492](https://github.com/bluefireteam/photo_view/issues/492) | How can I preload next image? | not yet | Not done | - | Not investigated yet. |
| [#493](https://github.com/bluefireteam/photo_view/issues/493) | [BUG] Rotation of image not working in Web | not yet | Not done | - | Not investigated yet. |
| [#507](https://github.com/bluefireteam/photo_view/issues/507) | Loading widget is not shown when the imageProvider changed[BUG] | not by us | Merged from upstream PR | image_wrapper_test.dart: shows the loading builder when the provider changes | Upstream PR #575 (tests come from that PR). |
| [#509](https://github.com/bluefireteam/photo_view/issues/509) | PhotoViewGallery.builder uses customChild how to zoom pictures? | not yet | Not done | - | Not investigated yet. |
| [#510](https://github.com/bluefireteam/photo_view/issues/510) | [BUG] Disable Rotation failed in the Stack widget. | no | Not done | issue_triage2_test.dart: #510 | Not reproduced: with `enableRotation: false` a twisting pinch gave rotation 0.0 (viewer inside a Stack). Reporter may use a different setup. |
| [#511](https://github.com/bluefireteam/photo_view/issues/511) | [BUG] Null check operator used on a null value | no | Related change, not proven | image_wrapper_test.dart: switching provider after an error does not crash | Same as #443. |
| [#515](https://github.com/bluefireteam/photo_view/issues/515) | Is it possible to limit the movement of child widget upto the boundaries of PhotoView.customChild? | not yet | Not done | - | Not investigated yet. |
| [#516](https://github.com/bluefireteam/photo_view/issues/516) | How can I make the second double tap to zoom out instead of zooming in? | n/a | How-to, see docs | issue_triage_test.dart: #516 documented default; #516/#540 custom scaleStateCycle | Default cycle is initial, covering, original size, initial. For a two-state toggle pass `scaleStateCycle`. Test shows it works. |
| [#519](https://github.com/bluefireteam/photo_view/issues/519) | [BUG] Cannot rotate + zoom corners | yes | Fixed (verified) | rotation_bounds_test.dart: rotated portrait child can be panned to its corners | Pan bounds now use the rotated bounding box of the child. Test failed before the fix (dx stuck at 0). |
| [#520](https://github.com/bluefireteam/photo_view/issues/520) | Support Pinch Zoom on Desktop/Touchpad | no | Merged from upstream PR | none | Trackpad pinch handling comes from upstream PR #571. No test of ours yet. |
| [#523](https://github.com/bluefireteam/photo_view/issues/523) | [BUG] Make PhotoViewController.scale should not be null | no | Not done | issue_triage_test.dart: #523 | Not reproduced: scale is non-null after the first frame. The request (non-nullable type) is an API change, not done. |
| [#525](https://github.com/bluefireteam/photo_view/issues/525) | App crashes when zoom is pinched to maximum as a child of ColorFiltered widget | not yet | Not done | - | Not investigated yet. |
| [#527](https://github.com/bluefireteam/photo_view/issues/527) | [desktop application] Next/Previous image with keyboard | n/a | Added (verified) | desktop_input_test.dart: gallery arrow keys change page | `PhotoViewGallery(enableKeyboard: true)` (default). |
| [#532](https://github.com/bluefireteam/photo_view/issues/532) | slowly load a big net img | not yet | Not done | - | Not investigated yet. |
| [#533](https://github.com/bluefireteam/photo_view/issues/533) | Add more values to PhotoViewComputedScale | n/a | Added (verified) | computed_scale_test.dart | Added `fitWidth`, `fitHeight`, `original`. |
| [#534](https://github.com/bluefireteam/photo_view/issues/534) | Doesn't it have property "isAntiAlias"? | not yet | Not done | - | Not investigated yet. |
| [#535](https://github.com/bluefireteam/photo_view/issues/535) | [BUG] Cannot zoom on desktop | no | Related change, not proven | desktop_input_test.dart (wheel and keyboard tests) | Desktop wheel/keyboard input works in widget tests. Not tried on a real desktop yet. |
| [#538](https://github.com/bluefireteam/photo_view/issues/538) | [BUG] It only zooms into the center of the picture | yes | Fixed (verified) | gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point | Same fix as #82. |
| [#539](https://github.com/bluefireteam/photo_view/issues/539) | [BUG] 537 is not published on pub dev | not yet | Not done | - | Not investigated yet. |
| [#540](https://github.com/bluefireteam/photo_view/issues/540) | [BUG] the scaleStateCycle only works when the image is in minScale and also when tapped on the bottom corners of the screen | no | How-to, see docs | issue_triage_test.dart: #516/#540 custom scaleStateCycle is honored from any state | Not reproduced: a custom cycle works from the initial state and from the zoomed state in the test. |
| [#541](https://github.com/bluefireteam/photo_view/issues/541) | [BUG] Swiping through gallery doesn't work sometimes | not yet | Not done | - | Not investigated yet. |
| [#544](https://github.com/bluefireteam/photo_view/issues/544) | hello, when I use custom child,the image size can not be set | not yet | Not done | - | Not investigated yet. |
| [#545](https://github.com/bluefireteam/photo_view/issues/545) | Do you support displaying long images(支持超长图片展示吗) | n/a | Added (verified) | computed_scale_test.dart: initialScale: fitWidth | Long images: use `fitWidth`. |
| [#546](https://github.com/bluefireteam/photo_view/issues/546) | Example for getting pixel location on image, on onTap | n/a | Added (verified) | callbacks_and_coordinates_test.dart: localToChild | `controller.localToChild(tap.localPosition)` gives the pixel in the image. |
| [#548](https://github.com/bluefireteam/photo_view/issues/548) | How to support longPress gesture on Gallery exmaple? | n/a | Added (verified) | long_press_test.dart: onLongPress fires with the pressed position | `onLongPress` on PhotoView and gallery page options. |
| [#550](https://github.com/bluefireteam/photo_view/issues/550) | Get value of ComputedScale to be used in sliders | n/a | Added (verified) | computed_scale_test.dart | `PhotoViewComputedScale.resolve(viewport, child)` returns the concrete scale. |
| [#552](https://github.com/bluefireteam/photo_view/issues/552) | Is it possible to overlap another image? | not yet | Not done | - | Not investigated yet. |
| [#555](https://github.com/bluefireteam/photo_view/issues/555) | Viewing Stacks | not yet | Not done | - | Not investigated yet. |
| [#556](https://github.com/bluefireteam/photo_view/issues/556) | [BUG] can i open image when i press button | not yet | Not done | - | Not investigated yet. |
| [#557](https://github.com/bluefireteam/photo_view/issues/557) | Zoom in on Flutter's latest sdk 3.22.1 is abnormal and cannot be zoomed out with a click. | not yet | Not done | - | Not investigated yet. |
| [#558](https://github.com/bluefireteam/photo_view/issues/558) | Can support dynamic basePosition based on user‘s gesture postion？ | not yet | Not done | - | Not investigated yet. |
| [#559](https://github.com/bluefireteam/photo_view/issues/559) | Can you provide callbacks for onScaleStart and onScaleUpdate events | n/a | Added (verified) | callbacks_and_coordinates_test.dart: onScaleStart and onScaleUpdate | `onScaleStart` / `onScaleUpdate` callbacks. |
| [#562](https://github.com/bluefireteam/photo_view/issues/562) | [When image is zoomed and you scroll the image the scroll stuck image not scrolling smoothly] | not yet | Not done | - | Not investigated yet. |
| [#565](https://github.com/bluefireteam/photo_view/issues/565) | [BUG] On iOS, The long image shows the height being pressed. It looks flat | not yet | Not done | - | Not investigated yet. |
| [#566](https://github.com/bluefireteam/photo_view/issues/566) | Fit image in the screen width. Don't stretch small, don't extend large beyond screen size. | n/a | Added (verified) | computed_scale_test.dart: initialScale fitWidth; long_press_test.dart: containedNoScaleUp | `fitWidth` fills the width; `containedNoScaleUp` never enlarges small images. |
| [#569](https://github.com/bluefireteam/photo_view/issues/569) | tester.pumpAndSettle(...) times out when PhotoViewGallery is in widget tree | no | Not done | triage3_test.dart: pumpAndSettle with gallery | Not reproduced: pumpAndSettle finishes with a gallery of custom-child pages. Image-provider pages were not tried. |
| [#570](https://github.com/bluefireteam/photo_view/issues/570) | [BUG] _ImageWrapperState.build Null check operator used on a null value | no | Related change, not proven | image_wrapper_test.dart: switching provider after an error does not crash | Same as #443. |
| [#573](https://github.com/bluefireteam/photo_view/issues/573) | [BUG] Hero animation breaks when source image fails (CachedNetworkImage / errorBuilder) | not yet | Not done | - | Not investigated yet. |

## Extra problems found while testing

| Problem | Reproduced | Status | Test | Note |
|---|---|---|---|---|
| Pinch zoom drifts when the viewer is not at the screen origin (global focal point mixed with a local origin) | yes | Fixed (verified) | gesture_repro_test.dart: REPRO pinch zoom keeps the focal point fixed | Failed before: point moved 23 px. Now uses the local focal point. Related to #116 (panning out of sync while zooming), not proven to be the same bug. |
| Wheel / keyboard zoom (PR #571 engine) pivots around the viewport centre even when basePosition is not centered | yes | Fixed (verified) | desktop_input_test.dart: wheel zoom keeps the cursor point fixed, basePosition topLeft / bottomRight | Failed before: point moved from (75, 75) to (57, 93). Engine now takes basePosition. |
| PhotoViewComputedScale ignored the multiplier in ==, so `contained * 2 == contained` | by reading the code (test not run on the old code) | Fixed (verified) | computed_scale_test.dart: multiplier is part of equality | Boundary recalculation could be skipped when only the multiplier changed. |
| Gallery with pageGap crashed with "Null check operator used on a null value" on the first frame (PR #574, `actualPage` used `page!`) | yes | Fixed (verified) | gallery_options_test.dart (both tests threw before the fix) | Same error text as upstream null-check issues #443/#511/#570, but a different spot; those are not proven to be this one. |
| Gallery page gap math used the page index, wrong in loop mode | n/a | Related change, not proven | none | Switched to the virtual page index. No loop+gap test yet, so not claimed as verified. |
