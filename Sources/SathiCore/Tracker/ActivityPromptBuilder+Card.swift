import Foundation

extension ActivityPromptBuilder {
    static func runningCard(_ r: RunningActivity, now: Date, calendar: Calendar) -> PromptCard {
        let elapsed = max(0, now.timeIntervalSince(r.start))
        let minutes = Int(elapsed / Timing.minute)
        return PromptCard(
            tag: Copywriter.activityPromptNowRunning, text: r.text, category: r.category,
            detail: Copywriter.activityPromptCardDetail(start: r.start, minutes: minutes, length: r.expectedLength.minutes, calendar: calendar),
            progress: r.expectedLength.interval.map { $0 > 0 ? min(1, elapsed / $0) : 1 }
        )
    }

    static func lastCard(_ s: TrackerPromptState) -> PromptCard? {
        s.resume.map {
            PromptCard(
                tag: Copywriter.activityPromptLastActivity, text: $0.text, category: $0.category,
                detail: lastDetail(s, resume: $0)
            )
        }
    }

    private static func lastDetail(_ s: TrackerPromptState, resume: ActivityDraft) -> String {
        guard let last = s.lastEnded else { return "" }
        guard last.text == resume.text, last.category == resume.category else {
            return Copywriter.activityPromptLastOther(last.text, end: last.end, calendar: s.calendar)
        }
        let minutes = Int(max(0, last.end.timeIntervalSince(last.start)) / Timing.minute)
        return Copywriter.activityPromptLastDetail(minutes: minutes, end: last.end, calendar: s.calendar)
    }

    static func backCard(_ s: TrackerPromptState, detail: String) -> PromptCard? {
        s.lastActivity.map {
            PromptCard(tag: Copywriter.activityPromptBeforeYouLeft, text: $0.text, category: $0.category, detail: detail)
        }
    }
}
