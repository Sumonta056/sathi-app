# Calendar page: click popup (no hover card)

Status: plan approved by the user on 2026-11-21. Branch `feat/calendar-click-popup`.
Design: Sathi design canvas, artboard "Calendar, click popup (proposal)":
https://claude.ai/artifact/1WKcjNjcM5UwAjwNgKKgii#artboard-CalendarPopups (approved, version 22).

## Why

User reports on 2026-11-21:

1. Hover card and Edit event popover show at the same time on hover or click.
2. Edit event cannot change the date of the event (the date is plain `Text`, `CalendarEventPopover.swift:80`; `CalendarEventForm` changes only times).

User decisions:

- Remove the hover card fully.
- A click on any block opens 1 popup next to the block (arrow to the block), not in the window center.
- An activity click no longer opens the side panel. The activity popup holds every feature of the edit panel, all chips shown (no "+N more" for categories or calendars).
- Both popups get the improved design (see "Design").

## Flow

Hover: nothing opens. No hover card, no white ring.

| Click on (Day and Week) | Opens next to the block | Save does |
|---|---|---|
| Activity card (also the pencil) | Edit activity: full edit panel + date in the When row | `editActivity` (can move the row to another day) |
| Away card | Edit activity with the Away switch on | same |
| Event card | Edit event: date chip, calendar, done during, Start as activity, Open in Calendar | `CalendarWriter.update` with new date and times |
| Empty slot | New event (as today) + date chip | `CalendarWriter` write |
| "+N" badge | "Also here" list | a row click closes the list and opens that block's popup |
| To-do pill | To-do popup (exists today); "Mark done" and "Open in Reminders" in its footer | as today |

In every popup:

1. The date chip opens a month grid under the chip (own arrow, today ringed). A day click moves the block to that day and keeps the clock times.
2. Only 1 popup at a time. A click on another block closes the first and opens the new one.
3. Esc, Cancel, close, or a click outside closes without a save.
4. Save closes the popup. An error (overlap, in the future, calendar failed) keeps it open and shows the error line.
5. A running activity opens nothing (as today).

## Design

- One header style: color bar + "Edit activity" / "Edit event", close on the right. Activity: Away switch in the header.
- One When row in both: `[Sat 21 Nov] [10:25 PM] to [10:41 PM] 16m`; activity keeps the 15m / 30m / 1h / 2h chips under it.
- One selected-chip style: tint of the item color, border in that color, white text (category and calendar, both popups).
- Calendar chips show their color dot in both popups. All calendars show.
- Event "Done during" rows show title, time range, and length. "Start as activity" and "Open in Calendar" have icons.
- No shadows (see memory: no card shadows).

## Plan

### Remove (hover card)

- `CalendarHoverCard.swift`, `CalendarHoverHost.swift`, `CalendarHoverLayer.swift`, `CalendarHoverRun.swift`.
- `onHover` hooks: `CalendarSplitColumn.swift:52`, `CalendarSplitTodos.swift:17`, `CalendarSplitGrid.swift:15,85,93,116`.
- `Engine.calendarHoverInfo`: keep only what the popups use (done-during list, "+N" rows); remove the rest and its tests.
- Constants: `Timing.calendarHoverOpenDelay`, `Timing.calendarHoverCloseDelay`, `UIMetrics.calendarHoverWidth`, other hover metrics, `Limits.calendarHoverLeftWeekdays`.

### Core (tests first)

1. `CalendarEventForm.withDay(_ day: DayKey, calendar:)`: moves start and end to the new page day, keeps times and length. A 1 AM event stays on the next calendar date of the new page day (6 AM rule). An event that crosses 12 AM keeps its length. DST keeps wall-clock times.
2. Test that `editActivity` (`Engine+TrackerReportAPI.swift:29`) moves a row to another day and another month, keeps its calendar event (moves it), and refuses an overlap on the new day. Expected to pass already (Engine takes full `Date`s).

### UI

1. `CalendarPopoverTarget` gets a kind: `.event(form)`, `.activity(ActivityEditTarget, day)`, `.hidden([CalendarLaidBlock])`, `.todo(id)`. `CalendarSplitColumn.swift:60` shows the right view per kind.
2. `CalendarPage.tap` (`CalendarPage+Edit.swift:23`) sends activities to the popup, not `focus.editing`. Remove the Calendar page side panel / drawer edit path (`side`, `drawer`, `shownEdit`, `editPanel`, `editTarget`). The Activities page keeps its side panel.
3. `ActivityEditSection`: optional date chip in the When row (Calendar page only); Away switch in the header (both pages, so they match).
4. New `CalendarDateChip.swift`: chip + `MonthDayGrid` popover (pattern of `TodoDueDateChip.swift`). Used by event and activity popups.
5. Selected chip style and calendar dots in `ActivityEditChoices.swift` and `CalendarEventChoices.swift`.
6. "+N" badge (`CalendarBlockBadge`) becomes a button. New `CalendarHiddenList.swift` for "Also here".
7. Tall popup: body scrolls on a short window; header and footer stay.

### Tests (ViewInspector)

- A tap on each block kind opens the right popup kind.
- No hover card view exists on the page.
- The date chip exists in the event and activity popups.
- A tap on a hidden row opens its popup.

### Rules and docs

- `.claude/rules/business-logic.md`: rule 5b (hover card → click popup), rule 8 (date field), rule 11 (activity click opens the popup). Change these BEFORE code.
- `docs/PRODUCT.md`.
- After ship: Day and Week artboards, rename the proposal artboard; website screenshots (`/sathi-website`).

### Constants

None new. Hover constants removed.

### Performance

Better: the hover `Task.sleep` and its `@Published` state go away. No new timer or animation. Run `/perf-check` (popover and window change).

### Risks

- Popover on a popover (date grid): works on macOS 13 (To-dos due date does it).
- Activity popup is about 760 pt tall; body scrolls on short windows.

## Definition of done

`./scripts/test.sh`, `./scripts/lint.sh`, `swift build -c release`, `./build.sh --install` + `./scripts/perf.sh`, user runs `./scripts/perf.sh --windows`, screenshot of the reinstalled app, `ui-verifier` against the artboard, docs and artboards updated.
