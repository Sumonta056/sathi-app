# Sathi roadmap

Use the `/roadmap` skill to see the next step and to update this file. Each phase runs the `/feature` loop. Tick a box only when its tests pass. When a phase is merged to `main`, move it to the Done table in 1 row and put its open items in Open checks.

Status: `[ ]` to do, `[~]` in progress, `[x]` done.

## Next

No phase is in progress. Pick the next item from Open checks or Later, or add a new phase here.

## Open checks

Work that is merged to `main` but not checked by hand or shown on the website.

- [ ] User: `./scripts/perf.sh --windows` in Terminal on the current `main` (open since phase 7)
- [ ] `./scripts/perf.sh` on the installed `main` build (open since phase 17)
- [ ] `ui-verifier` visual check against the Sathi design canvas, after its artboards are drawn
- [ ] Hand test, activity tracker: real `EKEventStoreChanged`, `ical://ekevent` link, manual merge with real calendar events
- [ ] Hand test, main window: strip drag and zoom across displays, tile then move, prompt drag across displays
- [ ] Hand test, To-dos: install, link click, board drag
- [ ] Hand test, Calendar page and Dashboard: screenshots at 1440 and 800 px wide
- [ ] Website (`/sathi-website`): gym, days off, quick reminder, breathing, activity tracker, main window, To-dos, Dashboard, Do now. The Calendar page waits until it is not experimental.
- [ ] Push `main` to `origin`

## Done

| Phase | Merged | What | Spec |
|---|---|---|---|
| 0–7 | 2026-10-25 (v2.0) | Habit-agnostic core, file storage, Shanti, reports and export, Night UI redesign, Claude setup, tolerant decoding | `docs/specs/` |
| 8 | 2026-10-27 | Gym (Shokti) | `docs/specs/phase-1-gym-shokti-design.md` |
| 9 | 2026-10-27 | Days off | rules only |
| — | 2026-10-27 | Strict level for every buddy, snooze limit | rules only |
| 10 | 2026-10-28 | Reading list | `docs/specs/phase-10-reading-list.md` |
| 11 | 2026-10-28 | 10 PM day summary | `docs/specs/phase-11-day-summary.md` |
| 12 | 2026-10-30 | Quick reminder | `docs/specs/phase-12-quick-reminder.md` |
| 13 | 2026-11-04 (v3.0.0) | Time blocks | `docs/specs/phase-13-time-blocks.md` |
| 14 | 2026-11-04 | Menu glance list | `docs/specs/phase-14-menu-glance-list.md` |
| 15 | 2026-11-07 | Breathing redesign, Figtree in the breathing card | `docs/specs/phase-15-breathing.md` |
| 16 | 2026-11-07 | Gym minutes goal | `docs/specs/phase-16-gym-minutes.md` |
| — | 2026-11-08 | Goal met stops every buddy for the day | rules only |
| 17 | 2026-11-12 | Daily activity tracker, popup redesign | `docs/specs/phase-17-activity-tracker.md`, `phase-17-popup-redesign.md` |
| 18–20 | 2026-11-12 | Main window, quick panel, one activity prompt, ranges, window v2, Activities polish | `docs/specs/phase-18-app-window.md`, `phase-19-window-v2.md`, `phase-20-activities-polish.md` |
| 21 | 2026-11-14 | Calendar page and manual merge | `docs/specs/phase-21-calendar-page.md` |
| 22 | 2026-11-15 | Main window fit, narrow layout, prompt fix | `docs/specs/phase-22-window-fit.md` |
| 23 | 2026-11-15 | To-dos (Apple Reminders), later polish | `docs/specs/phase-23-todos.md` |
| 24 | 2026-11-18 | Calendar Week H2, event pop-up comes first | `docs/specs/phase-24-calendar-h2.md` |
| 25 | 2026-11-19 | Calendar Day and Week, Plan \| Actual | `docs/specs/phase-25-calendar-plan-actual.md` |
| 26 | 2026-11-19 | Dashboard (Today + Reports) | `docs/specs/phase-26-dashboard.md` |
| — | 2026-11-20 | To-dos board, Do now, 16 tracker categories, Away switch in Edit activity | rules only |

## Later

