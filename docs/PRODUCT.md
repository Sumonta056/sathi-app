# Sathi product behaviour

What the user sees and how each feature behaves. The rules behind this behaviour live in `.claude/rules/business-logic.md`.

## Main window

The main window opens on the Dashboard, the 1 page for today and the buddy reports: Day shows the score line (goals met vs yesterday), Now, the 4 buddy cards, Today so far (change vs yesterday and 1 breakdown line), the streak month calendar, and Coming up; a past day, Week, and Month show the buddy reports; a tab row (All buddies, 1 tab per buddy) stays on every range.

The sidebar lists Dashboard and Activities, then a PLAN group (To-dos with a due-today badge, Calendar) that hides when both are off.

The main window opens where the user left it (the first open is centered on the pointer's display), works with macOS tiling, and switches to a narrow layout below 900 px (a drawer for edit panels below 1100 px).

## Buddies

Four buddies remind the user: Fota (water), Boi (reading), Shanti (meditation, off by default), and Shokti (gym, off by default).

An ignored reminder escalates: bubble → persistent bubble → full-screen lock (any buddy, at Strict). Each buddy has its own level (Gentle, Nudgy, Strict) and its own close-button switch.

Every buddy stops for the rest of the day when its daily goal is met (one core rule in `HabitRules.nextDue`); its menu card then shows "✓ Goal met" and a check badge.

A breathing session (Calm 4·6 by default) can be paused and resumed, and has an optional voice guide and background music, set in the Sound card.

Shokti has a daily goal in minutes (sessions a day × session length), spreads its popups evenly over work hours on the days you pick, stops for the day when the goal is met, and suggests ideas from a list of 1 to 8 workout names.

Reading, meditation, and gym use a calm corner popup that never takes focus.

Each buddy has its own weekdays and single days off; a day off keeps that buddy quiet and never breaks its streak.

## Day summary

Every evening (default 10 PM) a calm corner popup shows the day summary of the 4 buddies and congratulates the user when every goal is met.

## Quick reminder

A quick reminder is a one-off note the user writes for a set time; a calm corner popup shows it until the user taps Done.

## Time block

A time block is a work timer: the user starts it from the menu, and its end writes 1 event to a macOS calendar that the user picks (EventKit).

## Activity tracker

The activity tracker (off by default) asks "What now?" and "Still on it?" in calm corner popups (one fixed 1040×720 size, no scroll, native drag) inside tracker hours, notices Away (lock, sleep, idle), can log events from ticked calendars and write activities to a calendar, and shows an Activities report (day, month, standup text, export) and an end-of-day popup.

A manual Merge joins selected activities of one day on the Activities page, with Undo. Away rows with the same place (for example several "Away · Sleep" rows) also merge into 1 Away row.

Add activity has an Away switch, so the user can log a past Away with a place.

After an Away, the Welcome back popup shows a card tagged "LEFT OFF": the last activity, its category, how long it ran, and when and why it stopped ("42 min · stopped 3:15 PM, Mac locked"). A short "Continue ↵" button resumes it.

The prompt cards share 1 compact row: a small tag chip ("LAST" on What now?, "NOW" for a running activity, "LEFT OFF" on Welcome back), the activity name 1 time, 1 detail line, and a short button on the right ("Continue", "Keep going", or "Keep going +15 min"). The last card says "Coding · 53 min · ended 11:20 AM", or names the other activity that ended ("Coding · Reading ended 11:20 AM"). A running card says "Coding · since 10:45 AM · 23 of 30 min" and shows its progress as a thin line on the bottom edge. The button shows "↵" when Return runs it.

## Calendar page

A Calendar page (off by default, Settings → General, marked Experimental there only; the sidebar has no tag) shows calendar events and activities on one 6 AM to 6 AM grid (Day, Week, Month) and creates, edits, and deletes events.

The page week starts on Saturday, Day and Week have a row zoom, and a side panel toggle (Week hides it by default).

Day and Week split each day into Actual (activities, left) and Plan (calendar events, right): every item is one block from its real start to its real end, 2 items that start under 30 min apart sit side by side and a later one is raised, Day cards link an activity to the event it was done during, to-do pills sit on a dashed due line in Plan, and Week shows 3, 4, 5 or 7 days.

Hover opens nothing. A click on a block opens 1 popup next to it: an activity or Away block opens the full Edit activity form, an event opens Edit event (with its done-during activities, Start as activity, and Open in Calendar), and a "+N" badge opens an "Also here" list. A to-do pill or chip (Day, Week, and Month) opens the To-do popup at the centre of the window, not next to the pill, with Mark done and Open in Reminders. Both edit popups have a date chip that moves the item to another day and keeps its clock times. The Calendar page has no side edit panel.

The Calendar page has no Merge.

## To-dos

To-dos (off by default, Settings → To-dos) shows the user's Apple Reminders on a To-dos page (smart lists, lists, add, edit, done), a "Due today" card in the Quick panel, a day summary line, chips on the Calendar page, and a To-do due prompt in the activity tracker. Apple Reminders is the only store.

Add and edit happen in one To-do popup at the centre of the window, over a dimmed page. The "New to-do" button in the page header or ⌘N opens it to add; a board's `+` opens it with that list; a click on a to-do opens it to edit. It has the title, notes, a due date and time, and list chips. Return saves, Esc cancels, and a click on the dimmed page closes it only when nothing changed.

Tags: the To-do popup has a Tags group. The user taps an existing tag to add or remove it, or makes a new one with "+ New tag" (a name and 1 of 12 colors). A right-click on a tag changes its color everywhere. List rows show up to 3 colored tag pills, then "+N" (1 in a narrow window). Board cards show 1 pill, then "+N", on the right of the title. Tags are Sathi's own: they stay on this Mac and Apple Reminders does not see them.

Notes and links: a row shows its notes on 1 grey line under the title, with the links taken out and "…" at the end when the text is too long. When the to-do has a web link (its URL, or a link in the notes), a small chip with the site name (for example `instagram.com`) shows under it. A click on the chip opens the link in the browser. A done to-do shows no chip. A link saved to Apple Reminders from the Share menu (for example an Instagram reel) shows too: Sathi reads it from the Reminders data on this Mac, read-only. macOS allows this only when Sathi has Full Disk Access: Settings → To-dos shows a "Share-menu links" row with "Shown", or "Needs Full Disk Access" and a button that opens that System Settings page. The To-do popup shows the link in a "Link" row under the description; change or remove it in Apple Reminders.
