import Foundation

extension Engine {
    package func calendarBlockInfo(_ laid: CalendarLaidBlock, among day: [CalendarLaidBlock]) -> CalendarBlockInfo {
        CalendarBlockInfo.make(laid, among: day, now: clock.now, trackerOn: data.prefs.tracker.isOn, calendar: calendar)
    }
}
