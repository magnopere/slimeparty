# Changelog

Version numbers usually increase by 0.1 when a day's changes are pushed to GitHub; quick follow-up batches may use an intermediate number.

## 0.6 — 2026-12-25

- Reduced stream output CPU use: RGBA frames are copied directly, scaling uses a precomputed table, frame buffers are reused, and only the newest pending frame is kept.
- Control panel value updates no longer rebuild lists and dropdowns on every change.
- Config saves are debounced by 0.2 seconds and flushed on exit.

## 0.5 — 2026-12-22

- Added direct Linux stream output over PipeWire: a transparent stage-only source for OBS, with stream settings in the new Output tab.
- Added the Cosmetics tab: hats and accessories lists, preview, and import of custom images.
- Added the superpowered buff: bigger, faster, gold outline, afterimages, repelling impulse field, name-tag icon, and a flash when 10 seconds remain.
- Added reusable radial impulse fields that push characters, balls, and boxes.
- Character previews now mirror the character's live expression.
- Added the `run.sh` launcher.

## 0.42 — 2026-12-21

- Added the Background tab: solid colors, animated sky/space environments, and custom images with centered fill or stretch.
- Added the Interface tab: windowed, full-screen, and borderless full-screen modes plus manual window sizing; these settings are session-only.
- Added in-stage control panel and conductor panels, mirrored in real time with the detached windows.
- New startup flow: stage-only launch with a welcome splash, a shipped `default.json` config (Slimey on clouds), and a 1280×720 default stage.
- Control panel cleanup: Name tags moved to Global, top bar and Hide button removed, Hide (F1) hint, tab divider, and checkbox hover fix.
- Refreshed context menu labels, detached window titles, and documentation screenshots.

## 0.4 — 2026-12-21

- Custom sprite hat/accessory attachment positioning and scaling.
- Global config import/export with full character snapshots.
- Per-character schema import/export in the Characters tab.
- Scrollable character list and live square character preview.
- Renamed to Slime Party; added app icon, docs, and screenshots.
- About panel lists the latest changes below the blue panel with larger text.

## 0.3 — 2026-12-20

- Initial version baseline.
