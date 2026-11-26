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
- Removed the Material dependency (widgets-only loading and error widgets).
- Package renamed `photo_view_pro`; own README/LICENSE (both copyright lines), no funding links.
- Tests: 34, passing on Flutter 3.10.6, 3.19.6, 3.27.4 and 3.50.1. Analyzer clean.
- Example app builds for web (headless Chrome renders it); has a pro features screen.
- CI workflow with the version matrix (`.github/workflows/ci.yml`, not yet run on GitHub).

## To do
- Double-tap-and-drag zoom (#425, #434).
- Engine pivot assumes `basePosition` is the centre (wheel zoom when basePosition differs): reproduce first.
- Tests for upstream PRs #571 (mouse hover/cursor), #574 (page gap), #568.
- Reproduce and triage the remaining ~80 issues in `docs/VERIFICATION.md`
  (edit `tool/verification_status.py`, run `python3 tool/gen_verification.py`).
- Review forks (photo_view_plus, extended_image, photo_zoom) for fixes to carry over.
- Full README (feature guide, every option, migration from photo_view), CHANGELOG entry,
  `example/README.md`, API doc comments for new members, screenshots.
- Run the example on Linux desktop / Android build if possible; pana-style check (docs, example, platforms).
- Do NOT publish to pub.dev. Do NOT post on the original repo. Repo stays private.
