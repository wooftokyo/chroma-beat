# How Junie in JetBrains Rider moved a phone game into the browser

## Who did what

| Role | Who | What they did |
|---|---|---|
| Implementer | Junie in JetBrains Rider 2026.3.1 (model shown as gpt-6-luna) | Wrote the hackathon game code and tests, ran the checks, committed |
| Reviewer | AIs from model families other than Junie's | Wrote the task files, read each diff, ran the build and reported what failed |
| Operator | An AI agent working for the human lead | Started each Junie session in Rider and approved its commands |
| Human lead | A developer at woof inc. | Chose the project and scope, played the build, decided what to fix |

## The loop

1. The reviewer writes one task file, such as `.junie/C3.md`, and commits it.
2. Junie gets one line: read that file and follow it. `.junie/guidelines.md` holds the rules that apply to every task.
3. Junie writes the code, runs `tools\check.cmd`, records the result in `WORKLOG.md` and commits with an `Agent:` line.
4. The reviewer runs that commit, including the Web build in a real browser, and writes the next task from what it finds.

## Timeline (JST)

| When | Commit | What |
|---|---|---|
| 12-20 10:22 | `435a320` | Released phone version imported, tagged `baseline-store` |
| 12-20 11:17 | `76081c7` (Junie) | C1: Godot 4.7.1, Web export, MP3 music, smoke tests, automatic run |
| 12-20 18:40 | `8df0b44` (Junie) | C2: ads and the ad SDK removed, centered screen, English first |
| 12-20 23:14 | `7787099` (Junie) | C3: keyboard, mouse and gamepad on every screen |
| 12-21 01:00 | | A person plays the C3 build and finds the pause menu bug |
| 12-21 19:34 | `8aa11ef` (Junie) | C3b: pause menu fix, drag fix, stable check |
| 12-22 15:29 | `939b4cb` (Junie) | C7: credits screen |

Commit hashes in this file are from this public repository. `WORKLOG.md` and the task files quote the hashes of the private working repository; the table in the English summary at the top of `WORKLOG.md` maps one to the other. The public history has the same commits, dates and `Agent:` lines. Only the names of people, machines and an unrelated folder path were replaced, and the reviewer AIs' model names were left out. An unused image made with Gemini, which sat in the phone version's project and was deleted in C2, was also removed from this history.

## What the loop caught

**The pause menu that ignored the mouse.** C3 added keyboard and gamepad control, and its tests passed. Then a person played the build in a browser and could not click any button in the pause menu. The reviewer replayed the same build in Chrome at 1920×1080 with mouse, keyboard and a simulated gamepad: 26 of 30 steps worked, and the four failures were all mouse clicks. The new key handling ended with a `return` that also stopped mouse events. The previous build did not have the problem. The next task named the cause and asked for mouse tests on the same menu. On the fixed build all 32 steps passed in Chrome and in Brave, and the five new tests fail when they run against the old code.

**A ship that would not let go.** While reproducing that bug, the reviewer pressed Esc in the middle of a mouse drag. After resuming, the ship kept following the mouse with no button held. That fix went into the same task.

**A check that passed once and then did not.** Junie reported `CHECK ALL PASSED` for C3. When the reviewer repeated the automatic run five times on the same PC, it failed five times at exit because audio was still shutting down. The code waited 60 frames, but at fast-forward 60 frames pass almost instantly. With a one-second real-time wait, ten runs out of ten passed.

## What we would tell another team

- Give Junie the cause and the limits, not only the symptom. `.junie/C3b.md` lists the only four files it may change.
- One check command means one approval in Rider. Junie sessions stopped several times waiting for someone to approve a command.
- Repeat a passing check before you trust it.
- Have a person play the build. A few minutes of play found what the automated tests did not.

## Time and cost

- From the import to the C3 commit: about 13 hours on 2026-12-20, including waiting for approvals.
- Human hours and AI cost: not measured

## Evidence in this repository

- `.junie/`: the guidelines and every task file
- `WORKLOG.md`: tasks, reports and test results (Japanese)
- `git log`: the `Agent:` line on each Junie commit
