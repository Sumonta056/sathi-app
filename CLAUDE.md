# Sathi

Sathi is a macOS menu bar app (macOS 13+, Swift 5.9 tools, SwiftUI + AppKit). Four buddies remind the user to drink water (Fota), read (Boi), meditate (Shanti), and go to the gym (Shokti). The app also has a Dashboard, an activity tracker, a Calendar page, To-dos (Apple Reminders), quick reminders, time blocks, and a 10 PM day summary.

Sources of truth: the code, `.claude/rules/business-logic.md` (rules), `docs/PRODUCT.md` (what each screen and feature does; read it before you change user-visible behaviour), and the Sathi design canvas https://claude.ai/artifact/1WKcjNjcM5UwAjwNgKKgii (how each screen looks).

`docs/specs/` holds the plans of past phases. They are history: not a source of truth and not guidelines. Where a spec and the sources above differ, the sources win.

## Commands

| Task | Command |
|---|---|
| Build (debug) | `swift build` |
| Run all tests | `./scripts/test.sh` |
| Run one target or suite | `./scripts/test.sh SathiCoreTests` or `./scripts/test.sh EngineFlowTests` (type name, not the `@Suite` title) |
| Lint and file-size check | `./scripts/lint.sh` (add `--fix` to auto-format) |
| Build, install, open | `./build.sh --install` |
| Performance budget | `./scripts/perf.sh` (needs the app running) |
| Memory leak check over windows | `./scripts/perf.sh --windows` (user runs it in Terminal) |
| Make a DMG installer | `./scripts/make-dmg.sh` → `build/Sathi-<version>.dmg` and `build/Sathi.dmg`. Copy to the project root. `*.dmg` is git-ignored. |
| Website screenshots | `SATHI_SHOTS="$PWD/site/screenshots" swift test --filter WebsiteShots` |
| Check the website files | `./scripts/check-site.sh` |

## Module map

Dependency direction: `Sathi → SathiUI → SathiCore`. Never the other way.

```
Sources/
  SathiCore/       Foundation only. All logic. Fully unit-tested.
    Models/          Saved and live data shapes (Prefs, LiveState, HistoryEvent, DayKey)
    Habits/          HabitRules (core goal-met rule in nextDue), day clock, days off; one folder per habit
    Engine/          Engine split into +Feature extensions; the single owner of app state
    Scheduling/      EscalationPolicy (bubble → lock), TickPlanner (next timer delay)
    Stats/           Daily totals, streaks, report and range builders, dashboard score
    Tracker/         Activities, Away, prompts; pure rules in Rules/, calendar rules in Calendar/
    CalendarPage/    Calendar page data and the Plan | Actual layout math
    Todos/           To-do models, page model, board column layout
    Today/ Quick/ TimeBlock/   Feature models for the Dashboard Day, quick reminders, time blocks
    Formatting/      All user-facing text: Fmt and Copywriter (+Feature)
    Constants/       Timing, Limits, StorageKeys, sound file names
    Ports/           Protocols to the outside (Clock, stores, presenter, calendar, todos)
    Storage/         JSON file stores, month files, LegacyMigrator
    Export/          CSV and JSON backup exporters
  SathiUI/         SwiftUI + AppKit. Views and windows only.
    Constants/       UIMetrics (+Feature), TimeSlots
    Theme/           NightPalette (Night tokens), Typography, button styles
    Components/      Shared views; TimeMenu is the 5-minute time chip grid for every time input
    Buddy/           Buddy drawings
    Features/        One folder per screen; Reports/ holds cards only (no page)
    Windows/         UIController (ReminderPresenter impl), WindowFit (pure fill and tiling rules), panels
    Platform/        Port implementations: EventKit, sound, voice, presence, hotkeys
  Sathi/           Executable. AppEnvironment is the composition root.
Tests/
  SathiTestSupport/  EngineHarness, FakeClock, in-memory stores, spies, fixtures
  SathiCoreTests/    Swift Testing unit tests for every Core module
  SathiUITests/      ViewInspector tests for views + engine interaction
docs/              PRODUCT.md, ROADMAP.md, specs/ (past phase plans, history only)
site/              GitHub Pages website
.github/workflows/ pages.yml (site/ change on main → Pages), release.yml (tag → DMG). No CI: checks run locally.
```

