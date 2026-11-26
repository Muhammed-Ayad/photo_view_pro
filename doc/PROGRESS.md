# Build progress and hand-off notes

Local clone: `/tmp/photo_view`, branch `pro` (pushed to `main` of the private repo
`Muhammed-Ayad/photo_view_pro` with an SSH deploy key, no remote edits:
`GIT_SSH_COMMAND='ssh -i ~/.ssh/pvpro_deploy -o IdentitiesOnly=yes' git push git@github.com:Muhammed-Ayad/photo_view_pro.git pro:main`).
SDKs: `$HOME/sdk/flutter` (3.50.1), `$HOME/sdks/{3.10.6,3.19.6,3.27.4}/flutter`.
Run all versions: `tool/local_matrix.sh <version|current>` (copies lib/test to /tmp/mv_<v>).

## Done
- Merged upstream PRs #575 #572 #574 #568 #571 (authors kept).
- Fixed: pinch focal drift, double tap to tapped point (both with failing tests first).
- Added: `enableDoubleTap`, gallery `loop`, wheel zoom (`wheelAction`), keyboard
  (+ - 0, arrows; gallery arrows), `onScaleStart/Update`, `controller.localToChild`,
  `fitWidth/fitHeight/original/resolve`, gallery passes the new options.
- Fixed a pageGap null-check crash (found by a test) and an engine pivot bug with basePosition.
- Removed the Material dependency (widgets-only loading and error widgets).
- Package renamed `photo_view_pro`; own README/LICENSE (both copyright lines), no funding links.
- Tests: 41, passing on Flutter 3.10.6, 3.19.6, 3.27.4 and 3.50.1. Analyzer clean.
- Example app builds for web (headless Chrome renders it); has a pro features screen.
- CI workflow with the version matrix (`.github/workflows/ci.yml`, not yet run on GitHub).

## To do
- Double-tap-and-drag zoom (#425, #434).
- Engine pivot assumes `basePosition` is the centre (wheel zoom when basePosition differs): reproduce first.
- More tests for #571 (drag pan, trackpad pinch) - cursor, gap and loadingBuilder tests are done.
- Reproduce and triage the remaining ~80 issues in `doc/VERIFICATION.md`
  (edit `tool/verification_status.py`, run `python3 tool/gen_verification.py`).
- Review forks (photo_view_plus, extended_image, photo_zoom) for fixes to carry over.
- README and CHANGELOG are written (update as features land); still: `example/README.md`, screenshots, API doc comments for new members.
- Run the example on Linux desktop / Android build if possible; pana-style check (docs, example, platforms).
- Do NOT publish to pub.dev. Do NOT post on the original repo. Repo stays private.

## Update 6:55 PM
- Added onLongPress (PhotoView + gallery) and containedNoScaleUp, with tests. 62 tests pass on Flutter 3.10.6, 3.19.6, 3.27.4 and current. Pushed.
- Next: double-tap-and-drag zoom (#425, #434, needs a custom recognizer), trackpad tests for #571, more issue triage (#519, #403, #381, #192, #525, #422), example/README, API doc comments, README test count.

## Update 7:55 PM
- Fixed #519 (rotated pan bounds) and #403 (clipBehavior). 67 tests, matrix green on 4 SDKs. Triage notes for #381, #192 (need device), #422 (not implemented). Next: #525, #425/#434, #422, more issues.

## Update 8:45 PM
- Added double tap + drag zoom (#425 #434), 78 tests, matrix green on all 4 SDKs. Remaining: #422 over-drag, #525, more triage, pana-style check, CI on GitHub (workflow exists, needs Actions run; private repo).

## Update 9:05 PM
- docs/ renamed to doc/ (pub layout). .pubignore keeps PROGRESS/ANNOUNCEMENT/tool out of the package. `flutter pub publish --dry-run`: 0 warnings (archive 15 MB because of example/assets/neat.gif, 10 MB; consider shrinking before publishing).
- public_member_api_docs lint: ~218 hits, mostly internal src files. Document the exported API (photo_view.dart, photo_view_gallery.dart, controller classes) if time allows.
- CI workflow not verified on GitHub (private repo, no Actions access with the deploy key).
- Still open: #422 over-drag, more triage.

## Update 9:20 PM
- Added resetOnRelease (#486), triage #116, #525. 81 tests, matrix green on 4 SDKs.

## Update 10:30 PM
- Fixed #346 (mouse swipe in gallery), #279 (gallery edge detection with non-centered basePosition). Example gif shrunk 10.6 MB to 2.4 MB (package archive now ~7 MB). 85 tests; matrix green on 4 SDKs.

## Final state (Thu Nov 26, 11 PM)
- 87 tests; analyze clean; matrix green on Flutter 3.10.6, 3.19.6, 3.27.4, current (last full 4-SDK run at 85 tests; 3 later commits only add tests/docs).
- Fixed with failing test first: #519, #403, #279, #346 and earlier pinch drift, double-tap point, engine pivot, gallery pageGap crash.
- Features with tests: double tap + drag zoom (#425 #434), resetOnRelease (#486), onLongPress, containedNoScaleUp, fitWidth/fitHeight, loop, wheelAction, keyboard, clipBehavior.
- Triaged not reproduced: #395. Not done: #422 over-drag/bounce, #381/#192/#525 (need device), most other open issues untriaged, CI never run on GitHub, no real-device/browser test.
- Before publishing: decide announcement (doc/ANNOUNCEMENT_DRAFT.md), run `flutter pub publish --dry-run`, consider gallery-level resetOnRelease.

- #422 over-drag: deliberately not started. Needs a rubber-band clamp in onScaleUpdate, a bounce-back animation in onScaleEnd, an option plumbed through 5 files, and careful interaction with gallery paging. Do it as one focused task with tests for gallery paging at the edges.
