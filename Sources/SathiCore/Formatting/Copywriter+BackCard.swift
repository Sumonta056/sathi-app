import Foundation

extension Copywriter {
    package static let activityPromptContinue = "Continue"
    package static let activityPromptReturnKey = "↵"
    package static let activityPromptDot = "·"

    package static func activityPromptContinueLabel(_ text: String) -> String { activityPromptContinue + " " + text }

    package static func activityPromptBackDetail(minutes: Int, stoppedAt: Date, cause: AwayCause, calendar: Calendar) -> String {
        "\(minutes) min · stopped " + trackerClock(stoppedAt, calendar: calendar) + ", " + activityPromptShortCause(cause)
    }

    private static func activityPromptShortCause(_ cause: AwayCause) -> String {
        switch cause {
        case .locked: "Mac locked"
        case .asleep: "Mac went to sleep"
        case .idle: "Mac idle"
        case .onBreak: "on a break"
        case .chosen: "you went away"
        }
    }
}
