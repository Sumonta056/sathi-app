import Foundation

extension Engine {
    static let remindersAppPath = "/System/Applications/Reminders.app"

    package func openReminders() {
        links.open(URL(fileURLWithPath: Self.remindersAppPath))
    }

    package func calendarBlockInfo(_ laid: CalendarLaidBlock, among day: [CalendarLaidBlock]) -> CalendarBlockInfo {
        CalendarBlockInfo.make(laid, among: day, now: clock.now, trackerOn: data.prefs.tracker.isOn, calendar: calendar)
    }
}
