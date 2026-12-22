# Changelog

## Web edition (code complete on 2026-12-22)

Changes since the released phone version (tag `baseline-store`).

### Added
- Web build that runs in a desktop browser
- Keyboard and gamepad control on every screen, with focus highlights and key hints
- Keyboard and gamepad movement during play. Mouse drag still works
- Shortcuts: Esc or P to pause, F or Tab for AUTO, 1–3 to pick an upgrade
- Smoke tests, a seeded automatic run and `tools/check.cmd`
- Credits screen on the title, with the version (replaces the V0.1 label)

### Changed
- Engine updated from Godot 4.6 to 4.7.1, with the Compatibility renderer
- The portrait screen is centered on wide monitors
- The first launch is in English
- AUTO is available from the start
- CONTINUE works once per run and SHUFFLE once per level-up, without ads
- Music is stored as MP3 to shorten the Web download

### Removed
- Rewarded ads and the AdMob add-on
- An unused 7.6 MB image

### Fixed
- QUIT called a music function that did not exist
- Pause menu buttons ignored the mouse (introduced and fixed during this update)
- The ship kept following the mouse after pausing in the middle of a drag
