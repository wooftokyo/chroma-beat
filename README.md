# Chroma Beat (Web edition)

A vertical neon shooter that runs in a browser. Play with a keyboard, a mouse or a gamepad.

Entry for the Cloud9 x JetBrains: Sky's The Limit Hackathon 2026, Category 3 (Event Mini Game).

- Play in your browser: https://wooftokyo.itch.io/chroma-beat
- How we built it with Rider and Junie: [AI_SHOWCASE.md](AI_SHOWCASE.md)

| Before: the phone version (store screenshot) | After: the Web edition in a desktop browser |
|---|---|
| <img src="docs/phone-version.png" alt="Chroma Beat on a phone" height="360"> | <img src="docs/web-edition.png" alt="Chroma Beat in a desktop browser" height="360"> |

## What changed during the hackathon

Chroma Beat was released as a phone game before the hackathon. The commit tagged `baseline-store` is that version, with ad unit IDs blanked. Everything after it was made during the hackathon period.

- Runs in a desktop browser (Godot 4.7.1, Compatibility renderer, single-threaded Web export)
- Keyboard, mouse and gamepad control on every screen, with focus highlights and key hints
- Ads and the ad SDK removed. AUTO is free from the start, SHUFFLE works once per level-up and CONTINUE once per run
- The portrait screen is centered on wide monitors
- English on first launch
- Smoke tests, a seeded automatic run and a one-command check

To see the changes yourself:

```sh
git diff --stat baseline-store HEAD
```

At the C7 commit (`939b4cb`, the last code change), `scripts/` shows 22 files changed, 893 insertions and 329 deletions. The full list is in [CHANGELOG.md](CHANGELOG.md).

## Controls

| Action | Keyboard | Mouse | Gamepad |
|---|---|---|---|
| Move | Arrow keys or WASD | Drag | Left stick or D-pad |
| Pause | Esc or P | Pause button, bottom right | Start |
| AUTO on/off | F or Tab | AUTO button, bottom left | Y |
| Pick an upgrade | 1–3, or arrows and Enter | Click a card | D-pad and A |
| Menus | Arrows or WASD, Enter or Space, Esc to go back | Click | D-pad or stick, A, B to go back |

The ship fires by itself.

## Run from source

1. Install Godot **4.7.1** (standard build).
2. Open `project.godot` and press **Play** (F5).

## Checks

On Windows, set the `GODOT` environment variable to your Godot 4.7.1 console executable (or edit the default path at the top of `tools\check.cmd`), then run it from the project folder. It imports the assets, runs the smoke tests and a 120-second automatic run, and exports the Web build. It prints `CHECK ALL PASSED` at the end.

To run one step at a time on any system:

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 6000 res://tests/smoke.tscn               # SMOKE TESTS failures=0
godot --headless --path . --fixed-fps 60 --quit-after 40000 -- --autotest        # AUTOTEST DONE
godot --headless --path . --export-release "Web" export/web/index.html
```

The Web export needs the Godot 4.7.1 export templates and an existing `export/web/` folder. Serve that folder with any static web server, for example `python3 -m http.server`.

## Project layout

| Path | Contents |
|---|---|
| `scenes/`, `scripts/` | The game |
| `scripts/input_util.gd` | Shared keyboard and gamepad handling for menus |
| `translations/` | On-screen text |
| `tests/` | Smoke tests |
| `tools/check.cmd` | The one-command check |
| `.junie/` | The guidelines and every task given to Junie |
| `WORKLOG.md` | Work log in Japanese, with an English summary at the top: tasks, commits and test results |

## Credits

- Music: rights held by woof inc. The three tracks (New Orbit Startup, Pixel Drift Armada, Final Wave – Space Invader Boss) were made with Suno on a paid plan, not composed or recorded by hand
- Font: Noto Sans CJK SC, © 2014–2021 Adobe, SIL Open Font License 1.1
- Engine: Godot Engine, MIT License
- Images (logos, splash, icon): made in-house by woof inc. for the released game, without generative AI

## License

The source code is under the MIT License, see [LICENSE](LICENSE).

The music, logos and images in `assets/` are not covered by the MIT License. They are included so the game can be built and played. All rights are reserved by woof inc. Please do not reuse them in other projects.
Third-party licenses are in [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
