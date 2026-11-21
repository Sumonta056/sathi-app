import Foundation

extension Copywriter {
    package static let calendarPopupStart = "Start as activity"
    package static let calendarPopupOpenInReminders = "Open in Reminders"
    package static let calendarPopupWhen = "WHEN"

    package static func calendarPopupDoneDuring(_ count: Int) -> String {
        "DONE DURING · \(count)"
    }

    package static let calendarPopupAlsoHere = "Also here"

    package static func calendarPopupRow(_ time: String, _ length: String?) -> String {
        [time, length].compactMap { $0 }.joined(separator: " · ")
    }
}
