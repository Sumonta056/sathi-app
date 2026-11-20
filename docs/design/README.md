# Design reference

The `ui-verifier` agent compares the running app with these files. Each file is the newest approved design for its screen. When a phase changes a screen, replace its file here and delete the old one.

| File | Screen | Code |
|---|---|---|
| `phase-26-day.png` | Main window, Dashboard, Day, All buddies (1440 px wide) | `Features/Dashboard/`, `Features/Today/` |
| `phase-26-week.png` | Main window, Dashboard, Week, All buddies | `Features/Dashboard/`, `Features/Reports/` |
| `phase-26-week-buddy.png` | Main window, Dashboard, Week, 1 buddy tab | `Features/Dashboard/`, `Features/Reports/` |
| `phase-19/Activities.dc.html` | Main window, Activities page | `Features/Reports/Activities/` |
| `phase-18/Settings.dc.html` | Main window, Settings pages (1200×760) | `Features/Settings/` |
| `phase-18/QuickPanel.dc.html` | Menu bar quick panel | `Features/MenuBar/` |

The `.dc.html` files are design canvas artboards. Read them as text for colors, text, and sizes. To see them, serve the folder with `python3 -m http.server` and open them in Chrome.

## Known differences that are correct

The app follows `docs/ROADMAP.md` and `.claude/rules/business-logic.md` where they differ from a design file:

1. `faint` text is `#7784A0`, not `#6F7C97` (contrast).
2. The sample names, dates, and numbers are design data.
3. Screens without a file here (buddy popups, lock, tracker prompts, Calendar page, To-dos) are compared with the `Night` tokens and `UIMetrics` only.
