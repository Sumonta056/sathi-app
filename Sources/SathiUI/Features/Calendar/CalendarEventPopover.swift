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
        VStack(alignment: .leading, spacing: UIMetrics.activitiesEditGap) {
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
        .padding(UIMetrics.activitiesEditPadding)
        .frame(width: UIMetrics.calendarActivityPopoverWidth, alignment: .leading)
        .background(Night.trackerInset)
        .modifier(CalendarPopupScroll())
    }

    var calendar: Calendar { e.rangeCalendar }

    private var heading: String {
        if form.readOnly { return Copywriter.calendarEventHeading }
        return form.eventID == nil ? Copywriter.calendarNewEvent : Copywriter.calendarEditEvent
    }

    private var header: some View {
        HStack(spacing: UIMetrics.activitiesRowDetailGap) {
            RoundedRectangle(cornerRadius: UIMetrics.activitiesEditMark.width / 2)
                .fill(markColor)
                .frame(width: UIMetrics.activitiesEditMark.width, height: UIMetrics.activitiesEditMark.height)
            Text(verbatim: heading)
                .font(Typography.tracker(UIMetrics.activitiesTitleFont, .heavy))
                .foregroundStyle(Night.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            CalendarCloseButton(action: onClose)
        }
    }

    private var markColor: Color {
        let hex = e.calendarPageWritableCalendars.first { $0.id == form.calendarID }?.colorHex
        return hex.map { Color(hex: $0) } ?? Night.tracker
    }

    private var calendarName: String {
        e.shownCalendarGroups().flatMap(\.calendars).first { $0.choice.id == form.calendarID }?.choice.title ?? ""
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: UIMetrics.activitiesEditGap) {
            titleField
            timeRow
            CalendarEventChoices(calendars: e.calendarPageWritableCalendars, selection: $form.calendarID)
            if let rows = info?.doneDuring, !rows.isEmpty { CalendarEventDoneDuring(rows: rows) }
            CalendarEventActions(eventID: form.eventID, canStart: info?.canStart == true, onClose: onClose)
            Text(verbatim: Copywriter.calendarEventHint)
                .font(Typography.tracker(UIMetrics.activitiesChipFont, .medium))
                .foregroundStyle(Night.faint)
            Divider().overlay(Night.border)
            buttons
            if let failure {
                Text(verbatim: failure).font(Typography.hint).foregroundStyle(Night.cheek)
            }
        }
    }

    private var titleField: some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.promptBoxRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: UIMetrics.activitiesFieldGap) {
            ActivityFieldLabel(text: Copywriter.calendarEventTitle.uppercased())
            LazyTextField(placeholder: Copywriter.calendarEventTitle, text: $form.title, startsEditing: form.eventID == nil, onSubmit: save)
                .modifier(QuickTextLimit(text: $form.title, limit: Limits.blockTitleMax))
                .padding(.horizontal, UIMetrics.activitiesRowInner)
                .frame(height: UIMetrics.activitiesFieldHeight)
                .background(shape.fill(Night.bg))
                .overlay(shape.strokeBorder(Night.fieldBorder, lineWidth: UIMetrics.cardBorder))
        }
    }

    private var timeRow: some View {
        VStack(alignment: .leading, spacing: UIMetrics.activitiesFieldGap) {
            ActivityFieldLabel(text: Copywriter.calendarPopupWhen)
            HStack(spacing: UIMetrics.calendarTimeRowSpacing) {
                CalendarDateChip(day: pageDay, accent: Night.tracker)
                TimeMenu(minutes: minutes(\.start), accent: Night.tracker)
                Text(verbatim: Copywriter.calendarEventTo)
                    .font(Typography.hint)
                    .foregroundStyle(Night.muted)
                TimeMenu(minutes: minutes(\.end), accent: Night.tracker)
                Spacer(minLength: 0)
                Text(verbatim: Copywriter.calendarBlockLength(DateInterval(start: form.start, end: max(form.start, form.end))))
                    .font(Typography.tracker(UIMetrics.activitiesGapFont, .heavy))
                    .foregroundStyle(markColor)
                    .fixedSize()
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: UIMetrics.activitiesChipGap) {
            if form.eventID != nil {
                Button(action: delete) { Text(verbatim: Copywriter.calendarEventDelete) }
                    .buttonStyle(GhostButton(accent: Night.cheek, height: UIMetrics.activitiesFieldHeight))
            }
            Spacer(minLength: 0)
            Button(action: onClose) { Text(verbatim: Copywriter.calendarEventCancel) }
                .buttonStyle(GhostButton(accent: Night.muted, height: UIMetrics.activitiesFieldHeight))
            Button(action: save) { Text(verbatim: Copywriter.calendarEventSave) }
                .buttonStyle(AccentButton(accent: Night.tracker, height: UIMetrics.activitiesFieldHeight, text: Night.trackerOnAccent))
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
