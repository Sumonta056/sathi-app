import SathiCore
import SwiftUI

struct CalendarEventPopover: View {
    @State var form: CalendarEventForm
    @State var failure: String?
    var info: CalendarBlockInfo?
    let onClose: () -> Void
    @EnvironmentObject var e: Engine

    init(form: CalendarEventForm, info: CalendarBlockInfo? = nil, failure: String? = nil, onClose: @escaping () -> Void) {
        _form = State(initialValue: form)
        _failure = State(initialValue: failure)
        self.info = info
        self.onClose = onClose
    }

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.calendarPopoverSpacing) {
            header
            if form.readOnly {
                CalendarEventReadOnly(form: form, calendarName: calendarName, calendar: calendar) {
                    if let id = form.eventID { e.openEventInCalendar(id) }
                    onClose()
                }
                if info?.canStart == true { CalendarEventActions(eventID: form.eventID, canStart: true, onClose: onClose) }
            } else {
                editor
            }
        }
        .padding(UIMetrics.calendarPopoverPadding)
        .frame(width: UIMetrics.calendarPopoverWidth, alignment: .leading)
        .background(Night.card)
    }

    var calendar: Calendar { e.rangeCalendar }

    private var heading: String {
        if form.readOnly { return Copywriter.calendarEventHeading }
        return form.eventID == nil ? Copywriter.calendarNewEvent : Copywriter.calendarEditEvent
    }

    private var header: some View {
        HStack(spacing: UIMetrics.calendarTimeRowSpacing) {
            RoundedRectangle(cornerRadius: UIMetrics.calendarHeaderMark.width / 2)
                .fill(markColor)
                .frame(width: UIMetrics.calendarHeaderMark.width, height: UIMetrics.calendarHeaderMark.height)
            Text(verbatim: heading)
                .font(Typography.cardTitle)
                .foregroundStyle(Night.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            CalendarCloseButton(action: onClose)
        }
    }

    private var markColor: Color {
        let hex = e.shownCalendarGroups().flatMap(\.calendars).first { $0.choice.id == form.calendarID }?.choice.colorHex
        return hex.map { Color(hex: $0) } ?? Night.tracker
    }

    private var calendarName: String {
        e.shownCalendarGroups().flatMap(\.calendars).first { $0.choice.id == form.calendarID }?.choice.title ?? ""
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: UIMetrics.calendarPopoverSpacing) {
            titleField
            timeRow
            CalendarEventChoices(calendars: e.calendarPageWritableCalendars, selection: $form.calendarID)
            if let rows = info?.doneDuring, !rows.isEmpty { CalendarEventDoneDuring(rows: rows) }
            CalendarEventActions(eventID: form.eventID, canStart: info?.canStart == true, onClose: onClose)
            Text(verbatim: Copywriter.calendarEventHint)
                .font(Typography.pill)
                .foregroundStyle(Night.faint)
            if let failure {
                Text(verbatim: failure)
                    .font(Typography.hint)
                    .foregroundStyle(Night.tracker)
            }
            buttons
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: UIMetrics.calendarFieldSpacing) {
            SectionLabel(Copywriter.calendarEventTitle)
            LazyTextField(placeholder: Copywriter.calendarEventTitle, text: $form.title, startsEditing: form.eventID == nil, onSubmit: save)
                .modifier(QuickTextLimit(text: $form.title, limit: Limits.blockTitleMax))
                .frame(height: UIMetrics.calendarFieldHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: UIMetrics.buttonRadius, style: .continuous)
                        .strokeBorder(Night.fieldBorder, lineWidth: UIMetrics.calendarFieldBorder)
                )
        }
    }

    private var timeRow: some View {
        VStack(alignment: .leading, spacing: UIMetrics.calendarFieldSpacing) {
            SectionLabel(Copywriter.calendarPopupWhen)
            HStack(spacing: UIMetrics.calendarTimeRowSpacing) {
                CalendarDateChip(day: pageDay, accent: Night.tracker)
                TimeMenu(minutes: minutes(\.start), accent: Night.tracker)
                Text(verbatim: Copywriter.calendarEventTo)
                    .font(Typography.hint)
                    .foregroundStyle(Night.muted)
                TimeMenu(minutes: minutes(\.end), accent: Night.tracker)
                Spacer(minLength: 0)
                Text(verbatim: Copywriter.calendarBlockLength(DateInterval(start: form.start, end: max(form.start, form.end))))
                    .font(Typography.chip)
                    .foregroundStyle(Night.tracker)
                    .fixedSize()
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: UIMetrics.chipSpacing) {
            if form.eventID != nil {
                Button(action: delete) { Text(verbatim: Copywriter.calendarEventDelete) }
                    .buttonStyle(GhostButton(accent: Night.tracker, height: UIMetrics.calendarButtonHeight, border: Night.border))
            }
            Spacer(minLength: 0)
            Button(action: onClose) { Text(verbatim: Copywriter.calendarEventCancel) }
                .buttonStyle(GhostButton(accent: Night.chipText, height: UIMetrics.calendarButtonHeight, border: Night.border))
            Button(action: save) { Text(verbatim: Copywriter.calendarEventSave) }
                .buttonStyle(AccentButton(accent: Night.tracker, height: UIMetrics.calendarButtonHeight, text: Night.trackerOnAccent))
                .disabled(!form.canSave)
        }
    }

    private var pageDay: Binding<DayKey> {
        Binding(
            get: { CalendarPageDay.key(holding: form.start, calendar: calendar) },
            set: { form = form.withDay($0, calendar: calendar) }
        )
    }

    private func minutes(_ edge: KeyPath<CalendarEventForm, Date>) -> Binding<Int> {
        let clock = DayClock(calendar: calendar)
        return Binding(
            get: { clock.minutesOfDay(form[keyPath: edge]) },
            set: { picked in
                let start = edge == \.start ? picked : clock.minutesOfDay(form.start)
                let end = edge == \.end ? picked : clock.minutesOfDay(form.end)
                form = form.withTimes(startMinutes: start, endMinutes: end, calendar: calendar)
            }
        )
    }
}