Data lives in `~/Library/Application Support/Sathi/`: `prefs.json`, `state.json`, `history/YYYY-MM.json`, `activities/YYYY-MM.json`, `activities/YYYY-MM.backup2.json` (one copy of a month made before the old-rows merge; an older `YYYY-MM.backup.json` from the first merge can also exist).

## Rules

Detailed rules live in `.claude/rules/`. They load when you touch matching files. The short version:

1. **No code comments** unless the user asks. SwiftLint enforces it (`no_comments`).
2. **One job per file. Max 200 lines per file.** `scripts/lint.sh` fails above 200. Split before you reach it.
3. **No magic numbers for behavior.** Durations go in `Constants/Timing.swift` or `UIMetrics.swift`. Ranges and thresholds go in `Constants/Limits.swift`. Storage keys go in `StorageKeys.swift`.
4. **SathiCore never imports AppKit or SwiftUI.** It talks to the outside through `Ports/`.
5. **Engine reads time only from `clock.now`.** Never `Date()` in Engine, Scheduling, or Stats.
6. **Use `package` access** for anything another target needs. Keep the rest `internal` or `private`.
7. **Performance budget:** idle CPU < 1%, memory footprint < 40 MB fresh and < 50 MB after a window, < 10 idle wakeups per minute. No repeating 1-second timers. Animations cap at 30 fps and pause when hidden.
8. **Tests first** for every behavior change. Use `EngineHarness` and fakes. No real waits.
9. **Business rules** live in `.claude/rules/business-logic.md`. Change that file before you change behavior.
10. **Storage:** never lose user data. Follow `.claude/rules/storage.md` and the `/data-migration` skill for any change to saved data.

## Workflow

- Use the `/feature` skill for every change: plan → approval → failing tests → code → checks → review.
- The plan lives in `docs/ROADMAP.md` (`/roadmap` skill).
- Work on a branch. `main` is protected by a hook.
- Commit on feature branches without asking. Ask before every `git push` and before every merge to `main`.

## Design

The Sathi design canvas (https://claude.ai/artifact/1WKcjNjcM5UwAjwNgKKgii) has 1 artboard for each screen and state.

- **Follow the app.** Each artboard shows the app as it renders today. Where the code and the render differ, the render wins (for example, buddy drawings use the `BuddyInk.swift` colours, not Night tokens).
- **New design:** change or add the artboard first and get approval (`/feature` step 2). Then change the code.
- **After the code ships:** update the artboard again so it matches the installed app. Check it against the app renders: `SATHI_SHOTS=<dir> swift test --filter WebsiteShots`.
- **Before you publish:** remove real names, personal links, and real company names from the artboards. The app's sidebar footer holds the author's name and links: use "Sathi <version>" and `#` links. Use made-up sample data.

## Gotchas

- After a merge, rebuild and install from `main` (`./build.sh --install`). A branch build leaves out features from parallel branches.
- ViewInspector tests do not catch layout bugs. Take a screenshot of the reinstalled app before you say a UI bug is fixed.

## Definition of done

1. `./scripts/test.sh` passes.
2. `./scripts/lint.sh` passes.
3. `swift build -c release` passes with no new warnings.
4. For UI, timer, or animation changes: `./build.sh --install` then `./scripts/perf.sh` passes. For window changes the user also runs `./scripts/perf.sh --windows` in Terminal.
5. README and this file are updated if commands, folders, or rules changed. `docs/PRODUCT.md` is updated if user-visible behaviour changed.
6. For user-visible changes: the website and its screenshots are updated (`/sathi-website`).
7. For user-visible changes: the screen's artboard on the design canvas matches the installed app.
