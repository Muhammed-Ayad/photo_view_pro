"""Status of every upstream issue in photo_view_pro.

Fields: reproduced (yes / no / n/a), status, test, note.
status values:
  fixed         fixed here, and a test proves it
  feature       requested feature implemented here, and a test proves it
  merged        fixed upstream by a PR merged here; no test of ours proves it yet
  mitigated     related change merged, root cause not reproduced
  question      a how-to question: answered in the docs, nothing to fix
  open          not investigated yet or not done
Only 'fixed' and 'feature' may be read as verified.
"""
STATUS = {
 82:  ('yes','fixed','gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point','Double tap now zooms to the tapped point. Failed before (position 0, expected -100).'),
 394: ('yes','fixed','gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point','Same fix as #82.'),
 538: ('yes','fixed','gesture_repro_test.dart: REPRO #82/#394/#538 double tap zooms toward the tapped point','Same fix as #82.'),
 507: ('not by us','merged','image_wrapper_test.dart: shows the loading builder when the provider changes','Upstream PR #575 (tests come from that PR).'),
 378: ('n/a','feature','gallery_loop_test.dart (3 tests)','`PhotoViewGallery(loop: true)`.'),
 481: ('n/a','feature','desktop_input_test.dart: wheel zooms in by default; wheel zoom keeps the point under the cursor fixed','`wheelAction: PhotoViewWheelAction.zoom` (default).'),
 535: ('no','mitigated','desktop_input_test.dart (wheel and keyboard tests)','Desktop wheel/keyboard input works in widget tests. Not tried on a real desktop yet.'),
 520: ('no','merged','none','Trackpad pinch handling comes from upstream PR #571. No test of ours yet.'),
 480: ('no','merged','none','Mouse drag panning comes from upstream PR #571 (desktop pointer handling). No test of ours yet.'),
 527: ('n/a','feature','desktop_input_test.dart: gallery arrow keys change page','`PhotoViewGallery(enableKeyboard: true)` (default).'),
 283: ('yes','feature','gesture_repro_test.dart: default tap delay / enableDoubleTap false','The 0.4 s tap delay is the double-tap window; `enableDoubleTap: false` removes it.'),
 559: ('n/a','feature','callbacks_and_coordinates_test.dart: onScaleStart and onScaleUpdate','`onScaleStart` / `onScaleUpdate` callbacks.'),
 90:  ('n/a','feature','callbacks_and_coordinates_test.dart: onScaleStart and onScaleUpdate','Same as #559.'),
 262: ('n/a','feature','callbacks_and_coordinates_test.dart: localToChild','`controller.localToChild(point)`.'),
 546: ('n/a','feature','callbacks_and_coordinates_test.dart: localToChild','`controller.localToChild(tap.localPosition)` gives the pixel in the image.'),
 550: ('n/a','feature','computed_scale_test.dart','`PhotoViewComputedScale.resolve(viewport, child)` returns the concrete scale.'),
 533: ('n/a','feature','computed_scale_test.dart','Added `fitWidth`, `fitHeight`, `original`.'),
 566: ('n/a','feature','computed_scale_test.dart: initialScale: fitWidth','`initialScale: PhotoViewComputedScale.fitWidth`.'),
 545: ('n/a','feature','computed_scale_test.dart: initialScale: fitWidth','Long images: use `fitWidth`.'),
 42:  ('n/a','feature','gallery_options_test.dart: pageGap shifts pages apart while swiping','Upstream PR #574 (`pageGap`) plus our crash fix (see extras).'),
 568: ('n/a','merged','none','Not an issue: upstream PR #568 merged (loadingBuilder per gallery page).'),
 443: ('no','mitigated','image_wrapper_test.dart: switching provider after an error does not crash','Null-check crash in image wrapper; PR #575 reworks the state. Not reproduced on the unmodified code yet, so not claimed fixed.'),
 570: ('no','mitigated','image_wrapper_test.dart: switching provider after an error does not crash','Same as #443.'),
 511: ('no','mitigated','image_wrapper_test.dart: switching provider after an error does not crash','Same as #443.'),
 516: ('n/a','question','issue_triage_test.dart: #516 documented default; #516/#540 custom scaleStateCycle','Default cycle is initial, covering, original size, initial. For a two-state toggle pass `scaleStateCycle`. Test shows it works.'),
 540: ('no','question','issue_triage_test.dart: #516/#540 custom scaleStateCycle is honored from any state','Not reproduced: a custom cycle works from the initial state and from the zoomed state in the test.'),
 85:  ('n/a','question','issue_triage_test.dart: #85 strictScale (2 tests)','Already supported by `strictScale: true` (upstream #537); test proves no overshoot, and that overshoot springs back without it.'),
 296: ('n/a','question','issue_triage_test.dart: #296 minScale == maxScale','Use `minScale == maxScale`, or `disableGestures: true`.'),
 523: ('no','open','issue_triage_test.dart: #523','Not reproduced: scale is non-null after the first frame. The request (non-nullable type) is an API change, not done.'),
 510: ('no','open','issue_triage2_test.dart: #510','Not reproduced: with `enableRotation: false` a twisting pinch gave rotation 0.0 (viewer inside a Stack). Reporter may use a different setup.'),
 485: ('yes','question','issue_triage2_test.dart: #485','Double tap resets rotation to 0. That is how the scale-state animation works. Not changed; tell us if you want to keep the rotation.'),
 216: ('no','open','issue_triage2_test.dart: #216','Not reproduced: a zoomed gallery page pans its image first and does not change page (tested with a touch drag). Real devices or fling may differ.'),
 548: ('n/a','feature','long_press_test.dart: onLongPress fires with the pressed position','`onLongPress` on PhotoView and gallery page options.'),
 358: ('no','question','long_press_test.dart','Use the built-in `onLongPress` instead of wrapping the gallery in a GestureDetector. The wrapping problem itself was not tested.'),
 220: ('no','question','long_press_test.dart','Same as #358: built-in `onLongPress`. The wrapping problem itself was not tested.'),
 566: ('n/a','feature','computed_scale_test.dart: initialScale fitWidth; long_press_test.dart: containedNoScaleUp','`fitWidth` fills the width; `containedNoScaleUp` never enlarges small images.'),
 519: ('yes','fixed','rotation_bounds_test.dart: rotated portrait child can be panned to its corners','Pan bounds now use the rotated bounding box of the child. Test failed before the fix (dx stuck at 0).'),
 381: ('no','open','none','Black background is a rendering report with no repro steps (2020, Flutter beta). Not reproducible in a widget test. Needs a device.'),
 192: ('no','open','none','Black screen at very high zoom is a GPU/engine rendering report. Not reproducible in a widget test. Capping maxScale is the likely workaround. Needs a device.'),
 422: ('n/a','open','none','Over-drag at the edges (bounce) not implemented.'),
 403: ('yes','fixed','clip_test.dart: zoomed content is clipped by default','PhotoView had no clip, so zoomed content painted over other widgets. New `clipBehavior` (default Clip.hardEdge). Test showed no ClipRect before. Visual overlap itself was not checked on a device.'),
 569: ('no','open','triage3_test.dart: pumpAndSettle with gallery','Not reproduced: pumpAndSettle finishes with a gallery of custom-child pages. Image-provider pages were not tried.'),
 410: ('no','open','triage3_test.dart: customChild updates','Not reproduced: a changed child shows up after pumpWidget.'),
 477: ('no','open','triage3_test.dart: scale state callback (single viewer only)','Not reproduced for a single viewer. The gallery page-change case was not tested.'),
 253: ('n/a','open','rotation_bounds_test.dart (same cause as #519)','Likely helped by the #519 fix. Not tested against the exact report.'),
 68: ('n/a','mitigated','triage4_test.dart: enablePanAlways / default clamp','Existing `enablePanAlways: true` turns clamping off (tested). No separate flag added.'),
 88: ('no','open','triage4_test.dart: tap inside customChild','Not reproduced: a GestureDetector inside customChild receives taps.'),
 425: ('yes','feature','double_tap_drag_test.dart: zoom in/out, focal point fixed, single drag still pans, off with enableDoubleTap: false','Double tap then drag: down zooms in, up zooms out. Built on pointer events. Enabled together with enableDoubleTap. Test failed before the change.'),
 434: ('yes','feature','double_tap_drag_test.dart','Same feature as #425.'),
 525: ('no','open','none','Crash/lag at max zoom inside ColorFiltered is a GPU memory report. Not reproducible in a widget test. Needs a device.'),
 116: ('no','open','triage5_test.dart: never faster than fingers','Not reproduced: two-finger pan moved 34 of 50 px (touch slop), never more than the fingers. Real-device feel not tested.'),
 486: ('yes','feature','reset_on_release_test.dart: resets when true, keeps zoom by default','New `resetOnRelease` on PhotoView (not on gallery page options yet).'),
 279: ('yes','fixed','gallery_baseposition_test.dart: pans first at the left edge, pages at the far edge','Edge detection used the wrong sign for non-centered basePosition, so the gallery paged instead of panning. Test failed before the fix (position stayed 0).'),
 346: ('yes','fixed','gallery_mouse_swipe_test.dart: mouse swipe changes page, mouse still pans zoomed page','Mouse drags were not scrolling the PageView (Flutter default) and the scale recognizer won the arena for a mouse. Fixed both. Test failed before the fix (page stayed 0). Real browser not tested.'),
 541: ('no','open','gallery_mouse_swipe_test.dart: touch swipe through 3 pages','Not reproduced with touch: three pages swipe fine in a widget test. Intermittent real-device failures not tested.'),
 383: ('no','open','gallery_mouse_swipe_test.dart: touch swipe through 3 pages','Not reproduced, same test as #541.'),
 313: ('no','open','gallery_resize_test.dart','Not reproduced: the gallery keeps page 2 when the size changes from portrait to landscape. Real rotation on a device not tested.'),
 509: ('n/a','question','gallery_zoom_test.dart','Use `PhotoViewGalleryPageOptions.customChild`; pinch zoom works (tested).'),
 395: ('no','open','double_tap_cycle_test.dart','Not reproduced: inside a PhotoViewGestureDetectorScope the double tap cycle goes 2.0, 4.0, 2.0, 4.0 (returns to start).'),
 263: ('n/a','open','none','Enhancement for cross-axis gesture arbitration with Dismissible. Not implemented.'),
}

