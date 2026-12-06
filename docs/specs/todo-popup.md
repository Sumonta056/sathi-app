# To-do popup (approved plan, 2026-11-24)

Design: canvas artboard https://claude.ai/artifact/1WKcjNjcM5UwAjwNgKKgii#artboard-TodoPopup
Demo: https://claude.ai/artifact/YCp3dqjnED8vZZd9wwLeUF
Glossary: "To-do popup" in GLOSSARY.md.

## Goal
Replace the inline add bar (`TodoAddField`) and the inline / Calendar edit cards (`TodoEditCard`, `CalendarTodoPopover`) with one To-do popup for create and edit, centred in the main window over a scrim.

## Settled behaviour
- Always opens at the centre of the main window over a dimmed page (reuse `MainDim`). No arrow. No title row. Changed after the user's hand test (2026-11-25): more top padding; no tick circle and no left indent; labelled groups on one left edge in this order: TITLE (bordered field; a long title wraps and the field grows, no sideways scroll; Return saves, no new line), DESCRIPTION (the Reminders notes; bordered 3-line box that grows; Return saves, ⌥Return new line), DUE, LIST (chips wrap, no sideways scroll); footer. URL field is out of scope (later feature).
- DUE group: date chip (reuse `TodoDueDateChip`, "No date"/"+ Date" when empty), "+ Time" ghost chip that sets `Limits.todoDefaultDueMinutes` then shows `TimeMenu`; the time menu has a "No time" choice that keeps the date and clears only the time; ✕ removes date and time.
- Create footer: hint "↵ Save · Esc Cancel", Cancel, "Add" (disabled while title blank).
- Edit footer: Delete (inline confirm Keep / Delete), Cancel, "Save". Shows read-only facts (Repeats, priority).
- Read-only list (canEdit false): all fields disabled; no Delete, no Save; one "Close". Opened from the Calendar it also shows "Open in Reminders" (no Mark done). The LIST group shows the to-do's own list, selected and disabled.
- Opened from a Calendar to-do pill: edit popup also shows "Mark done" and "Open in Reminders"; both act and close.
- Return in title or notes saves. Esc cancels (an open date/time picker popover closes first). Cancel discards.
- Click on the scrim closes ONLY when nothing changed (`isChanged` false). With changes the click does nothing.
- A `saving` guard stops a double Return from adding twice.
- Route change and main window close close the popup (unsaved edits drop).
- Create start values: due = `page.defaultDue`; list = page `addTarget(chosen:board:)`, else the first list Sathi can write in rule-20 order. No writable list → no popup (header button disabled).
- Entry points: header "New to-do" button + ⌘N (`.keyboardShortcut("n", modifiers: .command)`, only while To-dos page shows); board column "+" → create with that list; row tap in list and board → edit; Calendar to-do chip tap (Day/Week/Month) → edit with fromCalendar.

## Core
- `Sources/SathiCore/Todos/TodoPopup.swift` (new): `package enum TodoPopup: Equatable, Sendable { case create(listID: String, due: TodoDue?); case edit(id: String, fromCalendar: Bool) }`, `var todoID: String?`.
- `TodoEditForm` (+ `TodoEditForm+Create.swift` if needed): `init(listID:due:today:calendar:)`, `func draft(calendar:) -> TodoDraft`, `func isChanged(from:calendar:) -> Bool` (raw title, notes, listID, normalised `TodoDue.make`; add-then-remove date = unchanged).
- `TodoPageModel`: move `TodoItemsColumn.addTarget` here as `func addTarget(chosen: String?, board: Bool) -> String?`.
- `Engine.swift`: `@Published package internal(set) var todoPopup: TodoPopup?`.
- `Engine+TodoPopup.swift` (new): `newTodoPopup(_ s: TodoSelection, chosen: String?) -> TodoPopup?`, `openTodoPopup(_:)` (ignored when one is open, To-dos off/no access, unknown edit id), `closeTodoPopup()`, `pruneTodoPopup()` called from `applyTodos` (Engine+Todos.swift:80) and `setTodosOn(false)` (Engine+TodoAccess.swift:7).
- Delete `TodoAddRule.swift`.

## UI
- New in Features/Todos: `TodoPopupHost` (MainDim(tapCloses:) + centred card, `.id(p)`, width `min(todoPopupWidth, window − 2·margin)`, body scrolls on short windows like `CalendarPopupScroll`), `TodoPopupCard` (@State start/form/failure/confirmingDelete/saving), `TodoPopupDue`, `TodoPopupFooter`, `TodoPopupCard+Actions` (reuse result messages from TodoEditCard.swift:132-155).
- `MainDim`: add `tapCloses: Bool = true`.
- `MainView.swift:20`: `.overlay { TodoPopupHost() }` before the drag-strip overlay; `onChange(route.page) → e.closeTodoPopup()`.
- `UIController+Main.swift:64 mainWillClose`: `engine?.closeTodoPopup()`.
- `TodoItemsHeader`: "New to-do" button (TodoAddButtonStyle, id "todos.header.new", ⌘N), disabled when `newTodoPopup` is nil.
- `TodoItemsColumn`, `TodoBoard`, `TodoBoardCard`: drop add field and `editingID`; taps open the popup.
- `CalendarTodoChip`: tap opens `.edit(id, true)`; remove the popover.
- Delete: TodoAddField, TodoEditCard, TodoEditDue, CalendarTodoPopover.
- Accessibility ids: `todos.popup.*` (title, notes, add, save, cancel, delete, confirmDelete, keep, close, done, reminders, scrim), `todos.header.new`.

## Constants and copy
- New `UIMetrics+TodoPopup.swift`: todoPopupWidth, Padding, Spacing, Radius, Margin, GroupSpacing, MaxHeightShare.
- Remove from UIMetrics+Todos.swift: todoAddHeight, todoAddChipHeight, todoAddRowSpacing, todoAddIcon, todoDuePopoverWidth, todoEditIndent (keep todoAddPadding, todoAddRadius).
- Copywriter+TodosPage.swift: todoNewButton, todoClose, todoPopupHint, todoAddTimeChip, todoNoTimeChoice, todoRemoveDate, todoAddFailed, todoNewHelp. Remove todoEditing, todoAddTime, todoAddInList (and todoNoTime if unused).

## Tests
- Core: `TodoPopupFormTests` (create init, draft, isChanged table); `EngineTodoPopupTests` (start values per page Today/Scheduled/All/list/read-only/Completed, board chosen/gone/read-only, nil with no writable list; second open ignored; close; prune after delete and after To-dos off).
- UI: `TodoPopupTests`, `TodoPopupDueTests` (incl. No time), `TodoPopupEntryTests`.
- Delete/rewrite: TodoAddFieldTests, TodoAddLayoutTests, TodoEditCardTests, EngineTodoAddDueTests:68, CopywriterTodoBoardTests:21, TodosPolishTests:64, TodoNarrowRowTests:10, TodoBoardAddTests, TodoAddDueTests, TodosPageTests:168, CalendarTodoPopoverTests → CalendarTodoChipOpenTests, TodoDueDateTests:19-40.

## Docs
business-logic.md To-dos rules 2, 6, 17, 18, 19, new 24; Calendar rules 5b (table row :300) and 15 (:314). PRODUCT.md:59 and :65.

## Tasks
1. Core. 2. Popup views + MainDim + MainView overlay + window close. 3. Entry points, deletions, test migration. 4. Docs.
