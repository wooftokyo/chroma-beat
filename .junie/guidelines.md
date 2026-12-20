# Guidelines for AI agents working on Chroma Beat (hackathon update)

This file is read by Junie (the JetBrains AI agent in Rider) before every task.

## Project
- Chroma Beat is an existing, released vertical shooter (Godot, GDScript). This repository updates it for the Cloud9 x JetBrains: Sky's The Limit Hackathon 2026 (Category 3, Event Mini Game). The commit tagged `baseline-store` is the released version before the hackathon period; every later commit is part of the update.
- Godot 4.7.1, GDScript only. The screen stays portrait, 720x1280. Do not change this unless the task says so.
- WORKLOG.md is the work log. Read it before starting. The task file in `.junie/` is the instruction for the current task.
- This is an existing game. Change only what the task asks for. Do not rewrite, rename or reformat code that the task does not touch. Keep the existing Japanese code comments.
- Screen text goes through the translation files (`translations/texts.csv` and the `tr()` calls). When you add screen text, add a row with at least English, and fill the other languages with the English text if you do not have a translation.
- Do not add image, sound or font files, external assets, plugins or libraries unless the task says so. Do not remove existing ones unless the task says so.
- Never write ad unit IDs, API keys, passwords, signing keys or other secrets into any file. The AdMob ID strings in `scripts/autoload/ad_manager.gd` were blanked on purpose; leave them empty.
- Do not use names, logos, characters or shapes from other companies' games, films or brands.
- Keep typed arrays explicit: do not return the result of `.map()` or `.filter()` from a function declared with a typed array. Build the typed array with `append` instead.

## Commands
Run all checks with one command from the project folder:
`tools\check.cmd`
It imports the assets, then runs the smoke tests, the autoplay and the Web export in that order, stops at the first failure, and prints `CHECK ALL PASSED` at the end. Use it instead of running Godot several times, so that only one command needs approval.
A step also fails when its output has a `SCRIPT ERROR` or `ERROR:` line, when the smoke tests do not end with `SMOKE TESTS failures=0`, or when the autoplay does not reach `AUTOTEST DONE`. `--quit-after` stops Godot if a script error keeps it from quitting. Logs are written to `export\check\`. If a new feature makes the autoplay much longer, raise its `--quit-after` value and say so in WORKLOG.md.

If you need to run one step alone, the Godot executable is
`C:\tools\godot\4.7.1\Godot_v4.7.1-stable_win64_console.exe`
(run it only; do not open or read anything else in that folder):
- Smoke tests: `--headless --path . res://tests/smoke.tscn` -> the last line must be `SMOKE TESTS failures=0`
- Autoplay: `--headless --path . -- --autotest` -> must end with `AUTOTEST DONE`
- Web export: `--headless --path . --export-release "Web" export/web/index.html` -> must finish without errors

## Processes
- If a Godot process that you started yourself does not end, stop only that process. Before asking for permission, show its name and process ID (PID). Never stop other processes.

## Rules
- Work only inside this project folder. Do not open other folders on this computer.
- No installs, downloads, network access, sending anything outside this computer, git push, or options that disable hooks.
- Do not add features the task does not ask for.
- Do not delete, skip or weaken existing tests unless the task says so. If the task changes a behavior that an existing test checks, update that test and write which test and why in WORKLOG.md.
- Commit locally once per task. Never commit `.idea/` or `export/`. End the commit message with
  `Agent: Junie (<model name shown in Junie>) in JetBrains Rider 2026.3.1`.
- Copy the full task text and the result lines of the checks into WORKLOG.md.
- If you are close to a usage limit, stop without deleting your changes and report how far you got.
- At the end, report the changed files, the test output, the commit hash, and anything you could not do.