- Remove time blocks; the activity tracker replaces them (decision 2026-11-09). Move saved time block data into the activity log, or keep it readable (`.claude/rules/storage.md`)
- Days off: a lock or Nudgy bubble that shows at 23:58 stays after midnight into a day off (only a settings change closes it, rule 11). Close it at the first tick of a new day if users notice
- 6b: `RawJSON` stores numbers as `Double`; integers above 2^53 and `-0.0` are not written back exactly
- 6b: a written month file lists known events first, then unknown events (not sorted by date; Sathi sorts on read)
- 6b: each month file is decoded twice and each event encoded once more (about 3–4 ms for a few hundred events)
- Phase 6: `schemaVersion` is written but never read. The first schema bump must add a version check in `JSONFiles.load`
- 5f: `BreatheView` reads the breathing style live; a style change mid-session jumps the phase (store it at session start)
- 5d: `goalText(.water)` uses `Int(dailyGoalGlasses)`; a fractional goal reads "of 7" next to 8 drops
- 5e review: `EngineHarness` takes no calendar, so `Engine.comesBackText` time-zone use is not proven by a test
- 5e review: a reading style change during the 4.5 s celebration can put the legacy card in a corner panel (store the style in `Celebration`)
- 5e review: `snooze()` reads `usesCorner` at snooze time, not at show time (style changed while the invite is open → no note)
- 5e review: `UIController` stored panels are `internal` so its extensions can use them
- 5h: measure the 5d/5e SwiftUI animations (water bob, spark, 5-min `IgnoreBar` scale) on the installed build; SwiftUI may drive them per frame on the main thread
- Streak memory/history split assumes the clock never goes back across a month after launch (store the oldest loaded window)
- `windowStart` uses the system calendar; use the Gregorian calendar to match storage
- Menu subtitle uses the published `now` while the streak uses `clock.now` (cosmetic, one minute after midnight)
- `percentOfGoal` rounds 99.5 up to 100 (product choice)
- 5h: bring export back without the `NSSavePanel` wakeup cost (for example, save to ~/Downloads and show the file in Finder)
- 5h: memory stays ~23 MB higher after the first SwiftUI window (helper process is the only fix)
- 5g: a stored selection of an off habit comes back when the habit is turned on again
- A settings change during a pause moves a missed clock slot to the next slot (rule 5). Confirm with the user or add a test
- Independent buddies: two centered panels (focus reading session, breathing session, centered celebration) sit on top of each other
- Independent buddies: animations keep running in panels hidden behind the water lock; pause on window occlusion, then run perf with 3 reminders and a session open
- Independent buddies: the corner stack has no lower bound on short screens (clamp or add a second column)
- `BreathingPattern.step` crashes on an infinite elapsed time (no app path reaches it)
- Enforce whole-second times in the types: `HistoryEvent.date` setter private, `LiveState` time writes through cutting setters
- Migration re-run after a failed first history write: merge v1 `streakReset` into an existing `state.json` instead of skipping it
- Timestamped `.corrupt` names, so a second quarantine keeps the first copy
- Morning dew (light) theme and Follow macOS
- Real Stretch, Eye break, Walk, Posture modules
- `BuddySwitch` reads as a "selected button" in VoiceOver; `accessibilityRepresentation { Toggle }` breaks ViewInspector lookups (needs a test helper change)
- "Stay quiet in meetings": pause while camera, mic, or a full-screen app is on (needs a new Core port)

## Decisions

| Date | Decision |
|---|---|
| 2026-10-24 | Storage: monthly JSON files in Application Support. History kept forever. |
| 2026-10-24 | Theme: Night only first. |
| 2026-10-24 | "Add a buddy" shows coming-soon cards. |
| 2026-10-24 | `HabitID` stays an enum. Each habit's logic lives in a `HabitRules` module. |
| 2026-10-24 | RAM keeps the last 3 months of events, so streaks and week views work across a month boundary. |
| 2026-10-24 | Each phase runs through subagents: test-writer, implementer, code-reviewer. |
| 2026-10-24 | Meditation is off by default, so an update never starts a reminder the user did not ask for. |
| 2026-10-24 | `faint` is #7784A0 (canvas #6F7C97 fails 4.5:1). Never on a card. |
| 2026-10-24 | Phase 1 fix: a schedule change just after 00:00 counts the new day, not yesterday. |
| 2026-10-25 | 5b: reading weekdays (all on by default) and `reminderStyle` (corner default) added to Core. Water interval chips 30/60/90/120. "Quiet in meetings" shows a disabled "Soon" switch. |
| 2026-10-25 | 5c: header streak = best current streak of enabled habits. "Rest of day" pause ends at midnight. |
| 2026-10-25 | Review 5a–5c: a settings change that moves a due time into the future cancels the queued or snoozed reminder. "Rest of day" skips slots missed during the pause. |
| 2026-10-25 | 5h: the Reports Export menu is removed (save panel wakeups). Memory budget: < 40 MB fresh idle, < 50 MB after a window. Swift Charts stays. |
| 2026-10-25 | Fix: on macOS 27 every reminder panel was 0×0 (`NSHostingView.fittingSize` after `sizingOptions = []`), so no reminder was visible. Buddies are now independent: each has its own reminder, snooze, ignore timer, and session; no queue. Corner panels stack top-right on the display with the mouse. |
| 2026-10-27 | Every buddy may use Gentle, Nudgy, or Strict, and each keeps its own level. At Strict any buddy locks after 2 snoozes. Each buddy has a "Show a close button" switch, on by default; a close is a normal snooze. |
| 2026-11-07 | Font: SF Rounded (system) on every screen. Figtree (bundled, `Figtree-Variable.ttf`, OFL) only in the breathing card. |
| 2026-11-09 | Daily activity tracker (phase 17): separate from time blocks first, replaces them later. Two work logs that do not know about each other give 2 half pictures of 1 day; the tracker ships first so the user keeps a working tool. While a time block runs, the tracker does not ask, and its log shows the block as a read-only activity. Off by default. Prompts never go away by themselves. Scheduled prompts sit in the corner and never take the keyboard; the center panel opens only from the shortcut, the menu, or after Away. Raw activities are saved per month; reports are built on demand. |
| 2026-11-11 | Phase 18: one main window replaces the Settings and Reports windows; Dock icon only while it is open; the menu panel becomes a short quick panel; the 5 tracker prompts become 1 activity prompt; Reports and Activities get Day / Week / Month ranges with compare. No saved-data change. |
| 2026-11-15 | Phase 22: the Main window relies on macOS tiling (no own snap); pages use a narrow layout below 900 px wide. The activity prompt has one size, 1040×720, with no scroll, and a native drag. No saved-data change. |
| 2026-11-18 | Phase 24: calendar events come first; an event ask shows on top of other tracker pop-ups and during busy states, and only Away and a lock make it wait. The Calendar Week side panel has its own saved choice (`sidePanelShownWeek`, default hidden). The hour height is 60 pt in all views. |
| 2026-11-19 | Phase 26: Today and Reports become 1 Dashboard page with one Day / Week / Month switch; sidebar Dashboard, Activities, PLAN (To-dos, Calendar). No saved-data change. |