# Problems found by us while testing (not open upstream issues).
EXTRA = [
 ('Pinch zoom drifts when the viewer is not at the screen origin (global focal point mixed with a local origin)', 'yes', 'fixed',
  'gesture_repro_test.dart: REPRO pinch zoom keeps the focal point fixed', 'Failed before: point moved 23 px. Now uses the local focal point. Related to #116 (panning out of sync while zooming), not proven to be the same bug.'),
 ('Wheel / keyboard zoom (PR #571 engine) pivots around the viewport centre even when basePosition is not centered', 'yes', 'fixed',
  'desktop_input_test.dart: wheel zoom keeps the cursor point fixed, basePosition topLeft / bottomRight', 'Failed before: point moved from (75, 75) to (57, 93). Engine now takes basePosition.'),
 ('PhotoViewComputedScale ignored the multiplier in ==, so `contained * 2 == contained`', 'by reading the code (test not run on the old code)', 'fixed',
  'computed_scale_test.dart: multiplier is part of equality', 'Boundary recalculation could be skipped when only the multiplier changed.'),
 ('Gallery with pageGap crashed with "Null check operator used on a null value" on the first frame (PR #574, `actualPage` used `page!`)', 'yes', 'fixed',
  'gallery_options_test.dart (both tests threw before the fix)', 'Same error text as upstream null-check issues #443/#511/#570, but a different spot; those are not proven to be this one.'),
 ('Gallery page gap math used the page index, wrong in loop mode', 'n/a', 'mitigated',
  'none', 'Switched to the virtual page index. No loop+gap test yet, so not claimed as verified.'),
]
